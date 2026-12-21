// Comprueba que las capas no se crucen. Solo usa la biblioteca estándar:
//   dart tool/verificar_arquitectura.dart [raíz]
import 'dart:io';

/// Bibliotecas de Dart que no atan el código a una plataforma.
const _dartPuro = {
  'dart:async',
  'dart:collection',
  'dart:convert',
  'dart:core',
  'dart:math',
  'dart:typed_data',
};

/// Paquetes que un `domain` puede usar: cálculo, nunca infraestructura.
const _paquetesDeDominio = {'motor', 'meta', 'collection'};

final _directiva = RegExp(
  r'^\s*(?:import|export|part)\s+(?!of\b)([^;]+);',
  multiLine: true,
);
final _cadena = RegExp(r'''['"]([^'"]+)['"]''');
final _comentarios = RegExp(r'/\*[\s\S]*?\*/|^\s*//.*$', multiLine: true);

/// Rutas citadas por las directivas, incluidas las condicionales
/// (`import 'a.dart' if (dart.library.io) 'b.dart'`).
Iterable<String> _uris(String codigo) => _directiva
    .allMatches(codigo.replaceAll(_comentarios, ''))
    .expand((d) => _cadena.allMatches(d[1]!))
    .map((c) => c[1]!);

/// Devuelve una línea por cada regla incumplida en [raiz].
List<String> verificarArquitectura(Directory raiz) {
  final base = raiz.absolute.uri;
  final fallos = <String>[];

  String relativa(Uri u) => u.path.substring(base.path.length);

  void revisar(
    String carpeta,
    String? Function(String origen, String uri) regla,
  ) {
    final dir = Directory.fromUri(base.resolve(carpeta));
    if (!dir.existsSync()) return;
    final archivos =
        dir
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    for (final f in archivos) {
      final origen = relativa(f.absolute.uri);
      for (final uri in _uris(f.readAsStringSync())) {
        // Las rutas relativas y las de este mismo paquete se comparan igual.
        final String destino;
        if (uri.startsWith('package:rodaje/')) {
          destino = 'lib/${uri.substring('package:rodaje/'.length)}';
        } else if (uri.contains(':')) {
          destino = uri;
        } else {
          destino = relativa(f.absolute.uri.resolve(uri).normalizePath());
        }
        final motivo = regla(origen, destino);
        if (motivo != null) fallos.add('$origen → $uri: $motivo');
      }
    }
  }

  revisar('packages/motor/lib/', _reglaMotor);
  revisar('lib/', _reglaApp);
  fallos.addAll(_dependenciasDelMotor(base));
  return fallos;
}

String? _reglaMotor(String origen, String destino) {
  if (destino.startsWith('packages/motor/lib/')) return null;
  if (destino.startsWith('package:motor/')) return null;
  if (_dartPuro.contains(destino)) return null;
  return 'el motor es Dart puro y no depende de nada';
}

String? _reglaApp(String origen, String destino) {
  final desde = _Ubicacion(origen), hacia = _Ubicacion(destino);

  if (desde.capa == 'domain') {
    if (hacia.capa == 'data' || hacia.capa == 'presentation') {
      return 'domain no importa ${hacia.capa}';
    }
    if (destino.startsWith('dart:') && !_dartPuro.contains(destino)) {
      return 'domain no usa bibliotecas de plataforma';
    }
    if (destino.startsWith('package:')) {
      final paquete = destino.substring(8).split('/').first;
      if (!_paquetesDeDominio.contains(paquete)) {
        return 'domain no depende del paquete $paquete';
      }
    }
  }
  if (desde.capa == 'data' && hacia.capa == 'presentation') {
    return 'data no importa presentation';
  }
  if (desde.esCore && (hacia.capa != null || hacia.feature != null)) {
    return 'core no conoce al resto de la app';
  }
  final ajena = hacia.feature != null && hacia.feature != desde.feature;
  if (desde.feature != null && ajena && hacia.capa != 'domain') {
    return 'entre funcionalidades solo se usa domain';
  }
  return null;
}

/// Dónde está un archivo: `lib/core`, `lib/data` o `lib/features/<f>/<capa>`.
class _Ubicacion {
  _Ubicacion(String ruta) {
    final p = ruta.split('/');
    if (p.first != 'lib' || p.length < 3) return;
    esCore = p[1] == 'core';
    if (p[1] == 'data') capa = 'data';
    if (p[1] == 'features' && p.length > 3) {
      feature = p[2];
      if (const {'domain', 'data', 'presentation'}.contains(p[3])) capa = p[3];
    }
  }
  bool esCore = false;
  String? feature;
  String? capa;
}

/// El pubspec del motor no debe declarar dependencias de ejecución.
Iterable<String> _dependenciasDelMotor(Uri base) sync* {
  final f = File.fromUri(base.resolve('packages/motor/pubspec.yaml'));
  if (!f.existsSync()) {
    yield 'packages/motor/pubspec.yaml: no existe';
    return;
  }
  if (RegExp(
    r'^dependencies:',
    multiLine: true,
  ).hasMatch(f.readAsStringSync())) {
    yield 'packages/motor/pubspec.yaml: el motor no lleva `dependencies`';
  }
}

void main(List<String> args) {
  final fallos = verificarArquitectura(Directory(args.firstOrNull ?? '.'));
  if (fallos.isEmpty) {
    stdout.writeln('Arquitectura correcta.');
    return;
  }
  fallos.forEach(stderr.writeln);
  stderr.writeln('\n${fallos.length} reglas de arquitectura incumplidas.');
  exitCode = 1;
}
