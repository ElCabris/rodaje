import 'dart:io';

import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/db/base_antigua.dart';
import 'package:sqlite3/sqlite3.dart' show Database, sqlite3;

import 'generado/schema.dart';

void main() {
  final verificador = SchemaVerifier(GeneratedHelper());

  // Protege lo publicado: si alguien cambia una tabla sin subir la versión ni
  // escribir su migración, esta prueba falla.
  test('el esquema del código es el que se congeló en su versión', () async {
    // Base creada desde el volcado, comparada con lo que declara el código.
    final base = BaseRodaje(await verificador.startAt(versionEsquema));
    addTearDown(base.close);
    await base.validateDatabaseSchema();
  });

  test('una base nueva coincide con el volcado', () async {
    final base = BaseRodaje(NativeDatabase.memory());
    addTearDown(base.close);
    await verificador.migrateAndValidate(base, versionEsquema);
  });

  test('cada versión tiene su esquema exportado', () {
    for (var v = 1; v <= versionEsquema; v++) {
      expect(File('drift_schemas/drift_schema_v$v.json').existsSync(), isTrue);
    }
    expect(GeneratedHelper.versions, [
      for (var v = 1; v <= versionEsquema; v++) v,
    ]);
  });

  /// Orden real de las columnas, que decide cómo se vuelca un respaldo.
  Map<String, List<Object?>> columnas(Database db) => {
    for (final t in db.select(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%'",
    ))
      t['name'] as String: [
        for (final c in db.select('PRAGMA table_info("${t['name']}")'))
          c['name'],
      ],
  };

  test('de la 1 a la actual conserva los datos', () async {
    final esquema = await verificador.schemaAt(1);
    final cruda = esquema.rawDatabase;
    cruda.execute(_datosV1);
    final base = BaseRodaje(esquema.newConnection());
    addTearDown(base.close);
    await verificador.migrateAndValidate(base, versionEsquema);

    final linea = await base
        .customSelect('SELECT id, total_m, review_json FROM v_timeline')
        .getSingle();
    expect(linea.data, {'id': 'r1', 'total_m': 17600000, 'review_json': null});
    expect(await base.select(base.changeLog).get(), hasLength(1));
    // Igual que una base recién creada, también en el orden de las columnas.
    final nueva = sqlite3.openInMemory();
    final deCero = BaseRodaje(NativeDatabase.opened(nueva));
    addTearDown(deCero.close);
    expect(
      await base.select(base.procedures).get(),
      await deCero.select(deCero.procedures).get(),
    );
    expect(columnas(cruda), columnas(nueva));
  });

  test('los esquemas anteriores que lleva la app son los publicados', () async {
    expect(esquemasAnteriores.keys, [
      for (var v = 1; v < versionEsquema; v++) v,
    ]);
    for (final v in esquemasAnteriores.keys) {
      final cruda = sqlite3.openInMemory();
      final base = BaseAntigua(NativeDatabase.opened(cruda), v);
      addTearDown(base.close);
      await base.customSelect('SELECT 1').get();
      final oficial = await verificador.schemaAt(v);
      const sql =
          'SELECT type, name, sql FROM sqlite_master '
          'WHERE sql IS NOT NULL ORDER BY type, name';
      expect(cruda.select(sql).rows, oficial.rawDatabase.select(sql).rows);
      expect(cruda.userVersion, v);
    }
  });

  test('sin un paso escrito, migrar falla y la base queda igual', () async {
    final esquema = await verificador.schemaAt(versionEsquema);
    final base = _VersionFutura(esquema.newConnection());
    addTearDown(base.close);
    await expectLater(base.select(base.vehicles).get(), throwsUnsupportedError);
    expect(esquema.rawDatabase.userVersion, versionEsquema);
  });
}

class _VersionFutura extends BaseRodaje {
  _VersionFutura(super.e);
  @override
  int get schemaVersion => versionEsquema + 1;
}

/// Datos ficticios escritos como los guardaba la versión 1.
const _datosV1 = '''
INSERT INTO vehicles(id, nickname, make, model, created_at, updated_at, hlc,
  device_id) VALUES ('v1', 'Prueba', 'Ficticia', 'Uno', 1, 1, 'h', 'd');
INSERT INTO odometer_segments(id, vehicle_id, seq, reason, started_on,
  start_reading_m, opening_total_m, created_at, updated_at, hlc, device_id)
  VALUES ('s1', 'v1', 1, 'initial', '2026-03-01', 17600000, 17600000, 1, 1,
  'h', 'd');
INSERT INTO entries(id, vehicle_id, kind, occurred_on, segment_id, odometer_m,
  created_at, updated_at, hlc, device_id)
  VALUES ('r1', 'v1', 'reading', '2026-03-01', 's1', 17600000, 1, 1, 'h', 'd');
INSERT INTO change_log(table_name, row_id, op, hlc, device_id)
  VALUES ('entries', 'r1', 'insert', 'h', 'd');
''';
