import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/verificar_arquitectura.dart';

void main() {
  late Directory raiz;

  setUp(() {
    raiz = Directory.systemTemp.createTempSync('arquitectura');
    addTearDown(() => raiz.deleteSync(recursive: true));
  });

  void escribir(String ruta, String contenido) => File('${raiz.path}/$ruta')
    ..createSync(recursive: true)
    ..writeAsStringSync(contenido);

  List<String> fallosCon(String ruta, String contenido) {
    escribir('packages/motor/pubspec.yaml', 'name: motor\n');
    escribir(ruta, contenido);
    return verificarArquitectura(raiz);
  }

  test('este repositorio cumple las reglas', () {
    expect(verificarArquitectura(Directory.current), isEmpty);
  });

  const prohibidos = {
    'motor con Flutter': (
      'packages/motor/lib/src/a.dart',
      "import 'package:flutter/foundation.dart';",
    ),
    'motor con archivos': ('packages/motor/lib/a.dart', "import 'dart:io';"),
    'motor fuera de su paquete': (
      'packages/motor/lib/a.dart',
      "import '../../../lib/core/tema.dart';",
    ),
    'domain a data, ruta relativa': (
      'lib/features/fuel/domain/a.dart',
      "import '../data/b.dart';",
    ),
    'domain a la data común': (
      'lib/features/fuel/domain/a.dart',
      "import 'package:rodaje/data/db/base.dart';",
    ),
    'domain a presentation, exportando': (
      'lib/features/fuel/domain/a.dart',
      "export '../presentation/b.dart';",
    ),
    'domain con drift': (
      'lib/features/fuel/domain/a.dart',
      "import 'package:drift/drift.dart';",
    ),
    'domain con dart:ui': (
      'lib/features/fuel/domain/a.dart',
      "import 'dart:ui';",
    ),
    'import condicional en varias líneas': (
      'lib/features/fuel/domain/a.dart',
      "import 'ok.dart'\n    if (dart.library.io) '../data/b.dart';",
    ),
    'data a presentation': (
      'lib/data/db/a.dart',
      "import '../../features/fuel/presentation/b.dart';",
    ),
    'core a una funcionalidad': (
      'lib/core/a.dart',
      "import 'package:rodaje/features/fuel/domain/b.dart';",
    ),
    'presentation de otra funcionalidad': (
      'lib/features/fuel/presentation/a.dart',
      "import '../../expenses/presentation/b.dart';",
    ),
  };
  prohibidos.forEach((nombre, caso) {
    test('rechaza: $nombre', () {
      expect(fallosCon(caso.$1, caso.$2), hasLength(1));
    });
  });

  const permitidos = {
    'domain con el motor y core': (
      'lib/features/fuel/domain/a.dart',
      "import 'package:motor/motor.dart';\nimport '../../../core/hlc.dart';",
    ),
    'domain de otra funcionalidad': (
      'lib/features/report/domain/a.dart',
      "import '../../fuel/domain/b.dart';",
    ),
    'presentation con su propio domain': (
      'lib/features/fuel/presentation/a.dart',
      "import 'package:flutter/material.dart';\nimport '../domain/b.dart';",
    ),
    'un import comentado': (
      'lib/features/fuel/domain/a.dart',
      "// import '../data/b.dart';\n/* import 'dart:io'; */",
    ),
  };
  permitidos.forEach((nombre, caso) {
    test('permite: $nombre', () {
      expect(fallosCon(caso.$1, caso.$2), isEmpty);
    });
  });

  test('rechaza dependencias de ejecución en el motor', () {
    final f = fallosCon('lib/a.dart', '');
    expect(f, isEmpty);
    escribir(
      'packages/motor/pubspec.yaml',
      'name: motor\ndependencies:\n  drift: any\n',
    );
    expect(verificarArquitectura(raiz), hasLength(1));
  });
}
