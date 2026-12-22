import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

import '../db/apertura.dart';

/// Así queda una foto cifrada en el teléfono:
///
/// `RDJF` · versión (1 byte) · nonce (24) · foto cifrada · etiqueta (16)
///
/// Con XChaCha20-Poly1305, como los respaldos. El encabezado y el nombre del
/// archivo van como datos asociados: una foto no se puede hacer pasar por otra.
const _marca = [0x52, 0x44, 0x4A, 0x46];
const _version = 1;
const largoEncabezadoFoto = 5;
const _largoNonce = 24;
const _largoEtiqueta = 16;

/// Si [inicio] es el principio de una foto cifrada. Ni un JPEG ni un PNG
/// empiezan así.
bool esFotoCifrada(List<int> inicio) =>
    inicio.length >= largoEncabezadoFoto &&
    inicio[0] == _marca[0] &&
    inicio[1] == _marca[1] &&
    inicio[2] == _marca[2] &&
    inicio[3] == _marca[3] &&
    inicio[4] == _version;

/// La llave de las fotos: una subclave de la clave de la base, que guarda el
/// almacén seguro del sistema. Se deriva con HKDF-SHA256 para no cifrar dos
/// cosas distintas con la misma clave.
final class LlaveDeFotos {
  LlaveDeFotos.de(ClaveBase base)
    : _clave = SecretKeyData(
        hkdfSha256(_bytes(base.hex), info: utf8.encode('rodaje/adjuntos/1')),
      );

  final SecretKeyData _clave;
  static const _algoritmo = DartXchacha20.poly1305Aead();

  Uint8List cifrar(Uint8List claro, String nombre) {
    final azar = Random.secure();
    final nonce = [for (var i = 0; i < _largoNonce; i++) azar.nextInt(256)];
    final caja = _algoritmo.encryptSync(
      claro,
      secretKey: _clave,
      nonce: nonce,
      aad: _asociados(nombre),
    );
    return Uint8List.fromList([
      ..._marca,
      _version,
      ...nonce,
      ...caja.cipherText,
      ...caja.mac.bytes,
    ]);
  }

  /// `null` si no es una foto cifrada con esta llave y este nombre, o si el
  /// archivo cambió después.
  Uint8List? descifrar(Uint8List sobre, String nombre) {
    const minimo = largoEncabezadoFoto + _largoNonce + _largoEtiqueta;
    if (sobre.length < minimo || !esFotoCifrada(sobre)) return null;
    final fin = sobre.length - _largoEtiqueta;
    try {
      return Uint8List.fromList(
        _algoritmo.decryptSync(
          SecretBox(
            Uint8List.sublistView(
              sobre,
              largoEncabezadoFoto + _largoNonce,
              fin,
            ),
            nonce: Uint8List.sublistView(
              sobre,
              largoEncabezadoFoto,
              largoEncabezadoFoto + _largoNonce,
            ),
            mac: Mac(Uint8List.sublistView(sobre, fin)),
          ),
          secretKey: _clave,
          aad: _asociados(nombre),
        ),
      );
    } on SecretBoxAuthenticationError {
      return null;
    }
  }

  static List<int> _asociados(String nombre) => [
    ..._marca,
    _version,
    ...ascii.encode(nombre),
  ];

  static List<int> _bytes(String hex) => [
    for (var i = 0; i < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ];

  // Nunca se escribe en un registro de errores.
  @override
  String toString() => 'LlaveDeFotos(…)';
}

/// Los primeros 32 bytes de HKDF-SHA256 (RFC 5869). Sin [sal], la del
/// estándar: 32 ceros.
List<int> hkdfSha256(
  List<int> clave, {
  List<int> sal = const [],
  required List<int> info,
}) {
  final hmac = DartHmac.sha256();
  final prk = hmac
      .calculateMacSync(
        clave,
        secretKeyData: SecretKeyData(sal.isEmpty ? List.filled(32, 0) : sal),
        nonce: const [],
      )
      .bytes;
  return hmac
      .calculateMacSync(
        [...info, 1],
        secretKeyData: SecretKeyData(prk),
        nonce: const [],
      )
      .bytes;
}
