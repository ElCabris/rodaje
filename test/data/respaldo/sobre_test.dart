import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/features/settings/domain/respaldo.dart';
import 'package:rodaje/data/respaldo/sobre.dart';

// Barato: aquí se prueba el formato, no la resistencia.
const _kdf = ParametrosKdf(mib: 8, iteraciones: 1);
const _clave = 'contraseña ficticia';

void main() {
  Uint8List datos(int n) =>
      Uint8List.fromList(List.generate(n, (i) => i * 31 % 251));
  Future<Uint8List> sellar(Uint8List d) => cifrar(d, _clave, kdf: _kdf);

  test('ida y vuelta en los bordes de un trozo', () async {
    for (final n in [0, 1, 65535, 65536, 65537, 131072, 200000]) {
      final claro = datos(n);
      expect(await descifrar(await sellar(claro), _clave), claro, reason: '$n');
    }
  });

  test('dos respaldos iguales no se parecen', () async {
    expect(await sellar(datos(100)), isNot(await sellar(datos(100))));
  });

  test('contraseña errada', () async {
    final a = await sellar(datos(100));
    await expectLater(descifrar(a, 'otra'), throwsA(isA<ContrasenaErrada>()));
  });

  group('cualquier alteración se detecta', () {
    late Uint8List archivo;
    late int inicio;
    const paso = 65536 + 16;

    setUp(() async {
      archivo = await sellar(datos(200000));
      inicio = 10 + ByteData.sublistView(archivo).getUint32(6);
    });

    Future<void> rechaza(List<int> bytes) => expectLater(
      descifrar(Uint8List.fromList(bytes), _clave),
      throwsA(isA<ErrorRespaldo>()),
    );

    test('un bit en cualquier zona', () async {
      for (final i in [
        5,
        9,
        inicio - 2,
        inicio,
        inicio + paso,
        archivo.length - 1,
      ]) {
        await rechaza([...archivo]..[i] ^= 1);
      }
    });

    test('truncado, incluso justo entre dos trozos', () async {
      await rechaza(archivo.sublist(0, inicio + paso));
      await rechaza(archivo.sublist(0, inicio + 2 * paso));
      await rechaza(archivo.sublist(0, archivo.length - 1));
      await rechaza(archivo.sublist(0, inicio));
      await rechaza(archivo.sublist(0, 12));
    });

    test('trozos cambiados de orden o repetidos', () async {
      final uno = archivo.sublist(inicio, inicio + paso);
      final dos = archivo.sublist(inicio + paso, inicio + 2 * paso);
      final cabeza = archivo.sublist(0, inicio);
      final cola = archivo.sublist(inicio + 2 * paso);
      await rechaza([...cabeza, ...dos, ...uno, ...cola]);
      await rechaza([...cabeza, ...uno, ...uno, ...cola]);
      await rechaza([...archivo, ...cola]);
    });
  });

  test('no gasta memoria porque lo pida el archivo', () async {
    final cabecera = utf8.encode(
      jsonEncode({
        'cifrado': 'xchacha20-poly1305',
        'kdf': 'argon2id',
        'memoria_kib': 4 * 1024 * 1024,
        'iteraciones': 1,
        'paralelismo': 1,
        'sal': base64Encode(List.filled(16, 0)),
        'nonce': base64Encode(List.filled(19, 0)),
        'trozo': 65536,
      }),
    );
    final archivo = Uint8List.fromList([
      ...utf8.encode('BMOTO'),
      1,
      0,
      0,
      cabecera.length >> 8,
      cabecera.length & 0xff,
      ...cabecera,
      ...List.filled(32, 0),
    ]);
    await expectLater(
      descifrar(archivo, _clave),
      throwsA(
        isA<RespaldoDanado>().having(
          (e) => e.motivo,
          'motivo',
          contains('rango'),
        ),
      ),
    );
  });

  test('un formato posterior pide actualizar', () async {
    final a = (await sellar(datos(10)))..[5] = 2;
    await expectLater(descifrar(a, _clave), throwsA(isA<RespaldoMasNuevo>()));
  });

  test('elige el costo más alto que cabe en el tiempo', () {
    (int, int) elegir(int ms) {
      final p = ParametrosKdf.elegir(ms);
      return (p.mib, p.iteraciones);
    }

    expect(elegir(100), (64, 3));
    expect(elegir(400), (64, 2));
    expect(elegir(800), (32, 2));
    expect(elegir(5000), (19, 2), reason: 'nunca baja del mínimo');
  });

  test('abre un archivo creado con libsodium', () async {
    // Generado con PyNaCl; ver tool/abrir_respaldo.py.
    final archivo = base64Decode(_deLibsodium);
    expect(
      utf8.decode(await descifrar(archivo, _clave)),
      'Rodaje: vector ficticio',
    );
  });
}

const _deLibsodium =
    'Qk1PVE8BAAAAyXsiY2lmcmFkbyI6ICJ4Y2hhY2hhMjAtcG9seTEzMDUiLCAia2RmIjogImFy'
    'Z29uMmlkIiwgIm1lbW9yaWFfa2liIjogODE5MiwgIml0ZXJhY2lvbmVzIjogMSwgInBhcmFs'
    'ZWxpc21vIjogMSwgInNhbCI6ICJBQUVDQXdRRkJnY0lDUW9MREEwT0R3PT0iLCAibm9uY2Ui'
    'OiAiWkdWbVoyaHBhbXRzYlc1dmNIRnljM1IxZGc9PSIsICJ0cm96byI6IDY1NTM2fcAHLGxw'
    'kYYKdTFrENIbw9WjQLcl5we+Q/z+kZMPVECC8x+3zlrniA==';
