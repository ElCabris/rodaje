import 'package:drift/drift.dart';
import 'package:motor/motor.dart';

import '../../../data/db/ajustes.dart';
import '../../../data/db/base.dart';
import '../../../data/db/datos_de_moto.dart';
import '../../../data/db/escritura.dart';
import '../../../data/db/registros.dart';
import '../../timeline/domain/registro.dart';
import '../domain/cambio_tablero.dart';
import '../domain/moto.dart';

const _capacidad = 'fuel.tank_capacity_ml';
const _reserva = 'fuel.reserve_ml';

const _usos = 'use.conditions';
const _valorActual = 'value.current_minor';
const _lecturaCompra = 'purchase.odometer_m';

const _saltos = {
  EstadoSalto.ninguno: 'none',
  EstadoSalto.estimado: 'estimated',
  EstadoSalto.desconocido: 'unknown',
};

final class MotosDrift implements RepositorioMotos {
  MotosDrift(this._base, this._escritor) : _ajustes = Ajustes(_base);

  final BaseRodaje _base;
  final Escritor _escritor;
  final Ajustes _ajustes;

  @override
  Stream<List<Moto>> observar() => _consultar(
    null,
  ).watch().map((filas) => [for (final f in filas) _moto(f)]);

  @override
  Stream<Moto?> observarActiva() => _consultar(
    Ajustes.motoActiva,
  ).watch().map((filas) => filas.isEmpty ? null : _moto(filas.first));

  /// Con [ajuste], la moto elegida va primero. Así, si se borra o el ajuste
  /// falta, queda otra en su lugar.
  Selectable<QueryRow> _consultar(String? ajuste) {
    String spec(String clave, {String columna = 'value_num'}) =>
        '(SELECT s.$columna FROM vehicle_specs s WHERE s.vehicle_id = v.id '
        "AND s.spec_key = '$clave' AND s.valid_to IS NULL "
        'AND s.deleted_at IS NULL)';
    return _base.customSelect(
      'SELECT v.*, ${spec(_capacidad)} AS capacidad, '
      '${spec(_reserva)} AS reserva, '
      '${spec(_usos, columna: 'value_text')} AS usos FROM vehicles v '
      "WHERE v.deleted_at IS NULL AND v.status = 'active' ORDER BY "
      "v.id = (SELECT json_extract(value_json, '\$') FROM app_settings "
      'WHERE "key" = ?) DESC, v.created_at, v.id',
      variables: [Variable(ajuste)],
      readsFrom: {_base.vehicles, _base.vehicleSpecs, _base.appSettings},
    );
  }

  Moto _moto(QueryRow f) => Moto(
    id: f.read('id'),
    apodo: f.read('nickname'),
    marca: f.read('make'),
    modelo: f.read('model'),
    anio: f.read('model_year'),
    cilindrajeCc: f.read('displacement_cc'),
    capacidadMl: f.read<double?>('capacidad')?.round(),
    reservaMl: f.read<double?>('reserva')?.round(),
    transmision: Transmision.values
        .where((x) => x.codigo == f.read<String?>('final_drive'))
        .firstOrNull,
    alimentacion: Alimentacion.values
        .where((x) => x.codigo == f.read<String?>('fuel_system'))
        .firstOrNull,
    usos: {
      for (final codigo in (f.read<String?>('usos') ?? '').split(','))
        ...Uso.values.where((u) => u.codigo == codigo),
    },
  );

  @override
  Future<Deshacer> guardarUsos(String motoId, Set<Uso> usos) async {
    final (_, deshacer) = await _escritor.reversible(
      (e) => guardarDato(
        e,
        _base,
        motoId: motoId,
        clave: _usos,
        // En el orden de la lista, para que el mismo uso dé el mismo texto.
        valor: usos.isEmpty
            ? null
            : [
                for (final u in Uso.values)
                  if (usos.contains(u)) u.codigo,
              ].join(','),
        desde: Fecha.deInstante(DateTime.now()),
      ),
    );
    return deshacer;
  }

  @override
  Future<void> activar(String motoId) =>
      _ajustes.guardar(Ajustes.motoActiva, motoId);

  @override
  Future<String> crear(
    FichaMoto ficha, {
    required int lecturaM,
    required Fecha fecha,
  }) async {
    _exigirValida(ficha);
    final id = nuevoId(), tablero = nuevoId();
    await _escritor.transaccion((e) async {
      await e.insertar(
        _base.vehicles,
        _columnas(ficha).copyWith(id: Value(id)),
      );
      await _guardarVolumenes(e, id, ficha, fecha);
      await e.insertar(
        _base.odometerSegments,
        OdometerSegmentsCompanion(
          id: Value(tablero),
          vehicleId: Value(id),
          seq: const Value(1),
          reason: const Value('initial'),
          startedOn: Value('$fecha'),
          startReadingM: Value(lecturaM),
          openingTotalM: Value(lecturaM),
        ),
      );
      await insertarRegistro(
        e,
        _base,
        motoId: id,
        tipo: TipoRegistro.lectura,
        fecha: fecha,
        hallazgos: const [],
        ubicacion: Ubicacion(orden: 0, tableroId: tablero, lecturaM: lecturaM),
      );
    });
    await activar(id);
    return id;
  }

  @override
  Future<void> corregir(String motoId, FichaMoto ficha) {
    _exigirValida(ficha);
    final hoy = Fecha.deInstante(DateTime.now());
    return _escritor.transaccion((e) async {
      await e.actualizar(
        _base.vehicles,
        motoId,
        _columnas(ficha),
        motivo: 'corrección de la ficha',
      );
      await _guardarVolumenes(e, motoId, ficha, hoy);
    });
  }

  @override
  Stream<ValorDeMoto> observarValor(String motoId) =>
      _valor(motoId).watchSingle();

  Selectable<ValorDeMoto> _valor(String motoId) => _base
      .customSelect(
        'SELECT v.acquired_on, v.purchase_price_minor, '
        'a.value_num AS actual, a.valid_from AS actual_el, '
        'l.value_num AS lectura FROM vehicles v '
        '${_unida('a', _valorActual)} ${_unida('l', _lecturaCompra)} '
        'WHERE v.id = ?',
        variables: [Variable(motoId)],
        readsFrom: {_base.vehicles, _base.vehicleSpecs},
      )
      .map((f) {
        Fecha? fecha(String columna) => switch (f.read<String?>(columna)) {
          null => null,
          final x => Fecha.leer(x),
        };
        return ValorDeMoto(
          compradaEl: fecha('acquired_on'),
          precio: f.read('purchase_price_minor'),
          lecturaCompraM: f.read<double?>('lectura')?.round(),
          actual: f.read<double?>('actual')?.round(),
          actualEl: fecha('actual_el'),
        );
      });

  static String _unida(String alias, String clave) =>
      'LEFT JOIN vehicle_specs $alias ON $alias.vehicle_id = v.id '
      "AND $alias.spec_key = '$clave' AND $alias.valid_to IS NULL "
      'AND $alias.deleted_at IS NULL';

  @override
  Future<Deshacer> guardarValor(String motoId, ValorDeMoto v) async {
    final importes = [v.precio, v.lecturaCompraM, v.actual].nonNulls;
    if (importes.any((x) => x < 0)) throw ArgumentError('Valor negativo');
    final hoy = v.actualEl ?? Fecha.deInstante(DateTime.now());
    final (_, deshacer) = await _escritor.reversible((e) async {
      final antes = await _valor(motoId).getSingle();
      await e.actualizar(
        _base.vehicles,
        motoId,
        VehiclesCompanion(
          acquiredOn: Value(v.compradaEl?.toString()),
          purchasePriceMinor: Value(v.precio),
        ),
        motivo: 'valor de la moto',
      );
      await guardarDato(
        e,
        _base,
        motoId: motoId,
        clave: _lecturaCompra,
        valor: v.lecturaCompraM,
        desde: v.compradaEl ?? hoy,
        unidad: 'm',
      );
      if (antes.actual != v.actual) {
        await guardarDato(
          e,
          _base,
          motoId: motoId,
          clave: _valorActual,
          valor: v.actual,
          desde: hoy,
          unidad: 'minor',
          nuevaFecha: true,
        );
      }
    });
    return deshacer;
  }

  void _exigirValida(FichaMoto f) {
    if (f.errores.isNotEmpty) throw ArgumentError('Ficha: ${f.errores}');
  }

  VehiclesCompanion _columnas(FichaMoto f) => VehiclesCompanion(
    nickname: Value(f.apodo.trim()),
    make: Value(f.marca.trim()),
    model: Value(f.modelo.trim()),
    modelYear: Value(f.anio),
    displacementCc: Value(f.cilindrajeCc),
    finalDrive: Value(f.transmision?.codigo),
    fuelSystem: Value(f.alimentacion?.codigo),
  );

  Future<void> _guardarVolumenes(
    Escritura e,
    String motoId,
    FichaMoto ficha,
    Fecha desde,
  ) async {
    for (final (clave, ml) in [
      (_capacidad, ficha.capacidadMl),
      (_reserva, ficha.reservaMl),
    ]) {
      await guardarDato(
        e,
        _base,
        motoId: motoId,
        clave: clave,
        valor: ml,
        desde: desde,
        unidad: 'ml',
      );
    }
  }

  @override
  Stream<List<Tablero>> observarTableros(String motoId) =>
      (_base.select(_base.odometerSegments)
            ..where((s) => s.vehicleId.equals(motoId) & s.deletedAt.isNull())
            ..orderBy([(s) => OrderingTerm.asc(s.seq)]))
          .watch()
          .map((filas) => [for (final s in filas) _tablero(s)]);

  Tablero _tablero(OdometerSegment s) => Tablero(
    TramoOdometro(
      id: s.id,
      seq: s.seq,
      lecturaInicialM: s.startReadingM,
      lecturaFinalM: s.endReadingM,
      aperturaM: s.openingTotalM,
      saltoM: s.gapM,
      estadoSalto: _saltos.entries
          .firstWhere((x) => x.value == s.gapStatus)
          .key,
    ),
    Fecha.leer(s.startedOn),
  );

  @override
  Future<void> cambiarTablero(String motoId, PlanCambioTablero plan) {
    if (!plan.aplicable) throw ArgumentError('El cambio tiene conflictos');
    final c = plan.cambio;
    final nuevo = nuevoId();
    return _escritor.transaccion((e) async {
      // Primero se cierra: la base no admite dos tableros activos.
      await e.actualizar(
        _base.odometerSegments,
        plan.tableroActualId,
        OdometerSegmentsCompanion(endReadingM: Value(c.lecturaFinalM)),
        motivo: 'cambio de tablero',
      );
      await e.insertar(
        _base.odometerSegments,
        OdometerSegmentsCompanion(
          id: Value(nuevo),
          vehicleId: Value(motoId),
          seq: Value(plan.secuencia),
          reason: Value(c.motivo.codigo),
          startedOn: Value('${c.fecha}'),
          startReadingM: Value(c.lecturaInicialM),
          gapM: Value(c.salto == EstadoSalto.estimado ? c.saltoM : 0),
          gapStatus: Value(_saltos[c.salto]!),
        ),
      );
      for (final r in plan.pasanAlNuevo) {
        await e.actualizar(
          _base.entries,
          r.id,
          EntriesCompanion(segmentId: Value(nuevo)),
          motivo: 'cambio de tablero',
        );
      }
    });
  }
}
