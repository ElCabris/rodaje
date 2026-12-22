import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/dart.dart';
import 'package:path/path.dart' as p;

import '../db/apertura.dart';
import 'limpiar_imagen.dart';
import 'sobre_de_foto.dart';

/// Una foto ya limpia y guardada.
typedef FotoGuardada = ({String sha256, String mime, int bytes});

final _nombre = RegExp(r'^[0-9a-f]{64}$');

bool esSha256(String s) => _nombre.hasMatch(s);

/// Las fotos de registros y documentos vigentes. `fecha` es la del registro,
/// o la primera que diga el documento.
const consultaAdjuntosVigentes =
    'SELECT DISTINCT a.sha256, '
    'coalesce(e.occurred_on, d.valid_from, d.expires_on) AS fecha '
    'FROM attachments a '
    'LEFT JOIN entries e ON e.id = a.entry_id AND e.deleted_at IS NULL '
    'LEFT JOIN vehicle_documents d '
    'ON d.id = a.document_id AND d.deleted_at IS NULL '
    'WHERE a.deleted_at IS NULL AND (e.id IS NOT NULL OR d.id IS NOT NULL)';

String sha256Hex(List<int> bytes) => [
  for (final b in const DartSha256().hashSync(bytes).bytes)
    b.toRadixString(16).padLeft(2, '0'),
].join();

/// Fotos de los registros, junto a la base. Cada archivo se llama como el
/// SHA-256 de la foto limpia: la misma foto no se guarda dos veces y un daño se
/// puede detectar.
///
/// Con [clave], la de la base cifrada, las fotos nuevas se guardan cifradas
/// ([LlaveDeFotos]). Se leen las de los dos formatos: un cambio de cifrado
/// interrumpido deja algunas de cada uno.
final class AlmacenDeAdjuntos {
  AlmacenDeAdjuntos(this.carpeta, {this.clave})
    : _llave = clave == null ? null : LlaveDeFotos.de(clave);

  /// La carpeta que corresponde a una base.
  AlmacenDeAdjuntos.junto(File base, {ClaveBase? clave})
    : this(Directory(p.join(base.parent.path, 'adjuntos')), clave: clave);

  /// El mismo almacén en otro isolate: allí solo llega texto.
  static AlmacenDeAdjuntos _de(String carpeta, String? clave) =>
      AlmacenDeAdjuntos(
        Directory(carpeta),
        clave: clave == null ? null : ClaveBase(clave),
      );

  final Directory carpeta;
  final ClaveBase? clave;
  final LlaveDeFotos? _llave;

  File archivo(String sha256) {
    if (!esSha256(sha256)) {
      throw ArgumentError.value(sha256, 'sha256', 'No es un nombre válido');
    }
    return File(p.join(carpeta.path, sha256));
  }

  /// Limpia y guarda la foto de [origen], sin tocarla.
  /// Limpia y guarda la foto de [origen], sin tocarla. Los datos de la cámara
  /// y la ubicación se quitan antes de cifrarla.
  Future<FotoGuardada> guardarFoto(File origen) {
    final ruta = origen.path, destino = carpeta.path, hex = clave?.hex;
    return Isolate.run(() async {
      final (:bytes, :mime) = limpiarImagen(await File(ruta).readAsBytes());
      final sha256 = _de(destino, hex).guardar(bytes);
      return (sha256: sha256, mime: mime, bytes: bytes.length);
    });
  }

  /// `null` si no está, ya no es la que se guardó o está cifrada con otra
  /// clave.
  Uint8List? leer(String sha256) {
    final f = archivo(sha256);
    if (!f.existsSync()) return null;
    final claro = _claro(f.readAsBytesSync(), sha256);
    return claro != null && sha256Hex(claro) == sha256 ? claro : null;
  }

  /// [leer] en otro isolate: descifrar y comprobar una foto no traba la
  /// pantalla.
  Future<Uint8List?> leerAparte(String sha256) {
    final ruta = carpeta.path, hex = clave?.hex;
    return Isolate.run(() => _de(ruta, hex).leer(sha256));
  }

  /// Guarda bytes ya limpios y devuelve su nombre.
  String guardar(Uint8List bytes) {
    final sha256 = sha256Hex(bytes);
    final destino = archivo(sha256);
    if (destino.existsSync()) return sha256;
    carpeta.createSync(recursive: true);
    // Con otro nombre hasta que esté completo.
    File('${destino.path}.tmp')
      ..writeAsBytesSync(_llave?.cifrar(bytes, sha256) ?? bytes, flush: true)
      ..renameSync(destino.path);
    return sha256;
  }

  /// Lo que guarda el archivo, descifrado si hace falta.
  Uint8List? _claro(Uint8List bytes, String nombre) =>
      esFotoCifrada(bytes) ? _llave?.descifrar(bytes, nombre) : bytes;

  /// Cuántas fotos no están todavía [cifradas] o en claro, según se pida.
  int pendientes({required bool cifradas}) => [
    for (final f in _fotos())
      if (_estaCifrada(f) != cifradas) f,
  ].length;

  /// Deja todas las fotos [cifradas] o todas en claro.
  ///
  /// Cada una se escribe aparte, se lee de vuelta y se comprueba que da el
  /// mismo SHA-256 que la anterior antes de reemplazarla con un cambio de
  /// nombre: si el teléfono se apaga a medias, cada foto queda entera en una
  /// versión o en la otra. Las que no se pueden descifrar se dejan como están.
  /// Devuelve cuántas cambió.
  int convertir({required bool cifradas}) {
    final llave = _llave;
    if (cifradas && llave == null) {
      throw StateError('Sin clave no se pueden cifrar las fotos');
    }
    var cambiadas = 0;
    for (final f in _fotos()) {
      if (_estaCifrada(f) == cifradas) continue;
      final nombre = p.basename(f.path);
      final claro = _claro(f.readAsBytesSync(), nombre);
      if (claro == null) continue;
      final huella = sha256Hex(claro);
      // Un nombre propio: dos conversiones a la vez no se pisan.
      final temporal = File(
        '${f.path}.${DateTime.now().microsecondsSinceEpoch}.'
        '${Isolate.current.hashCode}.cambiando',
      );
      try {
        temporal.writeAsBytesSync(
          cifradas ? llave!.cifrar(claro, nombre) : claro,
          flush: true,
        );
        final releida = _claro(temporal.readAsBytesSync(), nombre);
        if (releida == null || sha256Hex(releida) != huella) {
          throw StateError('La copia nueva de una foto no coincide');
        }
        temporal.renameSync(f.path);
      } finally {
        if (temporal.existsSync()) temporal.deleteSync();
      }
      cambiadas++;
    }
    return cambiadas;
  }

  /// [convertir] en otro isolate.
  Future<int> convertirAparte({required bool cifradas}) {
    final ruta = carpeta.path, hex = clave?.hex;
    return Isolate.run(() => _de(ruta, hex).convertir(cifradas: cifradas));
  }

  /// [pendientes] en otro isolate.
  Future<int> pendientesAparte({required bool cifradas}) {
    final ruta = carpeta.path;
    return Isolate.run(() => _de(ruta, null).pendientes(cifradas: cifradas));
  }

  /// Los archivos de fotos, sin los temporales.
  Iterable<File> _fotos() => carpeta.existsSync()
      ? carpeta.listSync().whereType<File>().where(
          (f) => esSha256(p.basename(f.path)),
        )
      : const [];

  /// Solo lee el encabezado.
  static bool _estaCifrada(File f) {
    final abierto = f.openSync();
    try {
      return esFotoCifrada(abierto.readSync(largoEncabezadoFoto));
    } finally {
      abierto.closeSync();
    }
  }

  /// Lleva aquí las fotos de [otro], que queda vacío y se borra.
  void recibirDe(AlmacenDeAdjuntos otro) {
    if (!otro.carpeta.existsSync()) return;
    carpeta.createSync(recursive: true);
    for (final f in otro.carpeta.listSync().whereType<File>()) {
      f.renameSync(archivo(p.basename(f.path)).path);
    }
    otro.borrar();
  }

  void borrar() {
    if (carpeta.existsSync()) carpeta.deleteSync(recursive: true);
  }

  /// Borra lo que ya no usa nadie.
  void conservarSolo(Set<String> usados) {
    if (!carpeta.existsSync()) return;
    for (final f in carpeta.listSync().whereType<File>()) {
      if (!usados.contains(p.basename(f.path))) f.deleteSync();
    }
  }
}
