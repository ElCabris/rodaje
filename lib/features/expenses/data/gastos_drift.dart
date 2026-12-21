import 'package:drift/drift.dart';
import 'package:motor/motor.dart';

import '../../../data/db/base.dart';
import '../../../data/db/escritura.dart';
import '../../../data/db/registros.dart';
import '../../timeline/domain/registro.dart';
import '../domain/gasto.dart';

const _grupos = {
  'fuel': GrupoCosto.combustible,
  'maintenance': GrupoCosto.mantenimiento,
  'operation': GrupoCosto.operacion,
  'ownership': GrupoCosto.propiedad,
};

final class GastosDrift implements RepositorioGastos {
  GastosDrift(this._base, this._escritor);
  final BaseRodaje _base;
  final Escritor _escritor;

  @override
  Stream<List<CategoriaGasto>> observarCategorias() =>
      (_base.select(_base.expenseCategories)
            ..where((c) => c.code.isNotIn(categoriasReservadas))
            ..orderBy([(c) => OrderingTerm.asc(c.name)]))
          .watch()
          .map(
            (filas) => [
              for (final c in filas)
                CategoriaGasto(c.code, c.name, _grupos[c.costGroup]!),
            ],
          );

  @override
  Stream<List<LineaCosto>> observarLineas(String motoId) => _base
      .customSelect(
        'SELECT c.id, c.category_code, c.amount_minor, c.recurrence, '
        'c.accrual_from, c.accrual_to, c.accrual_distance_m, '
        'k.cost_group, t.occurred_on, t.total_m '
        'FROM cost_lines c JOIN v_timeline t ON t.id = c.entry_id '
        'JOIN expense_categories k ON k.code = c.category_code '
        'WHERE t.vehicle_id = ? AND c.deleted_at IS NULL '
        'ORDER BY t.occurred_on, t.day_seq, t.id, c.id',
        variables: [Variable(motoId)],
        readsFrom: {
          _base.costLines,
          _base.entries,
          _base.odometerSegments,
          _base.expenseCategories,
        },
      )
      .watch()
      .map((filas) => [for (final f in filas) _linea(f)]);

  LineaCosto _linea(QueryRow f) {
    final desde = f.read<String?>('accrual_from');
    final vida = f.read<int?>('accrual_distance_m');
    final total = f.read<int?>('total_m');
    return LineaCosto(
      id: f.read('id'),
      fecha: Fecha.leer(f.read('occurred_on')),
      categoria: f.read('category_code'),
      grupo: _grupos[f.read<String>('cost_group')]!,
      importe: f.read('amount_minor'),
      recurrente: f.read<String>('recurrence') == 'recurring',
      reparto: desde != null
          ? RepartoTiempo(Fecha.leer(desde), Fecha.leer(f.read('accrual_to')))
          : vida != null && total != null
          ? RepartoDistancia(total, vida)
          : null,
    );
  }

  @override
  Future<String> guardar(
    String motoId,
    BorradorGasto b,
    RevisionGasto revision,
  ) {
    _exigir(revision);
    return _escritor.transaccion((e) async {
      final id = await insertarRegistro(
        e,
        _base,
        motoId: motoId,
        tipo: b.detalle.tipo,
        fecha: b.fecha,
        ubicacion: revision.ubicacion,
        hallazgos: revision.hallazgos,
        titulo: b.descripcion,
        nota: b.nota,
      );
      switch (b.detalle) {
        case GastoGeneral():
          break;
        case final Lavada d:
          await e.insertar(
            _base.washDetails,
            _lavada(d).copyWith(entryId: Value(id)),
          );
        case final Aditivo d:
          await e.insertar(
            _base.additiveDetails,
            _aditivo(d).copyWith(entryId: Value(id)),
          );
      }
      await e.insertar(
        _base.costLines,
        _costo(b).copyWith(id: Value(nuevoId()), entryId: Value(id)),
      );
      await guardarFotos(e, _base, id, b.fotos);
      return id;
    });
  }

  @override
  Future<Deshacer> editar(
    String id,
    BorradorGasto b,
    RevisionGasto revision,
  ) async {
    _exigir(revision);
    final (_, deshacer) = await _escritor.reversible((e) async {
      await actualizarRegistro(
        e,
        _base,
        id,
        fecha: b.fecha,
        ubicacion: revision.ubicacion,
        hallazgos: revision.conservaMarca ? null : revision.hallazgos,
        titulo: Value(b.descripcion),
        nota: Value(b.nota),
      );
      switch (b.detalle) {
        case GastoGeneral():
          break;
        case final Lavada d:
          await e.actualizar(
            _base.washDetails,
            id,
            _lavada(d),
            motivo: motivoCorreccion,
          );
        case final Aditivo d:
          await e.actualizar(
            _base.additiveDetails,
            id,
            _aditivo(d),
            motivo: motivoCorreccion,
          );
      }
      await e.actualizar(
        _base.costLines,
        await lineaDeCosto(_base, id),
        _costo(b),
        motivo: motivoCorreccion,
      );
      await guardarFotos(e, _base, id, b.fotos);
    });
    return deshacer;
  }

  @override
  Future<BorradorGasto> leer(String id) async {
    final r = await (_base.select(
      _base.entries,
    )..where((e) => e.id.equals(id))).getSingle();
    final costo = await (_base.select(
      _base.costLines,
    )..where((c) => c.entryId.equals(id) & c.deletedAt.isNull())).getSingle();
    final DetalleGasto detalle;
    switch (TipoRegistro.deCodigo(r.kind)) {
      case TipoRegistro.lavada:
        final d = await (_base.select(
          _base.washDetails,
        )..where((x) => x.entryId.equals(id))).getSingle();
        detalle = Lavada(d.washType);
      case TipoRegistro.aditivo:
        final d = await (_base.select(
          _base.additiveDetails,
        )..where((x) => x.entryId.equals(id))).getSingle();
        detalle = Aditivo(
          d.product,
          AplicadoA.values.firstWhere((a) => a.codigo == d.appliedTo),
          cantidadMl: d.quantityMl,
        );
      default:
        detalle = GastoGeneral(costo.categoryCode);
    }
    return BorradorGasto(
      fecha: Fecha.leer(r.occurredOn),
      detalle: detalle,
      importe: costo.amountMinor.abs(),
      lecturaM: r.odometerM,
      esReembolso: costo.isRefund == 1,
      recurrente: costo.recurrence == 'recurring',
      cubre: costo.accrualFrom == null
          ? null
          : Periodo(
              Fecha.leer(costo.accrualFrom!),
              Fecha.leer(costo.accrualTo!),
            ),
      descripcion: r.title,
      nota: r.note,
      fotos: await fotosDe(_base, id),
    );
  }

  static void _exigir(RevisionGasto revision) {
    if (!revision.sePuedeGuardar) {
      throw ArgumentError('Gasto: ${revision.faltan} ${revision.hallazgos}');
    }
  }

  static WashDetailsCompanion _lavada(Lavada d) =>
      WashDetailsCompanion(washType: Value(d.tipoLavado.trim()));

  static AdditiveDetailsCompanion _aditivo(Aditivo d) =>
      AdditiveDetailsCompanion(
        product: Value(d.producto.trim()),
        appliedTo: Value(d.aplicadoA.codigo),
        quantityMl: Value(d.cantidadMl),
      );

  static CostLinesCompanion _costo(BorradorGasto b) => CostLinesCompanion(
    categoryCode: Value(switch (b.detalle) {
      GastoGeneral(:final categoria) => categoria,
      Lavada() => 'wash',
      Aditivo() => 'additive',
    }),
    amountMinor: Value(b.importeConSigno!),
    isRefund: Value(b.esReembolso ? 1 : 0),
    recurrence: Value(b.recurrente ? 'recurring' : 'extraordinary'),
    accrualFrom: Value(b.cubre == null ? null : '${b.cubre!.desde}'),
    accrualTo: Value(b.cubre == null ? null : '${b.cubre!.hasta}'),
  );
}
