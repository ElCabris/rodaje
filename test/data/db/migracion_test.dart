import 'dart:io';

import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/data/db/base.dart';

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

  test('sin un paso escrito, migrar falla y la base queda igual', () async {
    final esquema = await verificador.schemaAt(1);
    final base = _VersionFutura(esquema.newConnection());
    addTearDown(base.close);
    await expectLater(base.select(base.vehicles).get(), throwsUnsupportedError);
    expect(esquema.rawDatabase.userVersion, 1);
  });
}

class _VersionFutura extends BaseRodaje {
  _VersionFutura(super.e);
  @override
  int get schemaVersion => versionEsquema + 1;
}
