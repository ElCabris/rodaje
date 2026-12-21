import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:rodaje/data/adjuntos/almacen.dart';
import 'package:rodaje/data/adjuntos/limpiar_imagen.dart';

const _carpeta = 'test/data/adjuntos';

/// Los dos archivos los genera Pillow con lugar, fecha, equipo, autor,
/// comentarios y un «video» pegado al final. Son ficticios.
Uint8List _leer(String nombre) => File('$_carpeta/$nombre').readAsBytesSync();

Future<(int, int, Uint8List)> _pixeles(Uint8List b) async {
  final codec = await ui.instantiateImageCodec(b);
  final imagen = (await codec.getNextFrame()).image;
  final datos = await imagen.toByteData();
  return (imagen.width, imagen.height, datos!.buffer.asUint8List());
}

void main() {
  for (final (nombre, mime) in [
    ('foto_con_datos.jpg', 'image/jpeg'),
    ('imagen_con_datos.png', 'image/png'),
  ]) {
    test('$mime: se quitan los datos y se ve igual', () async {
      final original = _leer(nombre);
      final sucio = latin1.decode(original);
      expect(sucio, contains('SECRETO'));
      expect(sucio, contains('2026:12:21'));

      final (:bytes, mime: tipo) = limpiarImagen(original);
      expect(tipo, mime);
      final limpio = latin1.decode(bytes);
      expect(limpio, isNot(contains('SECRETO')));
      expect(limpio, isNot(contains('2026:12:21')));
      if (mime == 'image/jpeg') {
        // La foto sigue derecha: solo queda cómo girarla.
        final (ancho, alto, pixeles) = await _pixeles(bytes);
        final (a, b, antes) = await _pixeles(original);
        expect((ancho, alto), (32, 48));
        expect((ancho, alto), (a, b));
        expect(pixeles, antes);
      } else {
        expect(limpio, isNot(contains('eXIf')));
        expect((await _pixeles(bytes)).$1, 48);
      }
      expect(limpiarImagen(bytes).bytes, bytes, reason: 'ya no hay qué quitar');
    });
  }

  test('lo que no se sabe limpiar no se acepta', () {
    final jpg = _leer('foto_con_datos.jpg'),
        png = _leer('imagen_con_datos.png');
    for (final b in [
      Uint8List(0),
      utf8.encode('GIF89a...................'),
      utf8.encode('\x00\x00\x00\x18ftypheic..........'),
      jpg.sublist(0, 400),
      png.sublist(0, png.length - 20),
      Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]),
      Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE1, 0, 0, 0xFF, 0xD9]),
    ]) {
      expect(() => limpiarImagen(b), throwsA(isA<ImagenNoAdmitida>()));
    }
  });

  test('ningún recorte del archivo lo hace fallar de otra forma', () {
    final jpg = _leer('foto_con_datos.jpg');
    for (var n = 0; n < jpg.length; n += 7) {
      try {
        limpiarImagen(jpg.sublist(0, n));
      } on ImagenNoAdmitida {
        continue;
      }
    }
  });

  group('almacén', () {
    late Directory temporal;
    late AlmacenDeAdjuntos almacen;
    setUp(() {
      temporal = Directory.systemTemp.createTempSync('rodaje_adjuntos_');
      almacen = AlmacenDeAdjuntos.junto(File(p.join(temporal.path, 'x.db')));
    });
    tearDown(() => temporal.deleteSync(recursive: true));

    test('guarda una vez, con el nombre de su contenido', () async {
      final foto = File('$_carpeta/foto_con_datos.jpg');
      final a = await almacen.guardarFoto(foto);
      final b = await almacen.guardarFoto(foto);
      expect(a, b);
      final guardada = almacen.archivo(a.sha256);
      expect(almacen.carpeta.listSync().map((f) => f.path), [guardada.path]);
      expect(guardada.lengthSync(), a.bytes);
      expect(sha256Hex(guardada.readAsBytesSync()), a.sha256);
    });

    test('un nombre que no es un SHA-256 no llega al disco', () {
      expect(() => almacen.archivo('../rodaje.db'), throwsArgumentError);
    });

    test('borra solo lo que nadie usa', () {
      final a = almacen.guardar(utf8.encode('a'));
      final b = almacen.guardar(utf8.encode('b'));
      almacen.conservarSolo({b});
      expect(almacen.archivo(a).existsSync(), isFalse);
      expect(almacen.archivo(b).existsSync(), isTrue);
    });
  });
}
