import 'package:drift/drift.dart';
import 'package:motor/motor.dart';

import '../../../core/fotos.dart';
import '../../../data/db/base.dart';
import '../../../data/db/escritura.dart';
import '../../../data/db/registros.dart';
import '../domain/registro.dart';

final class BitacoraDrift implements RepositorioBitacora {
  BitacoraDrift(this._base, this._escritor);
  final BaseRodaje _base;
  final Escritor _escritor;

  @override
  Stream<List<Registro>> observar(String motoId) => _base
      .customSelect(
        'SELECT t.id, t.kind, t.occurred_on, t.day_seq, t.segment_id, '
        't.odometer_m, t.total_m, t.title, t.note, t.review_json, '
        '(SELECT sum(c.amount_minor) FROM cost_lines c '
        ' WHERE c.entry_id = t.id AND c.deleted_at IS NULL) AS importe, '
        "coalesce(w.wash_type, a.product, i.symptom, CASE t.kind WHEN 'expense' THEN "
        '(SELECT k.name FROM cost_lines c JOIN expense_categories k '
        ' ON k.code = c.category_code WHERE c.entry_id = t.id '
        ' AND c.deleted_at IS NULL ORDER BY c.id LIMIT 1) '
        // Lo que se hizo, lo que se cambió o lo que se describió.
        "WHEN 'maintenance' THEN coalesce("
        "(SELECT group_concat(nombre, ', ') FROM (SELECT DISTINCT p.name AS "
        ' nombre FROM maintenance_tasks m JOIN procedures p '
        ' ON p.id = m.procedure_id WHERE m.entry_id = t.id '
        ' AND m.deleted_at IS NULL ORDER BY m.id)), '
        "(SELECT group_concat(nombre, ', ') FROM (SELECT u.name AS nombre "
        ' FROM part_usages u WHERE u.entry_id = t.id '
        ' AND u.deleted_at IS NULL ORDER BY u.id)), '
        '(SELECT d.description FROM maintenance_details d '
        ' WHERE d.entry_id = t.id)) END) AS detalle '
        'FROM v_timeline t LEFT JOIN wash_details w ON w.entry_id = t.id '
        'LEFT JOIN additive_details a ON a.entry_id = t.id '
        'LEFT JOIN incident_details i ON i.entry_id = t.id '
        'WHERE t.vehicle_id = ? '
        'ORDER BY t.occurred_on, t.day_seq, t.id',
        variables: [Variable(motoId)],
        readsFrom: {
          _base.entries,
          _base.odometerSegments,
          _base.costLines,
          _base.expenseCategories,
          _base.washDetails,
          _base.additiveDetails,
          _base.incidentDetails,
          _base.maintenanceDetails,
          _base.maintenanceTasks,
          _base.procedures,
          _base.partUsages,
        },
      )
      .watch()
      .map(
        (filas) => [
          for (final f in filas)
            Registro(
              id: f.read('id'),
              tipo: TipoRegistro.deCodigo(f.read('kind')),
              fecha: Fecha.leer(f.read('occurred_on')),
              orden: f.read('day_seq'),
              tableroId: f.read('segment_id'),
              lecturaM: f.read('odometer_m'),
              totalM: f.read('total_m'),
              titulo: f.read('title'),
              detalle: f.read('detalle'),
              nota: f.read('note'),
              importe: f.read('importe'),
              porRevisar: codigosDeJson(f.read('review_json')),
            ),
        ],
      );

  @override
  Future<List<Foto>> fotos(String registroId) => fotosDe(_base, registroId);

  @override
  Future<void> borrar(String registroId, {String? motivo}) => _escritor
      .transaccion((e) => e.borrar(_base.entries, registroId, motivo: motivo));

  @override
  Future<void> restaurar(String registroId) =>
      _escritor.transaccion((e) => e.restaurar(_base.entries, registroId));

  @override
  Future<String> guardarLectura({
    required String motoId,
    required Fecha fecha,
    required Ubicacion ubicacion,
    String? id,
  }) => _escritor.transaccion(
    (e) => insertarRegistro(
      e,
      _base,
      id: id,
      motoId: motoId,
      tipo: TipoRegistro.lectura,
      fecha: fecha,
      ubicacion: ubicacion,
      hallazgos: ubicacion.hallazgos,
    ),
  );

  @override
  Future<Deshacer> editarLectura(
    String registroId, {
    required Fecha fecha,
    required Ubicacion ubicacion,
  }) async {
    if (ubicacion.bloqueada) throw ArgumentError('${ubicacion.hallazgos}');
    final (_, deshacer) = await _escritor.reversible(
      (e) => actualizarRegistro(
        e,
        _base,
        registroId,
        fecha: fecha,
        ubicacion: ubicacion,
        hallazgos: ubicacion.hallazgos,
      ),
    );
    return deshacer;
  }

  @override
  Future<Deshacer> marcarRevisado(String registroId) async {
    final (_, deshacer) = await _escritor.reversible(
      (e) => e.actualizar(
        _base.entries,
        registroId,
        const EntriesCompanion(reviewJson: Value(null)),
        motivo: 'revisado por el usuario',
      ),
    );
    return deshacer;
  }
}
