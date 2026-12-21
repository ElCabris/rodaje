import 'package:drift/drift.dart';
import 'package:motor/motor.dart';

import '../../../data/db/base.dart';
import '../../../data/db/escritura.dart';
import '../../../data/db/registros.dart';
import '../../timeline/domain/registro.dart';
import '../domain/tanqueada.dart';

const _unidades = {UnidadVolumen.galon: 'gal_us', UnidadVolumen.litro: 'l'};
const _calculados = {
  CampoTanqueada.cantidad: 'volume',
  CampoTanqueada.precio: 'unit_price',
  CampoTanqueada.total: 'total',
};

final class CombustibleDrift implements RepositorioCombustible {
  CombustibleDrift(this._base, this._escritor);
  final BaseRodaje _base;
  final Escritor _escritor;

  @override
  Stream<List<RegistroTanqueada>> observar(String motoId) => _base
      .customSelect(
        'SELECT t.id, t.occurred_on, t.segment_id, t.odometer_m, t.total_m, '
        'f.*, p.name AS estacion, (SELECT coalesce(sum(c.amount_minor), 0) '
        ' FROM cost_lines c WHERE c.entry_id = t.id AND c.deleted_at IS NULL) '
        'AS total FROM v_timeline t JOIN fuel_fills f ON f.entry_id = t.id '
        'LEFT JOIN places p ON p.id = t.place_id WHERE t.vehicle_id = ? '
        'ORDER BY t.occurred_on, t.day_seq, t.id',
        variables: [Variable(motoId)],
        readsFrom: {
          _base.entries,
          _base.odometerSegments,
          _base.fuelFills,
          _base.costLines,
          _base.places,
        },
      )
      .watch()
      .map(
        (filas) => [
          for (final f in filas)
            RegistroTanqueada(
              id: f.read('id'),
              fecha: Fecha.leer(f.read('occurred_on')),
              ml: f.read('volume_ml'),
              completa: f.read<String>('fill_kind') == 'full',
              total: f.read('total'),
              faltaAnterior: f.read<int>('missed_before') == 1,
              unidad: _unidades.entries
                  .firstWhere((u) => u.value == f.read<String>('entered_unit'))
                  .key,
              precioUnitario: f.read('unit_price_minor'),
              tableroId: f.read('segment_id'),
              lecturaM: f.read('odometer_m'),
              totalM: f.read('total_m'),
              nivelDespuesPct: f.read('level_after_pct'),
              estacion: f.read('estacion'),
              calculado: _calculados.entries
                  .where((c) => c.value == f.read<String?>('derived_field'))
                  .firstOrNull
                  ?.key,
            ),
        ],
      );

  @override
  Future<String> guardar(
    String motoId,
    BorradorTanqueada b,
    RevisionTanqueada revision,
  ) {
    final v = _exigir(revision);
    return _escritor.transaccion((e) async {
      final id = await insertarRegistro(
        e,
        _base,
        motoId: motoId,
        tipo: TipoRegistro.tanqueada,
        fecha: b.fecha,
        ubicacion: revision.ubicacion,
        hallazgos: revision.hallazgos,
        nota: b.nota,
        lugarId: await _estacion(e, b.estacion),
      );
      await e.insertar(
        _base.fuelFills,
        _carga(b, v).copyWith(entryId: Value(id)),
      );
      await e.insertar(
        _base.costLines,
        CostLinesCompanion(
          id: Value(nuevoId()),
          entryId: Value(id),
          categoryCode: const Value('fuel'),
          amountMinor: Value(v.total),
        ),
      );
      return id;
    });
  }

  static ValoresTanqueada _exigir(RevisionTanqueada revision) {
    if (!revision.sePuedeGuardar) {
      throw ArgumentError('Tanqueada: ${revision.hallazgos}');
    }
    return revision.valores!;
  }

  static FuelFillsCompanion _carga(BorradorTanqueada b, ValoresTanqueada v) =>
      FuelFillsCompanion(
        fillKind: Value(b.completa ? 'full' : 'partial'),
        volumeMl: Value(v.ml),
        unitPriceMinor: Value(v.precioUnitario),
        enteredUnit: Value(_unidades[b.unidad]!),
        derivedField: Value(_calculados[v.calculado]),
        missedBefore: Value(b.faltaAnterior ? 1 : 0),
        levelAfterPct: Value(b.completa ? null : b.nivelDespuesPct),
      );

  @override
  Future<Deshacer> editar(
    String id,
    BorradorTanqueada b,
    RevisionTanqueada revision,
  ) async {
    final v = _exigir(revision);
    final (_, deshacer) = await _escritor.reversible((e) async {
      await actualizarRegistro(
        e,
        _base,
        id,
        fecha: b.fecha,
        ubicacion: revision.ubicacion,
        hallazgos: revision.conservaMarca ? null : revision.hallazgos,
        nota: Value(b.nota),
        lugarId: Value(await _estacion(e, b.estacion)),
      );
      await e.actualizar(
        _base.fuelFills,
        id,
        _carga(b, v),
        motivo: motivoCorreccion,
      );
      await e.actualizar(
        _base.costLines,
        await lineaDeCosto(_base, id),
        CostLinesCompanion(amountMinor: Value(v.total)),
        motivo: motivoCorreccion,
      );
    });
    return deshacer;
  }

  /// Reutiliza la estación si ya existe, sin distinguir mayúsculas.
  Future<String?> _estacion(Escritura e, String? nombre) async {
    final limpio = nombre?.trim() ?? '';
    if (limpio.isEmpty) return null;
    final estaciones =
        await (_base.select(_base.places)..where(
              (p) => p.kind.equals('fuel_station') & p.deletedAt.isNull(),
            ))
            .get();
    for (final p in estaciones) {
      if (p.name.toLowerCase() == limpio.toLowerCase()) return p.id;
    }
    final id = nuevoId();
    await e.insertar(
      _base.places,
      PlacesCompanion(
        id: Value(id),
        kind: const Value('fuel_station'),
        name: Value(limpio),
      ),
    );
    return id;
  }

  @override
  Future<String?> borrar(String id, {required bool seOlvidoElDato}) =>
      _escritor.transaccion((e) async {
        final siguiente = seOlvidoElDato ? await _siguienteSinMarca(id) : null;
        if (siguiente != null) {
          await e.actualizar(
            _base.fuelFills,
            siguiente,
            const FuelFillsCompanion(missedBefore: Value(1)),
            motivo: 'se borró una tanqueada anterior sin conocer su dato',
          );
        }
        await e.borrar(_base.entries, id);
        return siguiente;
      });

  /// La tanqueada posterior, salvo que ya estuviera marcada: deshacer no debe
  /// quitar una marca que puso el usuario.
  Future<String?> _siguienteSinMarca(String id) async {
    final fila = await _base
        .customSelect(
          'SELECT s.id, f.missed_before FROM entries t JOIN entries s '
          'ON s.vehicle_id = t.vehicle_id AND s.kind = t.kind '
          'AND s.deleted_at IS NULL AND (s.occurred_on, s.day_seq, s.id) > '
          '(t.occurred_on, t.day_seq, t.id) '
          'JOIN fuel_fills f ON f.entry_id = s.id '
          'WHERE t.id = ? ORDER BY s.occurred_on, s.day_seq, s.id LIMIT 1',
          variables: [Variable(id)],
        )
        .getSingleOrNull();
    if (fila == null || fila.read<int>('missed_before') == 1) return null;
    return fila.read('id');
  }

  @override
  Future<void> restaurar(String id, {String? desmarcar}) =>
      _escritor.transaccion((e) async {
        await e.restaurar(_base.entries, id);
        if (desmarcar != null) {
          await e.actualizar(
            _base.fuelFills,
            desmarcar,
            const FuelFillsCompanion(missedBefore: Value(0)),
            motivo: 'se restauró la tanqueada anterior',
          );
        }
      });
}
