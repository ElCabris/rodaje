import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/fotos.dart';
import 'almacen.dart';
import 'limpiar_imagen.dart';

/// Suficiente para leer una factura sin que el respaldo pese de más: una foto
/// queda en unos 300 KB.
const _lado = 1600.0;
const _calidad = 80;

/// La cámara y la galería se abren con las pantallas del sistema, así que la
/// app no pide permiso para usarlas.
final class FotosDelTelefono implements Fotos {
  FotosDelTelefono(this._almacen);
  final Future<AlmacenDeAdjuntos> Function() _almacen;
  final _selector = ImagePicker();

  @override
  Future<Foto?> tomar() async => (await _guardar(() async {
    final foto = await _selector.pickImage(
      source: ImageSource.camera,
      maxWidth: _lado,
      maxHeight: _lado,
      imageQuality: _calidad,
      requestFullMetadata: false,
    );
    return [?foto];
  })).firstOrNull;

  @override
  Future<List<Foto>> elegir() => _guardar(
    () => _selector.pickMultiImage(
      maxWidth: _lado,
      maxHeight: _lado,
      imageQuality: _calidad,
      requestFullMetadata: false,
    ),
  );

  @override
  Future<Uint8List?> leer(String sha256) async =>
      (await _almacen()).leerAparte(sha256);

  /// El selector deja en la carpeta temporal copias con todos sus datos,
  /// incluida la ubicación. Se borran las que aparezcan mientras trabaja.
  Future<List<Foto>> _guardar(Future<List<XFile>> Function() elegir) async {
    final temporal = await getTemporaryDirectory();
    final antes = {for (final f in temporal.listSync()) f.path};
    try {
      final almacen = await _almacen();
      return [
        for (final x in await elegir())
          switch (await almacen.guardarFoto(File(x.path))) {
            (:final sha256, :final mime, :final bytes) => Foto(
              sha256: sha256,
              mime: mime,
              bytes: bytes,
            ),
          },
      ];
    } on ImagenNoAdmitida {
      throw const FotoNoAdmitida();
    } finally {
      for (final f in temporal.listSync()) {
        if (!antes.contains(f.path)) f.deleteSync(recursive: true);
      }
    }
  }
}
