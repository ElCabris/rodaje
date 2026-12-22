import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:motor/motor.dart';
import 'package:uuid/data.dart';
import 'package:uuid/uuid.dart';

import '../../core/fotos.dart';
import '../../features/expenses/domain/gasto.dart';
import '../../features/timeline/domain/registro.dart';
import 'base.dart';
import 'escritura.dart';

var _ultimoMs = 0;

/// UUIDv7: único entre dispositivos y ordenado por momento de creación.
///
/// Dentro de un mismo milisegundo el orden sería al azar y, por ejemplo, los
/// repuestos de una factura saldrían revueltos: cada uno toma el siguiente.
String nuevoId() {
  _ultimoMs = max(DateTime.now().millisecondsSinceEpoch, _ultimoMs + 1);
  return const Uuid().v7(config: V7Options(_ultimoMs, null));
}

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
  String? id,
}) async {
  id ??= nuevoId();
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
      title: Value(oNulo(titulo)),
      note: Value(oNulo(nota)),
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
      v.present ? Value(oNulo(v.value)) : v;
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

/// La línea de dinero de un gasto, sin identificador ni registro.
CostLinesCompanion costoDeGasto(BorradorGasto b) => CostLinesCompanion(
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

/// La única línea de dinero de una tanqueada o de un gasto.
Future<String> lineaDeCosto(BaseRodaje base, String registroId) async =>
    (await (base.select(base.costLines)..where(
              (c) => c.entryId.equals(registroId) & c.deletedAt.isNull(),
            ))
            .getSingle())
        .id;

/// El lugar con ese nombre, sin distinguir mayúsculas. Si no existe, lo crea.
Future<String?> lugarLlamado(
  Escritura e,
  BaseRodaje base,
  String tipo,
  String? nombre,
) async {
  final limpio = oNulo(nombre);
  if (limpio == null) return null;
  final lugares = await (base.select(
    base.places,
  )..where((p) => p.kind.equals(tipo) & p.deletedAt.isNull())).get();
  for (final p in lugares) {
    if (p.name.toLowerCase() == limpio.toLowerCase()) return p.id;
  }
  final id = nuevoId();
  await e.insertar(
    base.places,
    PlacesCompanion(id: Value(id), kind: Value(tipo), name: Value(limpio)),
  );
  return id;
}

/// Las fotos de un registro, en el orden en que se agregaron.
Future<List<Foto>> fotosDe(BaseRodaje base, String registroId) =>
    _fotos(base, (x) => x.entryId.equals(registroId));

/// Las fotos de un documento.
Future<List<Foto>> fotosDeDocumento(BaseRodaje base, String documentoId) =>
    _fotos(base, (x) => x.documentId.equals(documentoId));

Future<List<Foto>> _fotos(
  BaseRodaje base,
  Expression<bool> Function(Attachments) deQuien,
) async => [
  for (final f
      in await (base.select(base.attachments)
            ..where((x) => deQuien(x) & x.deletedAt.isNull())
            ..orderBy([(x) => OrderingTerm.asc(x.id)]))
          .get())
    Foto(
      id: f.id,
      sha256: f.sha256,
      mime: f.mime,
      bytes: f.bytes,
      esFactura: f.kind == 'receipt',
    ),
];

/// Deja las fotos de un registro como en [fotos].
Future<void> guardarFotos(
  Escritura e,
  BaseRodaje base,
  String registroId,
  List<Foto> fotos,
) async => _guardarFotos(
  e,
  fotos,
  antes: await fotosDe(base, registroId),
  tabla: base.attachments,
  clase: (f) => f.esFactura ? 'receipt' : 'photo',
  duena: AttachmentsCompanion(entryId: Value(registroId)),
);

/// Deja las fotos de un documento como en [fotos].
Future<void> guardarFotosDeDocumento(
  Escritura e,
  BaseRodaje base,
  String documentoId,
  List<Foto> fotos,
) async => _guardarFotos(
  e,
  fotos,
  antes: await fotosDeDocumento(base, documentoId),
  tabla: base.attachments,
  clase: (_) => 'document',
  duena: AttachmentsCompanion(documentId: Value(documentoId)),
);

Future<void> _guardarFotos(
  Escritura e,
  List<Foto> fotos, {
  required List<Foto> antes,
  required Attachments tabla,
  required String Function(Foto) clase,
  required AttachmentsCompanion duena,
}) async {
  await borrarSobrantes(e, tabla, antes.map((f) => f.id), {
    for (final f in fotos) f.id,
  });
  for (final f in fotos) {
    final tipo = AttachmentsCompanion(kind: Value(clase(f)));
    await (f.id == null
        ? e.insertar(
            tabla,
            duena.copyWith(
              id: Value(nuevoId()),
              kind: tipo.kind,
              sha256: Value(f.sha256),
              mime: Value(f.mime),
              bytes: Value(f.bytes),
            ),
          )
        : e.actualizar(tabla, f.id!, tipo, motivo: motivoCorreccion));
  }
}

/// Borra lo de [antes] que ya no está y devuelve sus identificadores.
Future<List<String>> borrarSobrantes<D>(
  Escritura e,
  TableInfo<Table, D> tabla,
  Iterable<String?> antes,
  Set<String?> quedan,
) async {
  final sobran = [
    for (final id in antes)
      if (id != null && !quedan.contains(id)) id,
  ];
  for (final id in sobran) {
    await e.borrar(tabla, id, motivo: motivoCorreccion);
  }
  return sobran;
}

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

String? oNulo(String? s) => s == null || s.trim().isEmpty ? null : s.trim();
