// Mide Argon2id en Dart puro en el dispositivo conectado:
//   flutter run --profile -t tool/medir_argon2.dart
// En modo debug las cifras no sirven: el código no está compilado de antemano.
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

const _parametros = [(19, 2), (32, 2), (46, 2), (64, 2), (64, 3)];

Future<int> _medir((int, int) parametros) async {
  final (mib, iteraciones) = parametros;
  final argon2 = DartArgon2id(
    memory: mib * 1024,
    iterations: iteraciones,
    parallelism: 1,
    hashLength: 32,
  );
  final tiempos = <int>[];
  for (var i = 0; i < 3; i++) {
    final reloj = Stopwatch()..start();
    await argon2.deriveKey(
      secretKey: SecretKey(utf8.encode('contraseña ficticia')),
      nonce: List.filled(16, i),
    );
    tiempos.add(reloj.elapsedMilliseconds);
  }
  return (tiempos..sort())[1];
}

Stream<List<String>> _resultados() async* {
  final lineas = [
    'Modo: ${kReleaseMode
        ? 'release'
        : kProfileMode
        ? 'profile'
        : 'DEBUG (no válido)'}',
  ];
  yield [...lineas];
  for (final p in _parametros) {
    final linea = '${p.$1} MiB, t=${p.$2}: ${await compute(_medir, p)} ms';
    debugPrint('ARGON2 $linea');
    yield [...lineas..add(linea)];
  }
  yield [...lineas..add('Listo.')];
}

void main() {
  final resultados = _resultados();
  runApp(
    MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Argon2id')),
        body: StreamBuilder(
          stream: resultados,
          builder: (_, s) => ListView(
            padding: const EdgeInsets.all(24),
            children: [for (final l in s.data ?? const <String>[]) Text(l)],
          ),
        ),
      ),
    ),
  );
}
