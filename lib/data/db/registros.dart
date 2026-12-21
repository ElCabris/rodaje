import 'package:drift/drift.dart';
import 'package:motor/motor.dart';
import 'package:uuid/uuid.dart';

import '../../features/timeline/domain/registro.dart';
import 'base.dart';
import 'escritura.dart';

/// UUIDv7: único entre dispositivos y ordenado por momento de creación.
String nuevoId() => const Uuid().v7();

/// Inserta el renglón común de un registro y hace sitio en su día.
Future<String> insertarRegistro(
  Escritura e,
  BaseRodaje base, {
  required String motoId,
  required TipoRegistro tipo,
  required Fecha fecha,
  required Ubicacion ubicacion,
  String? titulo,
  String? nota,
  String? lugarId,
}) async {
  final id = nuevoId();
  for (final MapEntry(:key, :value) in ubicacion.renumerar.entries) {
    await e.actualizar(
      base.entries,
      key,
      EntriesCompanion(daySeq: Value(value)),
    );
  }
  await e.insertar(
    base.entries,
    EntriesCompanion(
      id: Value(id),
      vehicleId: Value(motoId),
      kind: Value(tipo.codigo),
      occurredOn: Value('$fecha'),
      daySeq: Value(ubicacion.orden),
      segmentId: Value(ubicacion.tableroId),
      odometerM: Value(ubicacion.lecturaM),
      title: Value(_oNulo(titulo)),
      note: Value(_oNulo(nota)),
      placeId: Value(lugarId),
    ),
  );
  return id;
}

String? _oNulo(String? s) => s == null || s.trim().isEmpty ? null : s.trim();
