import 'dart:io';
import 'dart:isolate';

import '../../../data/db/apertura.dart';
import '../../../data/db/cifrado.dart';
import '../../../data/db/llavero.dart';
import '../domain/cifrado.dart';

final class CifradoEnArchivo implements CifradoDeBase {
  CifradoEnArchivo({
    required this.archivo,
    required this.llavero,
    required this.cerrar,
    required this.alCambiar,
  });

  final Future<File> Function() archivo;
  final Llavero llavero;

  /// Cierra la base abierta: nadie puede escribir mientras se reemplaza.
  final Future<void> Function() cerrar;

  /// La base cambió de cifrado y hay que abrirla de nuevo.
  final void Function() alCambiar;

  @override
  Future<EstadoCifrado> estado() async {
    if (!llavero.disponible) return EstadoCifrado.noDisponible;
    return estaCifrada(await archivo())
        ? EstadoCifrado.cifrada
        : EstadoCifrado.enClaro;
  }

  @override
  Future<void> activar() async {
    final f = await archivo();
    if (estaCifrada(f)) return;
    // Una que quedó de un intento interrumpido puede tener ya alguna copia.
    final clave = await llavero.leer() ?? ClaveBase.aleatoria();
    // Antes de tocar el archivo: sin la clave guardada no se podría abrir.
    await llavero.guardar(clave);
    await _cambiar(f, nueva: clave);
  }

  @override
  Future<void> desactivar() async {
    final f = await archivo();
    if (!estaCifrada(f)) return;
    final clave = await llavero.leer() ?? (throw const BaseIlegible());
    await _cambiar(f, actual: clave);
    // Solo cuando la base ya está en claro.
    await llavero.borrar();
  }

  Future<void> _cambiar(File f, {ClaveBase? actual, ClaveBase? nueva}) async {
    final ruta = f.path, a = actual?.hex, n = nueva?.hex;
    // Se prepara con la base abierta, que es lo que más tarda.
    var cambio = await Isolate.run(() => _preparar(ruta, a, n));
    try {
      await cerrar();
      try {
        await Isolate.run(() => _aplicar(cambio, a));
      } on BaseCambiada {
        // Algo se escribió mientras tanto. Con la base cerrada ya no puede.
        cambio = await Isolate.run(() => _preparar(ruta, a, n));
        await Isolate.run(() => _aplicar(cambio, a));
      }
    } finally {
      cambio.descartar();
      alCambiar();
    }
  }
}

// Fuera de la clase para que a los isolates solo viaje texto.
ClaveBase? _clave(String? hex) => hex == null ? null : ClaveBase(hex);

CambioDeCifrado _preparar(String ruta, String? actual, String? nueva) =>
    prepararCambioDeCifrado(
      File(ruta),
      actual: _clave(actual),
      nueva: _clave(nueva),
    );

void _aplicar(CambioDeCifrado cambio, String? actual) =>
    aplicarCambioDeCifrado(cambio, actual: _clave(actual));
