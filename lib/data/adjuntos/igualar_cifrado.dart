import 'dart:io';

import 'package:flutter/foundation.dart';

import '../db/apertura.dart';
import '../db/llavero.dart';
import 'almacen.dart';

/// Termina un cambio de cifrado que se interrumpió: las fotos quedan como la
/// base abierta desde [archivo], cifradas si tiene [clave].
///
/// Con la base ya en claro, las que quedaron cifradas se descifran con la
/// clave que sigue en [llavero]: al desactivar el cifrado se borra al final.
/// Sin ella se dejan como están. Si algo falla no se pierde nada: lo que quede
/// se termina la próxima vez.
Future<void> igualarCifradoDeFotos(
  File archivo, {
  required ClaveBase? clave,
  required Llavero llavero,
}) async {
  final cifradas = clave != null;
  try {
    final almacen = AlmacenDeAdjuntos.junto(archivo);
    if (await almacen.pendientesAparte(cifradas: cifradas) == 0) return;
    final llave = clave ?? await llavero.leer();
    if (llave == null) return;
    await AlmacenDeAdjuntos.junto(
      archivo,
      clave: llave,
    ).convertirAparte(cifradas: cifradas);
  } on Object catch (e) {
    debugPrint('No se terminó de cambiar el cifrado de las fotos: $e');
  }
}
