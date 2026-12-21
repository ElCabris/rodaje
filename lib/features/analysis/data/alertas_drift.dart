import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:motor/motor.dart';
import 'package:uuid/uuid.dart';

import '../../../data/db/base.dart';
import '../../../data/db/escritura.dart';
import '../../timeline/domain/registro.dart';
import '../domain/alertas.dart';

const _niveles = {
  Nivel.informativo: 'info',
  Nivel.advertencia: 'warning',
  Nivel.prioritaria: 'priority',
};

/// Para que dos teléfonos que detectan la misma alerta le den el mismo id.
const _espacio = '3d945895-bb85-4bcb-83e1-3244467b1d6d';

const _motivo = 'alertas recalculadas';

final class AlertasDrift implements RepositorioAlertas {
  AlertasDrift(this._base, this._escritor);
  final BaseRodaje _base;
  final Escritor _escritor;

  Selectable<QueryRow> _consulta(String motoId) => _base.customSelect(
    'SELECT a.*, e.entry_id, e.role FROM anomalies a '
    'LEFT JOIN anomaly_evidence e ON e.anomaly_id = a.id '
    'LEFT JOIN entries x ON x.id = e.entry_id '
    'WHERE a.vehicle_id = ? AND a.deleted_at IS NULL '
    'ORDER BY a.created_at, a.id, x.occurred_on, x.day_seq, x.id',
    variables: [Variable(motoId)],
    readsFrom: {_base.anomalies, _base.anomalyEvidence, _base.entries},
  );

  @override
  Stream<List<AlertaGuardada>> observar(String motoId) =>
      _consulta(motoId).watch().map(_agrupar);

  static List<AlertaGuardada> _agrupar(List<QueryRow> filas) {
    final porId = <String, (QueryRow, List<String>, List<String>)>{};
    for (final f in filas) {
      final (_, observados, base) = porId.putIfAbsent(
        f.read('id'),
        () => (f, [], []),
      );
      if (f.read<String?>('entry_id') case final entrada?) {
        (f.read<String>('role') == 'observed' ? observados : base).add(entrada);
      }
    }
    return [
      for (final (f, observados, base) in porId.values)
        _alerta(f, observados, base),
    ];
  }

  static AlertaGuardada _alerta(
    QueryRow f,
    List<String> observados,
    List<String> base,
  ) {
    final datos = jsonDecode(f.read('computed_json')) as Map<String, Object?>;
    List<String> lista(String clave) =>
        (datos[clave] as List<Object?>? ?? const []).cast();
    final razon = f.read<String?>('dismiss_reason');
    return AlertaGuardada(
      id: f.read('id'),
      estado: EstadoAlerta.values.firstWhere(
        (e) => e.codigo == f.read<String>('status'),
      ),
      razon: RazonDescarte.values.where((r) => r.codigo == razon).firstOrNull,
      detectadaEl: Fecha.deInstante(
        DateTime.fromMillisecondsSinceEpoch(f.read('created_at')),
      ),
      firmas: (datos['firmas'] as Map<String, Object?>? ?? const {}).cast(),
      alerta: Alerta(
        regla: f.read('rule_code'),
        version: f.read('rule_version'),
        nivel: _niveles.keys.firstWhere(
          (n) => _niveles[n] == f.read<String>('level'),
        ),
        huella: f.read('fingerprint'),
        observados: observados,
        base: base,
        calculo: (datos['calculo'] as Map<String, Object?>? ?? const {}).cast(),
        causas: lista('causas'),
        componentes: lista('componentes'),
        acciones: lista('acciones'),
      ),
    );
  }

  static final _fluidos = fluidos.map((c) => "'$c'").join(', ');

  @override
  Stream<HistorialTaller> observarTaller(String motoId) => _base
      .customSelect(
        // Trabajos de reemplazo, con el intervalo de su plan si lo tiene.
        'SELECT t.id, t.occurred_on, t.day_seq, t.total_m, p.code AS pieza, '
        'NULL AS posicion, p.is_safety AS seguridad, '
        "pl.interval_m AS intervalo, 'reemplazo' AS tipo FROM v_timeline t "
        'JOIN maintenance_tasks m ON m.entry_id = t.id '
        'AND m.deleted_at IS NULL '
        'JOIN procedures p ON p.id = m.procedure_id '
        "AND p.\"action\" = 'replace' "
        'LEFT JOIN maintenance_plans pl ON pl.vehicle_id = t.vehicle_id '
        'AND pl.procedure_id = p.id AND pl.deleted_at IS NULL '
        'AND pl.is_active = 1 '
        'WHERE t.vehicle_id = ?1 AND t.total_m IS NOT NULL '
        'AND p.code NOT IN ($_fluidos) '
        'UNION ALL '
        // Repuestos por unidad: los lubricantes y lo que va en ml o g, no.
        'SELECT t.id, t.occurred_on, t.day_seq, t.total_m, u.part_key, '
        "u.position, coalesce(c.category_code = 'tire', 0), NULL, "
        "'reemplazo' FROM v_timeline t "
        'JOIN part_usages u ON u.entry_id = t.id AND u.deleted_at IS NULL '
        'LEFT JOIN cost_lines c ON c.id = u.cost_line_id '
        'AND c.deleted_at IS NULL '
        'WHERE t.vehicle_id = ?1 AND t.total_m IS NOT NULL '
        "AND u.unit = 'unit' "
        "AND coalesce(c.category_code, '') <> 'lubricant' "
        'UNION ALL '
        'SELECT t.id, t.occurred_on, t.day_seq, t.total_m, NULL, NULL, 0, '
        "NULL, 'correctivo' FROM v_timeline t "
        'JOIN maintenance_details d ON d.entry_id = t.id '
        'WHERE t.vehicle_id = ?1 AND t.total_m IS NOT NULL '
        "AND d.kind = 'corrective' "
        'ORDER BY 2, 3, 1',
        variables: [Variable(motoId)],
        readsFrom: {
          _base.entries,
          _base.odometerSegments,
          _base.maintenanceTasks,
          _base.procedures,
          _base.maintenancePlans,
          _base.partUsages,
          _base.costLines,
          _base.maintenanceDetails,
        },
      )
      .watch()
      .map(
        (filas) => HistorialTaller(
          reemplazos: [
            for (final f in filas)
              if (f.read<String>('tipo') == 'reemplazo')
                Reemplazo(
                  registroId: f.read('id'),
                  pieza: f.read('pieza'),
                  posicion: f.read('posicion'),
                  totalM: f.read('total_m'),
                  intervaloM: f.read('intervalo'),
                  esDeSeguridad: f.read<int>('seguridad') == 1,
                ),
          ],
          correctivos: [
            for (final f in filas)
              if (f.read<String>('tipo') == 'correctivo')
                Correctivo(f.read('id'), f.read('total_m')),
          ],
        ),
      );

  @override
  Future<void> conciliar(String motoId, Deteccion d) =>
      _escritor.transaccion((e) async {
        final guardadas = _agrupar(await _consulta(motoId).get());
        for (final c in conciliarAlertas(guardadas, d)) {
          final a = c.alerta;
          final id = c.id ?? const Uuid().v5(_espacio, '$motoId|${a!.huella}');
          // Al reabrirse, la razón con que se descartó ya no aplica.
          final fila = AnomaliesCompanion(
            status: Value(c.estado.codigo),
            dismissReason: c.estado == EstadoAlerta.descartada
                ? const Value.absent()
                : const Value(null),
          );
          if (a == null) {
            await e.actualizar(_base.anomalies, id, fila, motivo: _motivo);
            continue;
          }
          final datos = fila.copyWith(
            ruleCode: Value(a.regla),
            ruleVersion: Value(a.version),
            fingerprint: Value(a.huella),
            level: Value(_niveles[a.nivel]!),
            computedJson: Value(
              jsonEncode({
                'calculo': a.calculo,
                'causas': a.causas,
                'componentes': a.componentes,
                'acciones': a.acciones,
                'firmas': c.firmas,
              }),
            ),
          );
          if (c.id == null) {
            await e.insertar(
              _base.anomalies,
              datos.copyWith(id: Value(id), vehicleId: Value(motoId)),
              motivo: _motivo,
            );
          } else {
            await e.actualizar(_base.anomalies, id, datos, motivo: _motivo);
          }
          await _evidencia(e, id, a);
        }
      });

  Future<void> _evidencia(Escritura e, String id, Alerta a) async {
    final queda = {
      for (final x in a.base) x: 'baseline',
      for (final x in a.observados) x: 'observed',
    };
    final hay = await (_base.select(
      _base.anomalyEvidence,
    )..where((x) => x.anomalyId.equals(id))).get();
    for (final x in hay) {
      final rol = queda.remove(x.entryId);
      final clave = '$id|${x.entryId}';
      if (rol == null) {
        await e.quitar(_base.anomalyEvidence, clave, motivo: _motivo);
      } else if (rol != x.role) {
        await e.actualizar(
          _base.anomalyEvidence,
          clave,
          AnomalyEvidenceCompanion(role: Value(rol)),
          motivo: _motivo,
        );
      }
    }
    for (final MapEntry(:key, :value) in queda.entries) {
      await e.insertar(
        _base.anomalyEvidence,
        AnomalyEvidenceCompanion(
          anomalyId: Value(id),
          entryId: Value(key),
          role: Value(value),
        ),
        motivo: _motivo,
      );
    }
  }

  @override
  Future<Deshacer> marcar(
    String id,
    EstadoAlerta estado, {
    RazonDescarte? razon,
  }) async {
    if (estado == EstadoAlerta.obsoleta || estado == EstadoAlerta.nueva) {
      throw ArgumentError('Una alerta no se deja $estado a mano');
    }
    final (_, deshacer) = await _escritor.reversible(
      (e) => e.actualizar(
        _base.anomalies,
        id,
        AnomaliesCompanion(
          status: Value(estado.codigo),
          dismissReason: Value(
            estado == EstadoAlerta.descartada ? razon?.codigo : null,
          ),
        ),
      ),
    );
    return deshacer;
  }
}
