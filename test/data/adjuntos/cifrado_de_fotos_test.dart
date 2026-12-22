import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:rodaje/data/adjuntos/almacen.dart';
import 'package:rodaje/data/adjuntos/igualar_cifrado.dart';
import 'package:rodaje/data/adjuntos/sobre_de_foto.dart';
import 'package:rodaje/data/db/apertura.dart';

import '../../apoyo/llavero_de_prueba.dart';

const _carpeta = 'test/data/adjuntos';
final _clave = ClaveBase('5a' * 32);

List<int> _hex(String s) => [
  for (var i = 0; i < s.length; i += 2)
    int.parse(s.substring(i, i + 2), radix: 16),
];

bool _contiene(List<int> pajar, List<int> aguja) {
  for (var i = 0; i + aguja.length <= pajar.length; i++) {
    var j = 0;
    while (j < aguja.length && pajar[i + j] == aguja[j]) {
      j++;
    }
    if (j == aguja.length) return true;
  }
  return false;
}

/// Lo que delataría una imagen en claro: sus firmas y sus bloques.
void _sinRastrosDeImagen(Uint8List bytes) {
  expect(bytes.take(3), isNot([0xFF, 0xD8, 0xFF]), reason: 'JPEG');
  expect(bytes.take(4), isNot([0x89, 0x50, 0x4E, 0x47]), reason: 'PNG');
  for (final rastro in ['JFIF', 'Exif', 'IHDR', 'IDAT', 'IEND']) {
    expect(_contiene(bytes, ascii.encode(rastro)), isFalse, reason: rastro);
  }
  expect(esFotoCifrada(bytes), isTrue);
}

void main() {
  late Directory temporal;
  late File base;
  setUp(() {
    temporal = Directory.systemTemp.createTempSync('rodaje_cifrado_fotos_');
    base = File(p.join(temporal.path, 'rodaje.db'));
  });
  tearDown(() => temporal.deleteSync(recursive: true));

  AlmacenDeAdjuntos almacen({ClaveBase? clave}) =>
      AlmacenDeAdjuntos.junto(base, clave: clave);

  /// Las dos fotos de prueba, ya limpias, en claro. Devuelve nombre → bytes.
  Future<Map<String, Uint8List>> guardarEnClaro() async {
    final claro = almacen();
    final guardadas = <String, Uint8List>{};
    for (final nombre in ['foto_con_datos.jpg', 'imagen_con_datos.png']) {
      final f = await claro.guardarFoto(File('$_carpeta/$nombre'));
      guardadas[f.sha256] = claro.archivo(f.sha256).readAsBytesSync();
    }
    return guardadas;
  }

  test('la subclave es HKDF-SHA256 (RFC 5869, caso 1)', () {
    expect(
      hkdfSha256(
        List.filled(22, 0x0b),
        sal: _hex('000102030405060708090a0b0c'),
        info: _hex('f0f1f2f3f4f5f6f7f8f9'),
      ),
      _hex('3cb25f25faacd57a90434f64d0362f2a2d2d0a90cf1a5a4c5db02d56ecc4c5bf'),
    );
    expect(LlaveDeFotos.de(_clave).toString(), isNot(contains('5a5a')));
  });

  test('con la clave, el archivo no deja ver la foto y se lee igual', () async {
    final cifrado = almacen(clave: _clave);
    for (final nombre in ['foto_con_datos.jpg', 'imagen_con_datos.png']) {
      final f = await cifrado.guardarFoto(File('$_carpeta/$nombre'));
      final enDisco = cifrado.archivo(f.sha256).readAsBytesSync();
      _sinRastrosDeImagen(enDisco);
      final leida = cifrado.leer(f.sha256)!;
      expect(sha256Hex(leida), f.sha256);
      expect(leida.length, f.bytes);
      expect(await cifrado.leerAparte(f.sha256), leida);
      // Los datos de la cámara se quitaron antes de cifrar.
      final secreto = ascii.encode('SECRETO');
      expect(
        _contiene(File('$_carpeta/$nombre').readAsBytesSync(), secreto),
        isTrue,
      );
      expect(_contiene(leida, secreto), isFalse);
      expect(_contiene(enDisco, secreto), isFalse);
    }
    expect(cifrado.pendientes(cifradas: true), 0);
    expect(cifrado.pendientes(cifradas: false), 2);
  });

  test('sin la clave, con otra o con otro nombre no se puede leer', () {
    final cifrado = almacen(clave: _clave);
    final a = cifrado.guardar(utf8.encode('foto a' * 100));
    final b = cifrado.guardar(utf8.encode('foto b' * 100));
    expect(almacen().leer(a), isNull);
    expect(almacen(clave: ClaveBase('77' * 32)).leer(a), isNull);

    // Un archivo cambiado de nombre no pasa por el otro.
    cifrado.archivo(a).copySync(cifrado.archivo(b).path);
    expect(cifrado.leer(b), isNull);

    // Ni uno alterado.
    final c = cifrado.guardar(utf8.encode('foto c' * 100));
    final bytes = cifrado.archivo(c).readAsBytesSync();
    bytes[40] ^= 1;
    cifrado.archivo(c).writeAsBytesSync(bytes);
    expect(cifrado.leer(c), isNull);
  });

  test(
    'cifrar las que había y volver a dejarlas en claro, idénticas',
    () async {
      final originales = await guardarEnClaro();
      final cifrado = almacen(clave: _clave);
      expect(cifrado.pendientes(cifradas: true), 2);

      expect(cifrado.convertir(cifradas: true), 2);
      for (final MapEntry(key: sha, value: bytes) in originales.entries) {
        _sinRastrosDeImagen(cifrado.archivo(sha).readAsBytesSync());
        expect(cifrado.leer(sha), bytes);
      }
      expect(cifrado.convertir(cifradas: true), 0, reason: 'ya estaban');
      expect(
        cifrado.carpeta.listSync().map((f) => p.basename(f.path)).toSet(),
        originales.keys.toSet(),
        reason: 'no quedan temporales',
      );

      expect(await cifrado.convertirAparte(cifradas: false), 2);
      for (final MapEntry(key: sha, value: bytes) in originales.entries) {
        expect(cifrado.archivo(sha).readAsBytesSync(), bytes);
        expect(almacen().leer(sha), bytes);
      }
    },
  );

  test('una foto que no se puede descifrar no se toca', () async {
    final cifrado = almacen(clave: _clave);
    final sana = cifrado.guardar(utf8.encode('sana' * 100));
    final danada = cifrado.guardar(utf8.encode('dañada' * 100));
    final bytes = cifrado.archivo(danada).readAsBytesSync();
    bytes[bytes.length - 1] ^= 1;
    cifrado.archivo(danada).writeAsBytesSync(bytes);

    expect(cifrado.convertir(cifradas: false), 1);
    expect(cifrado.leer(sana), utf8.encode('sana' * 100));
    expect(cifrado.archivo(danada).readAsBytesSync(), bytes);
  });

  test('una en claro que ya estaba dañada se cifra igual, sin perderla', () {
    final claro = almacen();
    final sha = claro.guardar(utf8.encode('original' * 100));
    final cambiada = utf8.encode('cambiada' * 100);
    claro.archivo(sha).writeAsBytesSync(cambiada);
    final cifrado = almacen(clave: _clave)..convertir(cifradas: true);
    _sinRastrosDeImagen(cifrado.archivo(sha).readAsBytesSync());
    expect(cifrado.leer(sha), isNull, reason: 'sigue sin ser la que era');
    cifrado.convertir(cifradas: false);
    expect(cifrado.archivo(sha).readAsBytesSync(), cambiada);
  });

  test('un cambio interrumpido se lee mezclado y se termina después', () async {
    final originales = await guardarEnClaro();
    final [primera, segunda] = originales.keys.toList();
    final cifrado = almacen(clave: _clave);
    // Como si el teléfono se apagara: una cifrada y la copia a medias de otra.
    final sobre = LlaveDeFotos.de(_clave).cifrar(originales[primera]!, primera);
    cifrado.archivo(primera).writeAsBytesSync(sobre);
    File(
      '${cifrado.archivo(segunda).path}.1.2.cambiando',
    ).writeAsBytesSync(sobre.sublist(0, 100));

    for (final MapEntry(key: sha, value: bytes) in originales.entries) {
      expect(cifrado.leer(sha), bytes);
    }
    expect(cifrado.pendientes(cifradas: true), 1);
    expect(cifrado.convertir(cifradas: true), 1);
    cifrado.conservarSolo(originales.keys.toSet());
    expect(cifrado.carpeta.listSync(), hasLength(2));
    for (final MapEntry(key: sha, value: bytes) in originales.entries) {
      expect(cifrado.leer(sha), bytes);
    }
  });

  test('las fotos nuevas van como diga la clave', () {
    final a = almacen(clave: _clave).guardar(utf8.encode('a' * 50));
    final b = almacen().guardar(utf8.encode('b' * 50));
    expect(esFotoCifrada(almacen().archivo(a).readAsBytesSync()), isTrue);
    expect(esFotoCifrada(almacen().archivo(b).readAsBytesSync()), isFalse);
    expect(
      () => almacen().convertir(cifradas: true),
      throwsStateError,
      reason: 'sin clave no hay con qué',
    );
  });

  group('al abrir la app', () {
    test('quedan como la base: cifradas si ella lo está', () async {
      final originales = await guardarEnClaro();
      await igualarCifradoDeFotos(
        base,
        clave: _clave,
        llavero: LlaveroDePrueba(),
      );
      for (final sha in originales.keys) {
        _sinRastrosDeImagen(almacen().archivo(sha).readAsBytesSync());
      }
    });

    test(
      'con la base en claro se descifran con la clave que sigue guardada',
      () async {
        final originales = await guardarEnClaro();
        almacen(clave: _clave).convertir(cifradas: true);
        final llavero = LlaveroDePrueba()..guardada = _clave;
        await igualarCifradoDeFotos(base, clave: null, llavero: llavero);
        for (final MapEntry(key: sha, value: bytes) in originales.entries) {
          expect(almacen().archivo(sha).readAsBytesSync(), bytes);
        }
        expect(llavero.guardada, isNotNull, reason: 'aquí no se borra');
      },
    );

    test('sin la clave se dejan como están', () async {
      await guardarEnClaro();
      almacen(clave: _clave).convertir(cifradas: true);
      await igualarCifradoDeFotos(
        base,
        clave: null,
        llavero: LlaveroDePrueba(),
      );
      expect(almacen().pendientes(cifradas: false), 2);
    });

    test('sin fotos ni carpeta no hace nada', () async {
      await igualarCifradoDeFotos(
        base,
        clave: _clave,
        llavero: LlaveroDePrueba(),
      );
      expect(almacen().carpeta.existsSync(), isFalse);
    });
  });
}
