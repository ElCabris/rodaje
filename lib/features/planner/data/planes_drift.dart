import 'package:drift/drift.dart';
import 'package:motor/motor.dart';

import '../../../data/db/base.dart';
import '../../../data/db/escritura.dart';
import '../../../data/db/registros.dart';
import '../../maintenance/domain/intervencion.dart';
import '../../timeline/domain/registro.dart';
import '../domain/plan_de_moto.dart';

const _unidades = {
  UnidadTiempo.dia: 'day',
  UnidadTiempo.semana: 'week',
  UnidadTiempo.mes: 'month',
  UnidadTiempo.anio: 'year',
};
const _combinaciones = {
  Combinacion.primero: 'first',
  Combinacion.todos: 'last',
};

/// Motos cuyos planes cuentan.
const _enUso =
    'JOIN vehicles v ON v.id = x.vehicle_id '
    "AND v.deleted_at IS NULL AND v.status = 'active' ";

final class PlanesDrift implements RepositorioPlanes {
  PlanesDrift(this._base, this._escritor);
  final BaseRodaje _base;
  final Escritor _escritor;

  @override
  Stream<List<PlanDeMoto>> observar() => _base
      .customSelect(
        'SELECT x.*, p.name, p."action", p.is_safety '
        'FROM maintenance_plans x $_enUso'
        'JOIN procedures p ON p.id = x.procedure_id '
        'WHERE x.deleted_at IS NULL AND x.is_active = 1 ORDER BY x.id',
        readsFrom: {_base.maintenancePlans, _base.vehicles, _base.procedures},
      )
      .watch()
      .map((filas) => [for (final f in filas) _plan(f)]);

  PlanDeMoto _plan(QueryRow f) {
    final procedimiento = Procedimiento(
      id: f.read('procedure_id'),
      nombre: f.read('name'),
      accion: Accion.values.firstWhere(
        (a) => a.codigo == f.read<String>('action'),
      ),
      esDeSeguridad: f.read<int>('is_safety') == 1,
    );
    final tiempo = f.read<int?>('interval_time_n');
    final fecha = f.read<String?>('baseline_on');
    final total = f.read<int?>('baseline_total_m');
    return PlanDeMoto(
      id: f.read('id'),
      motoId: f.read('vehicle_id'),
      procedimiento: procedimiento,
      regla: Plan(
        procedimientoId: procedimiento.id,
        intervaloM: f.read('interval_m'),
        lapso: tiempo == null
            ? null
            : Lapso(
                tiempo,
                _unidades.keys.firstWhere(
                  (u) => _unidades[u] == f.read<String>('interval_time_unit'),
                ),
              ),
        combinacion: f.read<String>('combine') == 'last'
            ? Combinacion.todos
            : Combinacion.primero,
        avisoM: f.read('lead_m'),
        avisoDias: f.read('lead_days'),
      ),
      referencia: f.read<String>('source_kind') == 'manual'
          ? f.read('source_ref')
          : null,
      base: fecha == null && total == null
          ? null
          : Realizacion(
              procedimientoId: procedimiento.id,
              fecha: fecha == null ? null : Fecha.leer(fecha),
              totalM: total,
            ),
    );
  }

  @override
  Stream<Map<String, List<Realizacion>>> observarRealizaciones() => _base
      .customSelect(
        'SELECT x.vehicle_id, x.id, x.occurred_on, x.total_m, m.procedure_id '
        'FROM v_timeline x $_enUso'
        'JOIN maintenance_tasks m ON m.entry_id = x.id '
        'WHERE m.deleted_at IS NULL ORDER BY x.occurred_on, x.day_seq, x.id',
        readsFrom: {
          _base.entries,
          _base.odometerSegments,
          _base.vehicles,
          _base.maintenanceTasks,
        },
      )
      .watch()
      .map(
        (filas) => _porMoto(
          filas,
          (f) => Realizacion(
            procedimientoId: f.read('procedure_id'),
            fecha: Fecha.leer(f.read('occurred_on')),
            totalM: f.read('total_m'),
            registroId: f.read('id'),
          ),
        ),
      );

  @override
  Stream<Map<String, List<PuntoOdometro>>> observarLecturas() => _base
      .customSelect(
        'SELECT x.vehicle_id, x.occurred_on, x.total_m '
        'FROM v_timeline x $_enUso'
        'WHERE x.total_m IS NOT NULL '
        'ORDER BY x.occurred_on, x.day_seq, x.id',
        readsFrom: {_base.entries, _base.odometerSegments, _base.vehicles},
      )
      .watch()
      .map(
        (filas) => _porMoto(
          filas,
          (f) => PuntoOdometro(
            Fecha.leer(f.read('occurred_on')),
            f.read('total_m'),
          ),
        ),
      );

  static Map<String, List<T>> _porMoto<T>(
    List<QueryRow> filas,
    T Function(QueryRow) leer,
  ) {
    final motos = <String, List<T>>{};
    for (final f in filas) {
      (motos[f.read<String>('vehicle_id')] ??= []).add(leer(f));
    }
    return motos;
  }

  @override
  Future<String> crear(String motoId, BorradorPlan b, RevisionPlan revision) {
    _exigir(revision);
    final id = nuevoId();
    return _escritor.transaccion((e) async {
      await e.insertar(
        _base.maintenancePlans,
        _columnas(
          b,
          revision,
        ).copyWith(id: Value(id), vehicleId: Value(motoId)),
      );
      return id;
    });
  }

  @override
  Future<Deshacer> editar(
    String id,
    BorradorPlan b,
    RevisionPlan revision,
  ) async {
    _exigir(revision);
    final (_, deshacer) = await _escritor.reversible(
      (e) => e.actualizar(
        _base.maintenancePlans,
        id,
        _columnas(b, revision),
        motivo: motivoCorreccion,
      ),
    );
    return deshacer;
  }

  @override
  Future<Deshacer> quitar(String id) async {
    final (_, deshacer) = await _escritor.reversible(
      (e) => e.borrar(_base.maintenancePlans, id),
    );
    return deshacer;
  }

  static void _exigir(RevisionPlan revision) {
    if (!revision.sePuedeGuardar) {
      throw ArgumentError('Plan: ${revision.faltan}');
    }
  }

  static MaintenancePlansCompanion _columnas(BorradorPlan b, RevisionPlan r) =>
      MaintenancePlansCompanion(
        procedureId: Value(b.procedimientoId!),
        intervalM: Value(b.intervaloM),
        intervalTimeN: Value(b.lapso?.cantidad),
        intervalTimeUnit: Value(_unidades[b.lapso?.unidad]),
        combine: Value(_combinaciones[b.combinacion]!),
        leadM: Value(
          b.intervaloM == null
              ? avisoHabitualM
              : avisoPara(b.intervaloM!, avisoHabitualM),
        ),
        leadDays: Value(
          b.lapso == null
              ? avisoHabitualDias
              : avisoPara(diasDe(b.lapso!), avisoHabitualDias),
        ),
        baselineOn: Value(b.baseFecha == null ? null : '${b.baseFecha}'),
        baselineTotalM: Value(r.baseTotalM),
        // Una cifra sin fuente citada se guarda como del usuario.
        sourceKind: Value(b.delManual ? 'manual' : 'user'),
        sourceRef: Value(b.delManual ? oNulo(b.referencia) : null),
      );
}
