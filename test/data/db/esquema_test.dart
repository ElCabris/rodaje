import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:sqlite3/sqlite3.dart';

/// Forma de una base, sin depender de cómo se escribió su SQL.
Map<String, Object?> _forma(Database db) {
  List<Map<String, Object?>> filas(String sql) => [
    for (final f in db.select(sql)) {...f},
  ];
  final objetos = db.select(
    'SELECT type, name, sql FROM sqlite_master '
    "WHERE name NOT LIKE 'sqlite_%' ORDER BY type, name",
  );
  return {
    for (final o in objetos)
      '${o['type']} ${o['name']}': switch (o['type']) {
        'table' => {
          'columnas': filas('PRAGMA table_xinfo("${o['name']}")'),
          'foraneas': {
            for (final f in filas('PRAGMA foreign_key_list("${o['name']}")'))
              '${f..remove('id')}',
          },
          'opciones': filas(
            "SELECT strict, wr FROM pragma_table_list('${o['name']}')",
          ),
          'checks': _checks(o['sql'] as String),
        },
        _ => _normal(o['sql'] as String),
      },
  };
}

String _normal(String sql) => sql
    .replaceAll(RegExp(r'--.*'), '')
    .replaceAll('IF NOT EXISTS ', '')
    .replaceAll(RegExp(r'[\s"]+'), '')
    .replaceAll(RegExp(r';$'), '')
    .toLowerCase()
    // Drift escribe el valor por defecto; significa lo mismo.
    .replaceAll('excludenoothers', '');

/// Expresiones CHECK de una tabla, equilibrando paréntesis.
List<String> _checks(String sql) {
  final limpio = _normal(sql);
  final checks = <String>[];
  for (final m in 'check('.allMatches(limpio)) {
    var i = m.end, abiertos = 1;
    while (abiertos > 0) {
      if (limpio[i] == '(') abiertos++;
      if (limpio[i] == ')') abiertos--;
      i++;
    }
    checks.add(limpio.substring(m.end, i - 1));
  }
  return checks..sort();
}

void main() {
  late Database cruda;
  late BaseRodaje base;

  setUp(() async {
    cruda = sqlite3.openInMemory();
    base = BaseRodaje(NativeDatabase.opened(cruda));
    await base.customSelect('SELECT 1').get();
    addTearDown(base.close);
  });

  test('drift crea exactamente el esquema documentado', () {
    final documentada = sqlite3.openInMemory();
    addTearDown(documentada.close);
    documentada.execute(File('docs/schema.sql').readAsStringSync());

    final esperada = _forma(documentada), creada = _forma(cruda);
    expect(creada.keys, esperada.keys);
    for (final objeto in esperada.keys) {
      expect(creada[objeto], esperada[objeto], reason: objeto);
    }

    for (final (tabla, cuantas) in [
      ('expense_categories', 16),
      ('procedures', 35),
    ]) {
      final semilla = 'SELECT * FROM $tabla ORDER BY 1';
      expect(cruda.select(semilla).rows, documentada.select(semilla).rows);
      expect(cruda.select(semilla), hasLength(cuantas));
    }
  });

  test('la base recién creada está en la versión actual y es íntegra', () {
    expect(cruda.userVersion, versionEsquema);
    expect(cruda.select('PRAGMA integrity_check').single.values, ['ok']);
    expect(cruda.select('PRAGMA foreign_key_check'), isEmpty);
    expect(cruda.select('PRAGMA foreign_keys').single.values, [1]);
  });
}
