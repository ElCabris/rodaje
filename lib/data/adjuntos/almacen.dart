import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/dart.dart';
import 'package:path/path.dart' as p;

import 'limpiar_imagen.dart';

/// Una foto ya limpia y guardada.
typedef FotoGuardada = ({String sha256, String mime, int bytes});

final _nombre = RegExp(r'^[0-9a-f]{64}$');

bool esSha256(String s) => _nombre.hasMatch(s);

/// Las fotos de registros vigentes. `fecha` es la del registro.
const consultaAdjuntosVigentes =
    'SELECT DISTINCT a.sha256, e.occurred_on AS fecha '
    'FROM attachments a JOIN entries e ON e.id = a.entry_id '
    'WHERE a.deleted_at IS NULL AND e.deleted_at IS NULL';

String sha256Hex(List<int> bytes) => [
  for (final b in const DartSha256().hashSync(bytes).bytes)
    b.toRadixString(16).padLeft(2, '0'),
].join();

/// Fotos de los registros, junto a la base. Cada archivo se llama como su
/// SHA-256: la misma foto no se guarda dos veces y un daño se puede detectar.
final class AlmacenDeAdjuntos {
  AlmacenDeAdjuntos(this.carpeta);

  /// La carpeta que corresponde a una base.
  AlmacenDeAdjuntos.junto(File base)
    : carpeta = Directory(p.join(base.parent.path, 'adjuntos'));

  final Directory carpeta;

  File archivo(String sha256) {
    if (!esSha256(sha256)) {
      throw ArgumentError.value(sha256, 'sha256', 'No es un nombre válido');
    }
    return File(p.join(carpeta.path, sha256));
  }

  /// Limpia y guarda la foto de [origen], sin tocarla.
  Future<FotoGuardada> guardarFoto(File origen) {
    final ruta = origen.path, destino = carpeta.path;
    return Isolate.run(() async {
      final (:bytes, :mime) = limpiarImagen(await File(ruta).readAsBytes());
      final sha256 = AlmacenDeAdjuntos(Directory(destino)).guardar(bytes);
      return (sha256: sha256, mime: mime, bytes: bytes.length);
    });
  }

  /// `null` si no está o ya no es la que se guardó.
  Uint8List? leer(String sha256) {
    final f = archivo(sha256);
    if (!f.existsSync()) return null;
    final bytes = f.readAsBytesSync();
    return sha256Hex(bytes) == sha256 ? bytes : null;
  }

  /// [leer] en otro isolate: comprobar una foto no traba la pantalla.
  Future<Uint8List?> leerAparte(String sha256) {
    final ruta = carpeta.path;
    return Isolate.run(() => AlmacenDeAdjuntos(Directory(ruta)).leer(sha256));
  }

  /// Guarda bytes ya limpios y devuelve su nombre.
  String guardar(Uint8List bytes) {
    final sha256 = sha256Hex(bytes);
    final destino = archivo(sha256);
    if (destino.existsSync()) return sha256;
    carpeta.createSync(recursive: true);
    // Con otro nombre hasta que esté completo.
    File('${destino.path}.tmp')
      ..writeAsBytesSync(bytes, flush: true)
      ..renameSync(destino.path);
    return sha256;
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
