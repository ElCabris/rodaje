// Mide crear y restaurar un respaldo .bmoto en el dispositivo conectado:
//   flutter run --profile -t tool/medir_respaldo.dart
// Usa una base ficticia en la carpeta temporal: no lee ni toca la tuya. En modo
// debug las cifras no sirven: el código no está compilado de antemano.
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:rodaje/data/adjuntos/almacen.dart';
import 'package:rodaje/data/db/apertura.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/db/escritura.dart';
import 'package:rodaje/data/respaldo/respaldo.dart';
import 'package:rodaje/data/respaldo/sobre.dart';

const _contrasena = 'contraseña ficticia';

/// Unos cinco años de uso intenso.
const _lecturas = 2000;
const _fotos = 60, _bytesPorFoto = 300 * 1024;
const _repeticiones = 3;

Future<void> _llenar(BaseRodaje base, AlmacenDeAdjuntos almacen) async {
  // Bytes al azar: no se comprimen, igual que una foto.
  final azar = Random(1);
  final fotos = [
    for (var i = 0; i < _fotos; i++)
      almacen.guardar(
        Uint8List.fromList([
          for (var j = 0; j < _bytesPorFoto; j++) azar.nextInt(256),
        ]),
      ),
  ];
  final escritor = await Escritor.crear(base, dispositivo: 'medicion');
  await escritor.transaccion((e) async {
    await e.insertar(
      base.vehicles,
      const VehiclesCompanion(
        id: Value('v'),
        nickname: Value('Ficticia'),
        make: Value('Ficticia'),
        model: Value('Uno'),
      ),
    );
    await e.insertar(
      base.odometerSegments,
      const OdometerSegmentsCompanion(
        id: Value('s'),
        vehicleId: Value('v'),
        seq: Value(1),
        reason: Value('initial'),
        startedOn: Value('2021-01-01'),
        startReadingM: Value(0),
        openingTotalM: Value(0),
      ),
    );
    for (var i = 0; i < _lecturas; i++) {
      await e.insertar(
        base.entries,
        EntriesCompanion(
          id: Value('r$i'),
          vehicleId: const Value('v'),
          kind: const Value('reading'),
          occurredOn: Value('${Fecha(2021, 1, 1).masDias(i)}'),
          segmentId: const Value('s'),
          odometerM: Value(kmAMetros(i * 20)),
        ),
      );
    }
    for (final (i, sha) in fotos.indexed) {
      await e.insertar(
        base.attachments,
        AttachmentsCompanion(
          id: Value('f$i'),
          entryId: Value('r$i'),
          sha256: Value(sha),
          mime: const Value('image/jpeg'),
          bytes: const Value(_bytesPorFoto),
          kind: const Value('photo'),
        ),
      );
    }
  });
}

Future<int> _cronometrar(Future<void> Function() tarea) async {
  final tiempos = <int>[];
  for (var i = 0; i < _repeticiones; i++) {
    final reloj = Stopwatch()..start();
    await tarea();
    tiempos.add(reloj.elapsedMilliseconds);
  }
  return (tiempos..sort())[_repeticiones ~/ 2];
}

Stream<List<String>> _medir() async* {
  final lineas = <String>[];
  List<String> anotar(String linea) {
    debugPrint('RESPALDO $linea');
    return [...lineas..add(linea)];
  }

  yield anotar(
    'Modo: ${kReleaseMode
        ? 'release'
        : kProfileMode
        ? 'profile'
        : 'DEBUG (no válido)'}',
  );
  final temporal = await getTemporaryDirectory();
  final carpeta = await temporal.createTemp('medicion_');
  final archivo = File(p.join(carpeta.path, 'ficticia.db'));
  final almacen = AlmacenDeAdjuntos.junto(archivo);
  final base = await abrirBase(archivo);
  try {
    await _llenar(base, almacen);
    yield anotar(
      'Datos ficticios: $_lecturas registros y $_fotos fotos de '
      '${_bytesPorFoto ~/ 1024} KB',
    );

    final kdf = await Isolate.run(ParametrosKdf.calibrar);
    yield anotar('Argon2id elegido: ${kdf.mib} MiB, t=${kdf.iteraciones}');

    for (final clave in [null, _contrasena]) {
      final modo = clave == null ? 'sin contraseña' : 'con contraseña';
      late Uint8List respaldo;
      final crear = await _cronometrar(
        () async => respaldo = await crearRespaldo(
          base,
          adjuntos: almacen,
          contrasena: clave,
        ),
      );
      yield anotar(
        'Crear $modo: $crear ms (${(respaldo.length / 1024).round()} KB)',
      );
      final restaurar = await _cronometrar(
        () async => (await prepararRestauracion(
          respaldo,
          destino: archivo,
          contrasena: clave,
        )).descartar(),
      );
      yield anotar('Comprobar y cargar $modo: $restaurar ms');
    }
    yield anotar('Listo.');
  } finally {
    await base.close();
    await carpeta.delete(recursive: true);
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final resultados = _medir();
  runApp(
    MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Respaldo .bmoto')),
        body: StreamBuilder(
          stream: resultados,
          builder: (_, s) => ListView(
            padding: const EdgeInsets.all(24),
            children: [
              for (final l in s.data ?? const <String>[]) Text(l),
              if (s.hasError) Text('Falló: ${s.error}'),
            ],
          ),
        ),
      ),
    ),
  );
}
