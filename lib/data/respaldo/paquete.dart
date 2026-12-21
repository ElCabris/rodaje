import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:cryptography/dart.dart';

import '../../features/settings/domain/respaldo.dart';

const _formato = 1;
const _manifiesto = 'manifest.json';

/// Un respaldo con más texto que esto no es de una moto: es un archivo hecho
/// para agotar la memoria.
const _limite = 512 * 1024 * 1024;

/// Filas de una tabla, en orden y ya como líneas JSON.
final class TablaVolcada {
  TablaVolcada(this.filas) : jsonl = _enLineas(filas);
  TablaVolcada._(this.filas, this.jsonl);

  final List<Map<String, Object?>> filas;
  final Uint8List jsonl;

  String get sha256 => _sha256(jsonl);

  static Uint8List _enLineas(List<Map<String, Object?>> filas) =>
      utf8.encode([for (final f in filas) '${jsonEncode(f)}\n'].join());
}

/// Contenido de un respaldo, ya comprobado contra su manifiesto.
final class Paquete {
  const Paquete({
    required this.esquema,
    required this.creado,
    required this.tablas,
  });

  final int esquema;
  final DateTime creado;
  final Map<String, TablaVolcada> tablas;
}

/// Un ZIP corriente: se puede abrir y leer sin la app.
Uint8List empaquetar(Paquete p) {
  final zip = Archive()
    ..add(
      ArchiveFile.string(
        _manifiesto,
        const JsonEncoder.withIndent('  ').convert({
          'app': 'rodaje',
          'formato': _formato,
          'esquema': p.esquema,
          'creado': p.creado.toUtc().toIso8601String(),
          'tablas': {
            for (final MapEntry(key: nombre, value: t) in p.tablas.entries)
              nombre: {'filas': t.filas.length, 'sha256': t.sha256},
          },
        }),
      ),
    );
  for (final MapEntry(key: nombre, value: t) in p.tablas.entries) {
    zip.add(ArchiveFile.bytes('data/$nombre.jsonl', t.jsonl));
  }
  return ZipEncoder().encodeBytes(zip);
}

/// Lee y comprueba. Lo que devuelve coincide fila a fila con su manifiesto.
Paquete desempaquetar(Uint8List bytes) {
  // Todo ZIP empieza por la firma de su primera entrada.
  if (bytes.length < 4 || bytes[0] != 0x50 || bytes[1] != 0x4B) {
    throw const NoEsRespaldo();
  }
  final Map<String, ArchiveFile> archivos;
  try {
    final zip = ZipDecoder().decodeBytes(bytes, throwOnError: true);
    archivos = {for (final f in zip.files) f.name: f};
  } on FormatException {
    throw const RespaldoDanado('el archivo está incompleto');
  }
  final declarado = archivos.values.fold(0, (s, f) => s + f.size);
  if (declarado > _limite) throw const RespaldoDanado('es demasiado grande');
  final cabecera = archivos.remove(_manifiesto);
  if (cabecera == null) throw const NoEsRespaldo();

  try {
    final m =
        jsonDecode(utf8.decode(_contenido(cabecera))) as Map<String, Object?>;
    if (m['app'] != 'rodaje') throw const NoEsRespaldo();
    if (m['formato']! as int > _formato) throw const RespaldoMasNuevo();
    final esperadas = m['tablas']! as Map<String, Object?>;
    final tablas = <String, TablaVolcada>{};
    for (final MapEntry(key: nombre, :value) in esperadas.entries) {
      final archivo = archivos.remove('data/$nombre.jsonl');
      if (archivo == null) throw RespaldoDanado('falta la tabla $nombre');
      final jsonl = _contenido(archivo);
      final esperado = value! as Map<String, Object?>;
      if (_sha256(jsonl) != esperado['sha256']) {
        throw RespaldoDanado('la tabla $nombre fue alterada');
      }
      final filas = [
        for (final l in const LineSplitter().convert(utf8.decode(jsonl)))
          jsonDecode(l) as Map<String, Object?>,
      ];
      if (filas.length != esperado['filas']) {
        throw RespaldoDanado('faltan filas en $nombre');
      }
      tablas[nombre] = TablaVolcada._(filas, jsonl);
    }
    if (archivos.isNotEmpty) {
      throw RespaldoDanado('sobra el archivo ${archivos.keys.first}');
    }
    return Paquete(
      esquema: m['esquema']! as int,
      creado: DateTime.parse(m['creado']! as String),
      tablas: tablas,
    );
  } on ErrorRespaldo {
    rethrow;
  } on Object {
    throw const RespaldoDanado('no se entiende el contenido');
  }
}

Uint8List _contenido(ArchiveFile f) {
  final bytes = f.readBytes();
  if (bytes == null || bytes.length != f.size) {
    throw RespaldoDanado('no se pudo leer ${f.name}');
  }
  return bytes;
}

String _sha256(List<int> bytes) => [
  for (final b in const DartSha256().hashSync(bytes).bytes)
    b.toRadixString(16).padLeft(2, '0'),
].join();
