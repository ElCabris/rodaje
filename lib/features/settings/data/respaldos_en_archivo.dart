import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:motor/motor.dart';

import '../../../data/adjuntos/almacen.dart';
import '../../../data/db/ajustes.dart';
import '../../../data/db/apertura.dart';
import '../../../data/db/base.dart';
import '../../../data/respaldo/respaldo.dart';
import '../domain/respaldo.dart';

/// Un archivo mayor no es un respaldo, y leerlo agotaría la memoria.
const _maximo = 512 * 1024 * 1024;

final class RespaldosEnArchivo implements Respaldos {
  RespaldosEnArchivo({
    required this.base,
    required this.archivo,
    required this.clave,
    required this.alReemplazar,
    this.guardar = _guardarConSelector,
    this.elegir = _elegirConSelector,
  });

  final Future<BaseRodaje> Function() base;
  final Future<File> Function() archivo;

  /// La de la base actual, si está cifrada: la restaurada queda igual.
  final Future<ClaveBase?> Function() clave;

  /// La base que estaba abierta ya no sirve y hay que abrirla de nuevo.
  final void Function() alReemplazar;

  /// Dónde se guarda y de dónde se lee lo decide el usuario en el selector del
  /// sistema, así que la app no necesita permisos de almacenamiento.
  final Future<bool> Function(String nombre, Uint8List bytes) guardar;
  final Future<Uint8List?> Function() elegir;

  static Future<bool> _guardarConSelector(
    String nombre,
    Uint8List bytes,
  ) async => await FilePicker.saveFile(fileName: nombre, bytes: bytes) != null;

  static Future<Uint8List?> _elegirConSelector() async {
    // Android no conoce la extensión .bmoto y no sabría filtrarla.
    final elegidos = await FilePicker.pickFiles();
    if (elegidos.isEmpty) return null;
    final elegido = elegidos.first;
    if ((await elegido.length() ?? 0) > _maximo) throw const NoEsRespaldo();
    return elegido.readAsBytes();
  }

  @override
  Future<bool> exportar({String? contrasena, AlAvanzar? alAvanzar}) async {
    final base = await this.base();
    final ajustes = Ajustes(base);
    // Antes de crearlo: lo que se anote mientras tanto queda sin respaldar.
    final hasta = await ajustes.ultimoRenglon();
    final ahora = DateTime.now();
    final guardado = await guardar(
      nombreRespaldo(ahora),
      await crearRespaldo(
        base,
        adjuntos: AlmacenDeAdjuntos.junto(
          await archivo(),
          clave: await clave(),
        ),
        contrasena: contrasena,
        alAvanzar: alAvanzar,
      ),
    );
    if (guardado) {
      await ajustes.anotarRespaldo(Fecha.deInstante(ahora), hasta: hasta);
    }
    return guardado;
  }

  @override
  Future<Uint8List?> elegirArchivo() => elegir();

  @override
  Future<RestauracionLista> preparar(
    Uint8List bytes, {
    String? contrasena,
    AlAvanzar? alAvanzar,
  }) async => prepararRestauracion(
    bytes,
    destino: await archivo(),
    contrasena: contrasena,
    clave: await clave(),
    alAvanzar: alAvanzar,
  );

  @override
  Future<void> aplicar(RestauracionLista lista) async {
    try {
      await reemplazarBase(
        lista as RestauracionEnArchivo,
        actual: await base(),
        archivo: await archivo(),
        clave: await clave(),
      );
    } finally {
      // También si falla: la base actual sigue ahí, pero quedó cerrada.
      alReemplazar();
    }
  }
}
