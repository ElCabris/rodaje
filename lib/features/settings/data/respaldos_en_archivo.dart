import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../../../data/db/base.dart';
import '../../../data/respaldo/respaldo.dart';
import '../domain/respaldo.dart';

/// Un archivo mayor no es un respaldo, y leerlo agotaría la memoria.
const _maximo = 512 * 1024 * 1024;

final class RespaldosEnArchivo implements Respaldos {
  RespaldosEnArchivo({
    required this.base,
    required this.archivo,
    required this.alReemplazar,
  });

  final Future<BaseRodaje> Function() base;
  final Future<File> Function() archivo;

  /// La base que estaba abierta ya no sirve y hay que abrirla de nuevo.
  final void Function() alReemplazar;

  @override
  Future<bool> exportar({String? contrasena}) async {
    final bytes = await crearRespaldo(await base(), contrasena: contrasena);
    final destino = await FilePicker.saveFile(
      fileName: nombreRespaldo(DateTime.now()),
      bytes: bytes,
    );
    return destino != null;
  }

  @override
  Future<Uint8List?> elegirArchivo() async {
    // Android no conoce la extensión .bmoto y no sabría filtrarla.
    final elegidos = await FilePicker.pickFiles();
    if (elegidos.isEmpty) return null;
    final elegido = elegidos.first;
    if ((await elegido.length() ?? 0) > _maximo) throw const NoEsRespaldo();
    return elegido.readAsBytes();
  }

  @override
  Future<RestauracionLista> preparar(
    Uint8List bytes, {
    String? contrasena,
  }) async => prepararRestauracion(
    bytes,
    destino: await archivo(),
    contrasena: contrasena,
  );

  @override
  Future<void> aplicar(RestauracionLista lista) async {
    try {
      await reemplazarBase(
        lista as RestauracionEnArchivo,
        actual: await base(),
        archivo: await archivo(),
      );
    } finally {
      // También si falla: la base actual sigue ahí, pero quedó cerrada.
      alReemplazar();
    }
  }
}
