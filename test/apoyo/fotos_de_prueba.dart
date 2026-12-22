import 'dart:io';
import 'dart:typed_data';

import 'package:rodaje/core/fotos.dart';

/// Una galería con las fotos que se le pongan.
final class FotosDePrueba implements Fotos {
  List<Foto> galeria = [ficticia('a'), ficticia('b')];
  Exception? fallo;

  /// Dónde están de verdad los archivos. Sin ella ninguna foto existe.
  Directory? carpeta;

  static Foto ficticia(String letra) =>
      Foto(sha256: letra * 64, mime: 'image/jpeg', bytes: 1000);

  @override
  Future<Foto?> tomar() async => (await elegir()).firstOrNull;

  @override
  Future<List<Foto>> elegir() async {
    if (fallo != null) throw fallo!;
    return galeria;
  }

  @override
  Future<Uint8List?> leer(String sha256) async {
    final f = File('${carpeta?.path ?? '/no-existe'}/$sha256');
    return f.existsSync() ? f.readAsBytesSync() : null;
  }
}
