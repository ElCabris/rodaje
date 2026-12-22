import 'dart:io';

import 'package:flutter/services.dart';

import 'apertura.dart';

/// Dónde se guarda la clave de la base cifrada: el almacén seguro del sistema.
abstract interface class Llavero {
  /// Si el teléfono tiene un almacén que la app sepa usar.
  bool get disponible;

  /// `null` si no hay ninguna guardada.
  Future<ClaveBase?> leer();
  Future<void> guardar(ClaveBase clave);
  Future<void> borrar();
}

/// El Android Keystore, por medio de `MainActivity`. En iOS todavía no hay.
final class LlaveroDelSistema implements Llavero {
  const LlaveroDelSistema();

  static const _canal = MethodChannel('app.rodaje/llavero');

  @override
  bool get disponible => Platform.isAndroid;

  @override
  Future<ClaveBase?> leer() async {
    final bytes = await _canal.invokeMethod<Uint8List>('leer');
    if (bytes == null) return null;
    return ClaveBase(
      [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join(),
    );
  }

  @override
  Future<void> guardar(ClaveBase clave) => _canal.invokeMethod<void>(
    'guardar',
    Uint8List.fromList([
      for (var i = 0; i < clave.hex.length; i += 2)
        int.parse(clave.hex.substring(i, i + 2), radix: 16),
    ]),
  );

  @override
  Future<void> borrar() => _canal.invokeMethod<void>('borrar');
}
