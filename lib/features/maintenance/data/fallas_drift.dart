import 'package:drift/drift.dart';
import 'package:motor/motor.dart';

import '../../../data/db/base.dart';
import '../../../data/db/escritura.dart';
import '../../../data/db/registros.dart';
import '../../timeline/domain/registro.dart';
import '../domain/falla.dart';

final class FallasDrift implements RepositorioFallas {
  FallasDrift(this._base, this._escritor);
  final BaseRodaje _base;
  final Escritor _escritor;

  @override
  Stream<List<Falla>> observar(String motoId) => _base
      .customSelect(
        'SELECT t.id, t.occurred_on, d.symptom, d.severity, d.component_key, '
        // Una reparación borrada no arregla nada.
        'r.id AS reparacion FROM v_timeline t '
        'JOIN incident_details d ON d.entry_id = t.id '
        'LEFT JOIN entries r ON r.id = d.resolved_by_entry_id '
        'AND r.deleted_at IS NULL WHERE t.vehicle_id = ? '
        'ORDER BY t.occurred_on, t.day_seq, t.id',
        variables: [Variable(motoId)],
        readsFrom: {
          _base.entries,
          _base.odometerSegments,
          _base.incidentDetails,
        },
      )
      .watch()
      .map(
        (filas) => [
          for (final f in filas)
            Falla(
              id: f.read('id'),
              fecha: Fecha.leer(f.read('occurred_on')),
              sintoma: f.read('symptom'),
              gravedad: _gravedad(f.read('severity')),
              parte: _parte(f.read('component_key')),
              reparacionId: f.read('reparacion'),
            ),
        ],
      );

  static GravedadFalla _gravedad(String codigo) =>
      GravedadFalla.values.firstWhere((g) => g.codigo == codigo);

  static ParteDeMoto? _parte(String? codigo) =>
      ParteDeMoto.values.where((p) => p.codigo == codigo).firstOrNull;

  @override
  Future<String> guardar(
    String motoId,
    BorradorFalla b,
    RevisionFalla revision,
  ) {
    _exigir(revision);
    return _escritor.transaccion((e) async {
      final id = await insertarRegistro(
        e,
        _base,
        motoId: motoId,
        tipo: TipoRegistro.falla,
        fecha: b.fecha,
        ubicacion: revision.ubicacion,
        hallazgos: revision.hallazgos,
        nota: b.nota,
      );
      await e.insertar(
        _base.incidentDetails,
        _detalle(b).copyWith(entryId: Value(id)),
      );
      await guardarFotos(e, _base, id, b.fotos);
      return id;
    });
  }

  @override
  Future<BorradorFalla> leer(String id) async {
    final r = await (_base.select(
      _base.entries,
    )..where((x) => x.id.equals(id))).getSingle();
    final d = await (_base.select(
      _base.incidentDetails,
    )..where((x) => x.entryId.equals(id))).getSingle();
    return BorradorFalla(
      fecha: Fecha.leer(r.occurredOn),
      sintoma: d.symptom,
      gravedad: _gravedad(d.severity),
      parte: _parte(d.componentKey),
      lecturaM: r.odometerM,
      nota: r.note,
      fotos: await fotosDe(_base, id),
    );
  }

  @override
  Future<Deshacer> editar(
    String id,
    BorradorFalla b,
    RevisionFalla revision,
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
        nota: Value(b.nota),
      );
      await e.actualizar(
        _base.incidentDetails,
        id,
        _detalle(b),
        motivo: motivoCorreccion,
      );
      await guardarFotos(e, _base, id, b.fotos);
    });
    return deshacer;
  }

  @override
  Future<Deshacer> resolver(String id, {required String? reparacionId}) async {
    final (_, deshacer) = await _escritor.reversible(
      (e) => enlazarReparacion(e, _base, id, reparacionId),
    );
    return deshacer;
  }

  static void _exigir(RevisionFalla r) {
    if (!r.sePuedeGuardar) {
      throw ArgumentError('Falla: ${r.faltaSintoma} ${r.hallazgos}');
    }
  }

  static IncidentDetailsCompanion _detalle(BorradorFalla b) =>
      IncidentDetailsCompanion(
        symptom: Value(b.sintoma.trim()),
        severity: Value(b.gravedad.codigo),
        componentKey: Value(b.parte?.codigo),
      );
}

/// Deja la falla arreglada por [reparacionId], que debe ser un mantenimiento de
/// la misma moto. Con `null`, pendiente.
Future<void> enlazarReparacion(
  Escritura e,
  BaseRodaje base,
  String fallaId,
  String? reparacionId,
) async {
  if (reparacionId != null) {
    final valida = await base
        .customSelect(
          'SELECT 1 FROM entries f JOIN entries r '
          'ON r.vehicle_id = f.vehicle_id WHERE f.id = ? AND r.id = ? '
          "AND f.kind = 'incident' AND r.kind = 'maintenance'",
          variables: [Variable(fallaId), Variable(reparacionId)],
        )
        .get();
    if (valida.isEmpty) {
      throw ArgumentError('$reparacionId no puede arreglar $fallaId');
    }
  }
  await e.actualizar(
    base.incidentDetails,
    fallaId,
    IncidentDetailsCompanion(resolvedByEntryId: Value(reparacionId)),
    motivo: reparacionId == null ? 'sigue pendiente' : 'se arregló',
  );
}
