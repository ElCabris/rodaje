import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

import '../../features/settings/domain/respaldo.dart';

// Formato, documentado en docs/03-modelo-datos.md:
//   "BMOTO" + 0x01 | longitud de la cabecera (u32 BE) | cabecera JSON | trozos
// Cada trozo es XChaCha20-Poly1305 con la cabecera como dato autenticado y
// nonce = prefijo (19) + contador (u32 BE) + 1 si es el último. Así, quitar,
// repetir o reordenar trozos se detecta igual que alterarlos.
const _magia = [0x42, 0x4D, 0x4F, 0x54, 0x4F];
const _formato = 1;
const _trozo = 64 * 1024;
const _mac = 16;
const _cabeceraMaxima = 4096;

/// Costo de derivar la clave a partir de la contraseña.
final class ParametrosKdf {
  const ParametrosKdf({required this.mib, required this.iteraciones});

  /// Mínimo que recomienda OWASP para Argon2id.
  static const minimo = ParametrosKdf(mib: 19, iteraciones: 2);

  /// Del más caro al más barato.
  static const escalera = [
    ParametrosKdf(mib: 64, iteraciones: 3),
    ParametrosKdf(mib: 64, iteraciones: 2),
    ParametrosKdf(mib: 46, iteraciones: 2),
    ParametrosKdf(mib: 32, iteraciones: 2),
    minimo,
  ];

  final int mib;
  final int iteraciones;

  int get trabajo => mib * iteraciones;

  /// Un archivo hostil podría pedir gigas de memoria antes de poder comprobar
  /// que es auténtico.
  bool get razonable =>
      mib >= 8 && mib <= 256 && iteraciones >= 1 && iteraciones <= 10;

  /// El más caro que se espera que tarde como mucho [limiteMs], según lo que
  /// tardó [minimo] en este teléfono.
  static ParametrosKdf elegir(int msDelMinimo, {int limiteMs = 1500}) =>
      escalera.firstWhere(
        (p) => msDelMinimo * p.trabajo / minimo.trabajo <= limiteMs,
        orElse: () => minimo,
      );

  /// Mide [minimo] aquí y elige. Tarda décimas de segundo: usar un isolate.
  static Future<ParametrosKdf> calibrar() async {
    final reloj = Stopwatch()..start();
    await _derivar('calibración', List.filled(16, 0), minimo);
    return elegir(reloj.elapsedMilliseconds);
  }
}

bool estaCifrado(Uint8List archivo) {
  if (archivo.length < _magia.length + 5) return false;
  for (var i = 0; i < _magia.length; i++) {
    if (archivo[i] != _magia[i]) return false;
  }
  return true;
}

Future<Uint8List> cifrar(
  Uint8List claro,
  String contrasena, {
  required ParametrosKdf kdf,
}) async {
  if (contrasena.isEmpty) throw ArgumentError('Contraseña vacía');
  final sal = SecretKeyData.random(length: 16).bytes;
  final prefijo = SecretKeyData.random(length: 19).bytes;
  final cabecera = utf8.encode(
    jsonEncode({
      'cifrado': 'xchacha20-poly1305',
      'kdf': 'argon2id',
      'memoria_kib': kdf.mib * 1024,
      'iteraciones': kdf.iteraciones,
      'paralelismo': 1,
      'sal': base64Encode(sal),
      'nonce': base64Encode(prefijo),
      'trozo': _trozo,
    }),
  );
  final clave = await _derivar(contrasena, sal, kdf);
  final aead = Xchacha20.poly1305Aead();
  final salida = BytesBuilder(copy: false)
    ..add(_magia)
    ..addByte(_formato)
    ..add(_u32(cabecera.length))
    ..add(cabecera);
  final trozos = claro.isEmpty ? 1 : (claro.length / _trozo).ceil();
  for (var i = 0; i < trozos; i++) {
    final ultimo = i == trozos - 1;
    final caja = await aead.encrypt(
      Uint8List.sublistView(
        claro,
        i * _trozo,
        ultimo ? claro.length : (i + 1) * _trozo,
      ),
      secretKey: clave,
      nonce: _nonce(prefijo, i, ultimo: ultimo),
      aad: cabecera,
    );
    salida
      ..add(caja.cipherText)
      ..add(caja.mac.bytes);
  }
  return salida.takeBytes();
}

Future<Uint8List> descifrar(Uint8List archivo, String contrasena) async {
  if (!estaCifrado(archivo)) throw const NoEsRespaldo();
  if (archivo[_magia.length] > _formato) throw const RespaldoMasNuevo();
  if (archivo[_magia.length] != _formato) throw const NoEsRespaldo();
  const inicio = 6 + 4;
  final largo = ByteData.sublistView(archivo).getUint32(6);
  if (largo > _cabeceraMaxima || inicio + largo > archivo.length) {
    throw const RespaldoDanado('cabecera incompleta');
  }
  final cabecera = Uint8List.sublistView(archivo, inicio, inicio + largo);
  final (:kdf, :sal, :prefijo, :trozo) = _leerCabecera(cabecera);
  final cuerpo = Uint8List.sublistView(archivo, inicio + largo);
  if (cuerpo.length < _mac) throw const RespaldoDanado('está incompleto');

  final clave = await _derivar(contrasena, sal, kdf);
  final aead = Xchacha20.poly1305Aead();
  final claro = BytesBuilder(copy: false);
  final paso = trozo + _mac;
  final trozos = (cuerpo.length / paso).ceil();
  for (var i = 0; i < trozos; i++) {
    final ultimo = i == trozos - 1;
    final fin = ultimo ? cuerpo.length : (i + 1) * paso;
    if (fin - i * paso < _mac) throw const RespaldoDanado('está incompleto');
    try {
      claro.add(
        await aead.decrypt(
          SecretBox(
            Uint8List.sublistView(cuerpo, i * paso, fin - _mac),
            nonce: _nonce(prefijo, i, ultimo: ultimo),
            mac: Mac(Uint8List.sublistView(cuerpo, fin - _mac, fin)),
          ),
          secretKey: clave,
          aad: cabecera,
        ),
      );
    } on SecretBoxAuthenticationError {
      throw i == 0
          ? const ContrasenaErrada()
          : const RespaldoDanado('una parte no coincide');
    }
  }
  return claro.takeBytes();
}

({ParametrosKdf kdf, List<int> sal, List<int> prefijo, int trozo})
_leerCabecera(Uint8List bytes) {
  try {
    final j = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
    if (j['cifrado'] != 'xchacha20-poly1305' ||
        j['kdf'] != 'argon2id' ||
        j['paralelismo'] != 1) {
      throw const RespaldoDanado('usa un cifrado desconocido');
    }
    final kib = j['memoria_kib']! as int;
    final r = (
      kdf: ParametrosKdf(
        mib: kib ~/ 1024,
        iteraciones: j['iteraciones']! as int,
      ),
      sal: base64Decode(j['sal']! as String),
      prefijo: base64Decode(j['nonce']! as String),
      trozo: j['trozo']! as int,
    );
    if (kib % 1024 != 0 ||
        !r.kdf.razonable ||
        r.sal.length != 16 ||
        r.prefijo.length != 19 ||
        r.trozo < 1024 ||
        r.trozo > 16 * 1024 * 1024) {
      throw const RespaldoDanado('la cabecera tiene valores fuera de rango');
    }
    return r;
  } on ErrorRespaldo {
    rethrow;
  } on Object {
    throw const RespaldoDanado('no se entiende la cabecera');
  }
}

Future<SecretKey> _derivar(
  String contrasena,
  List<int> sal,
  ParametrosKdf kdf,
) => DartArgon2id(
  memory: kdf.mib * 1024,
  iterations: kdf.iteraciones,
  parallelism: 1,
  hashLength: 32,
).deriveKey(secretKey: SecretKey(utf8.encode(contrasena)), nonce: sal);

Uint8List _nonce(List<int> prefijo, int indice, {required bool ultimo}) =>
    Uint8List(24)
      ..setAll(0, prefijo)
      ..setAll(19, _u32(indice))
      ..[23] = ultimo ? 1 : 0;

Uint8List _u32(int n) => Uint8List(4)..buffer.asByteData().setUint32(0, n);
