import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/data/db/apertura.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/db/escritura.dart';
import 'package:rodaje/data/db/integridad.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory carpeta;
  late File archivo;
  final clave = ClaveBase('0123456789abcdef' * 4);
  final otra = ClaveBase('f' * 64);
  const secreto = 'APODO-FICTICIO-RECONOCIBLE';

  setUp(() {
    carpeta = Directory.systemTemp.createTempSync('rodaje');
    archivo = File('${carpeta.path}/rodaje.db');
    addTearDown(() => carpeta.deleteSync(recursive: true));
  });

  Future<void> crearConUnaMoto({ClaveBase? clave}) async {
    final base = await abrirBase(archivo, clave: clave);
    final escritor = await Escritor.crear(base, dispositivo: 'prueba');
    await escritor.transaccion(
      (e) => e.insertar(
        base.vehicles,
        const VehiclesCompanion(
          id: Value('v1'),
          nickname: Value(secreto),
          make: Value('Ficticia'),
          model: Value('Uno'),
        ),
      ),
    );
    await base.close();
  }

  bool contieneSecreto(File f) =>
      String.fromCharCodes(f.readAsBytesSync()).contains(secreto);

  Database abrirCruda([ClaveBase? clave]) {
    final db = sqlite3.open(archivo.path);
    configurarConexion(db, clave?.hex);
    return db;
  }

  test('el motor cargado es SQLite3MultipleCiphers', () {
    final db = sqlite3.openInMemory();
    addTearDown(db.close);
    expect(db.select('PRAGMA cipher'), isNotEmpty);
    expect(
      db.select('SELECT sqlite3mc_version() AS v').single['v'],
      contains('SQLite3 Multiple Ciphers'),
    );
  });

  test('los datos sobreviven al cierre, con y sin clave', () async {
    for (final k in [null, clave]) {
      if (archivo.existsSync()) archivo.deleteSync();
      await crearConUnaMoto(clave: k);
      final base = await abrirBase(archivo, clave: k);
      final motos = await base.select(base.vehicles).get();
      expect(motos.single.nickname, secreto);
      await base.close();
    }
  });

  test('con clave, el archivo no contiene texto legible', () async {
    await crearConUnaMoto();
    expect(contieneSecreto(archivo), isTrue, reason: 'control: sin clave');
    archivo.deleteSync();
    await crearConUnaMoto(clave: clave);
    expect(contieneSecreto(archivo), isFalse);
  });

  test('con otra clave o sin ella no se abre ni se altera', () async {
    await crearConUnaMoto(clave: clave);
    final antes = archivo.readAsBytesSync();
    await expectLater(
      abrirBase(archivo, clave: otra),
      throwsA(isA<BaseIlegible>()),
    );
    await expectLater(abrirBase(archivo), throwsA(isA<BaseIlegible>()));
    expect(archivo.readAsBytesSync(), antes);
  });

  test('una app antigua no abre ni toca una base más nueva', () async {
    await crearConUnaMoto();
    abrirCruda()
      ..userVersion = 99
      ..close();
    final antes = archivo.readAsBytesSync();
    await expectLater(abrirBase(archivo), throwsA(isA<BaseMasNueva>()));
    expect(archivo.readAsBytesSync(), antes);
  });

  test('la clave no se imprime por accidente', () {
    expect('$clave', isNot(contains('0123')));
    expect(() => ClaveBase("'; DROP"), throwsArgumentError);
  });

  group('copia antes de migrar', () {
    test('no se copia si no hay nada que migrar', () async {
      await crearConUnaMoto();
      expect(prepararArchivo(archivo), isNull);
      expect(carpeta.listSync(), hasLength(1));
    });

    for (final (nombre, k) in [('en claro', null), ('cifrada', clave)]) {
      test('$nombre: la copia es completa y se puede abrir', () async {
        await crearConUnaMoto(clave: k);
        final copia = prepararArchivo(
          archivo,
          clave: k,
          versionApp: versionEsquema + 1,
        )!;
        expect(copia.path, endsWith('.v$versionEsquema.copia'));

        final db = sqlite3.open(copia.path);
        addTearDown(db.close);
        configurarConexion(db, k?.hex);
        expect(db.userVersion, versionEsquema);
        expect(db.select('SELECT nickname FROM vehicles').single.values, [
          secreto,
        ]);
        expect(db.select('SELECT * FROM change_log'), hasLength(1));
        expect(contieneSecreto(copia), k == null);
      });
    }

    test('una copia fallida no reemplaza la anterior', () async {
      await crearConUnaMoto();
      final copia = prepararArchivo(archivo, versionApp: versionEsquema + 1)!;
      final buena = copia.readAsBytesSync();

      final db = abrirCruda();
      addTearDown(db.close);
      db
        ..execute('PRAGMA foreign_keys = OFF')
        ..execute(
          "INSERT INTO wash_details(entry_id, wash_type) VALUES('nadie', 'x')",
        );
      expect(() => copiarVerificada(db, copia), throwsA(isA<BaseDanada>()));
      expect(copia.readAsBytesSync(), buena);
      expect(File('${copia.path}.tmp').existsSync(), isFalse);
    });
  });
}
