import 'package:drift/drift.dart';
import 'package:motor/motor.dart';

import '../../../data/db/ajustes.dart';
import '../../../data/db/base.dart';
import '../../../data/db/escritura.dart';
import '../../../data/db/registros.dart';
import '../../timeline/domain/registro.dart';
import '../domain/cambio_tablero.dart';
import '../domain/moto.dart';

const _capacidad = 'fuel.tank_capacity_ml';
const _reserva = 'fuel.reserve_ml';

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
    String spec(String clave) =>
        '(SELECT s.value_num FROM vehicle_specs s WHERE s.vehicle_id = v.id '
        "AND s.spec_key = '$clave' AND s.valid_to IS NULL "
        'AND s.deleted_at IS NULL)';
    return _base.customSelect(
      'SELECT v.*, ${spec(_capacidad)} AS capacidad, '
      '${spec(_reserva)} AS reserva FROM vehicles v '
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
  );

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
      await _guardarSpec(e, id, _capacidad, ficha.capacidadMl, fecha);
      await _guardarSpec(e, id, _reserva, ficha.reservaMl, fecha);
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
      await _guardarSpec(e, motoId, _capacidad, ficha.capacidadMl, hoy);
      await _guardarSpec(e, motoId, _reserva, ficha.reservaMl, hoy);
    });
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
  );

  /// Corrige el dato vigente en su sitio, lo crea si falta o lo retira.
  Future<void> _guardarSpec(
    Escritura e,
    String motoId,
    String clave,
    int? valor,
    Fecha desde,
  ) async {
    final specs = _base.vehicleSpecs;
    final vigente =
        await (_base.select(specs)..where(
              (s) =>
                  s.vehicleId.equals(motoId) &
                  s.specKey.equals(clave) &
                  s.validTo.isNull() &
                  s.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (vigente?.valueNum?.round() == valor) return;
    if (valor == null) {
      await e.borrar(specs, vigente!.id);
    } else if (vigente != null) {
      await e.actualizar(
        specs,
        vigente.id,
        VehicleSpecsCompanion(valueNum: Value(valor.toDouble())),
        motivo: 'corrección de la ficha',
      );
    } else {
      await e.insertar(
        specs,
        VehicleSpecsCompanion(
          id: Value(nuevoId()),
          vehicleId: Value(motoId),
          specKey: Value(clave),
          valueNum: Value(valor.toDouble()),
          unit: const Value('ml'),
          sourceKind: const Value('user'),
          validFrom: Value('$desde'),
        ),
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
