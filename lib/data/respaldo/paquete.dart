import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../adjuntos/almacen.dart';
import '../../features/settings/domain/respaldo.dart';

/// 1: tablas. 2: además, las fotos.
const _formato = 2;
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

  String get sha256 => sha256Hex(jsonl);

  static Uint8List _enLineas(List<Map<String, Object?>> filas) =>
      utf8.encode([for (final f in filas) '${jsonEncode(f)}\n'].join());
}

/// Contenido de un respaldo, ya comprobado contra su manifiesto.
final class Paquete {
  const Paquete({
    required this.esquema,
    required this.creado,
    required this.tablas,
    this.adjuntos = const {},
    this.adjuntosFaltantes = const {},
  });

  final int esquema;
  final DateTime creado;
  final Map<String, TablaVolcada> tablas;

  /// Fotos por su SHA-256.
  final Map<String, Uint8List> adjuntos;

  /// Las que ya no estaban al crear el respaldo, o llegaron dañadas.
  final Set<String> adjuntosFaltantes;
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
          'adjuntos': {
            for (final MapEntry(key: sha, :value) in p.adjuntos.entries)
              sha: value.length,
          },
          'adjuntos_faltantes': [...p.adjuntosFaltantes],
        }),
      ),
    );
  for (final MapEntry(key: nombre, value: t) in p.tablas.entries) {
    zip.add(ArchiveFile.bytes('data/$nombre.jsonl', t.jsonl));
  }
  for (final MapEntry(key: sha, :value) in p.adjuntos.entries) {
    // Una foto ya viene comprimida.
    zip.add(ArchiveFile.noCompress('attachments/$sha', value.length, value));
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
      if (sha256Hex(jsonl) != esperado['sha256']) {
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
    // Perder una foto no debe impedir recuperar lo demás.
    final adjuntos = <String, Uint8List>{};
    final faltantes = {
      ...(m['adjuntos_faltantes'] as List<Object?>? ?? const []).cast<String>(),
    };
    for (final sha
        in (m['adjuntos'] as Map<String, Object?>? ?? const {}).keys) {
      if (!esSha256(sha)) throw const RespaldoDanado('una foto sin nombre');
      final bytes = archivos.remove('attachments/$sha')?.readBytes();
      if (bytes != null && sha256Hex(bytes) == sha) {
        adjuntos[sha] = bytes;
      } else {
        faltantes.add(sha);
      }
    }
    if (archivos.isNotEmpty) {
      throw RespaldoDanado('sobra el archivo ${archivos.keys.first}');
    }
    return Paquete(
      esquema: m['esquema']! as int,
      creado: DateTime.parse(m['creado']! as String),
      tablas: tablas,
      adjuntos: adjuntos,
      adjuntosFaltantes: faltantes,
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
