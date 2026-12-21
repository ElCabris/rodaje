import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:motor/motor.dart';
import 'package:uuid/uuid.dart';

import '../../features/timeline/domain/registro.dart';
import 'base.dart';
import 'escritura.dart';

/// UUIDv7: único entre dispositivos y ordenado por momento de creación.
String nuevoId() => const Uuid().v7();

/// Queda en `change_log` cuando el usuario corrige un registro.
const motivoCorreccion = 'corrección';

/// Lo que se confirmó sin corregir. `null` si no hay nada por revisar.
String? codigosAJson(Iterable<Hallazgo> hallazgos) {
  final codigos = {
    for (final h in hallazgos)
      if (!h.bloquea) h.codigo.name,
  };
  return codigos.isEmpty ? null : jsonEncode([...codigos]);
}

List<Codigo> codigosDeJson(String? json) => [
  if (json != null)
    for (final nombre in jsonDecode(json) as List<Object?>)
      ?Codigo.values.asNameMap()[nombre],
];

/// Inserta el renglón común de un registro y hace sitio en su día.
Future<String> insertarRegistro(
  Escritura e,
  BaseRodaje base, {
  required String motoId,
  required TipoRegistro tipo,
  required Fecha fecha,
  required Ubicacion ubicacion,
  required List<Hallazgo> hallazgos,
  String? titulo,
  String? nota,
  String? lugarId,
}) async {
  final id = nuevoId();
  await _hacerSitio(e, base, ubicacion);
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
      reviewJson: Value(codigosAJson(hallazgos)),
    ),
  );
  return id;
}

/// Corrige el renglón común de un registro. Con [hallazgos] nulo se conserva la
/// marca «por revisar» que tuviera.
Future<void> actualizarRegistro(
  Escritura e,
  BaseRodaje base,
  String id, {
  required Fecha fecha,
  required Ubicacion ubicacion,
  required List<Hallazgo>? hallazgos,
  Value<String?> titulo = const Value.absent(),
  Value<String?> nota = const Value.absent(),
  Value<String?> lugarId = const Value.absent(),
}) async {
  Value<String?> limpio(Value<String?> v) =>
      v.present ? Value(_oNulo(v.value)) : v;
  await _hacerSitio(e, base, ubicacion);
  await e.actualizar(
    base.entries,
    id,
    EntriesCompanion(
      occurredOn: Value('$fecha'),
      daySeq: Value(ubicacion.orden),
      segmentId: Value(ubicacion.tableroId),
      odometerM: Value(ubicacion.lecturaM),
      title: limpio(titulo),
      note: limpio(nota),
      placeId: lugarId,
      reviewJson: hallazgos == null
          ? const Value.absent()
          : Value(codigosAJson(hallazgos)),
    ),
    motivo: motivoCorreccion,
  );
}

/// La única línea de dinero de una tanqueada o de un gasto.
Future<String> lineaDeCosto(BaseRodaje base, String registroId) async =>
    (await (base.select(base.costLines)..where(
              (c) => c.entryId.equals(registroId) & c.deletedAt.isNull(),
            ))
            .getSingle())
        .id;

Future<void> _hacerSitio(
  Escritura e,
  BaseRodaje base,
  Ubicacion ubicacion,
) async {
  for (final MapEntry(:key, :value) in ubicacion.renumerar.entries) {
    await e.actualizar(
      base.entries,
      key,
      EntriesCompanion(daySeq: Value(value)),
    );
  }
}

String? _oNulo(String? s) => s == null || s.trim().isEmpty ? null : s.trim();
