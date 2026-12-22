import 'dart:io';
import 'dart:math' show Random;

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import 'base.dart';
import 'integridad.dart';

/// Clave aleatoria de 256 bits. No es una contraseña: se genera en el teléfono
/// y se guarda en el almacén seguro del sistema.
final class ClaveBase {
  ClaveBase(this.hex) {
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(hex)) {
      throw ArgumentError('La clave debe tener 64 dígitos hexadecimales');
    }
  }

  /// Una clave nueva, del generador seguro del sistema.
  factory ClaveBase.aleatoria() {
    final azar = Random.secure();
    return ClaveBase(
      [
        for (var i = 0; i < 32; i++)
          azar.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ].join(),
    );
  }

  final String hex;

  // Nunca se escribe en un registro de errores.
  @override
  String toString() => 'ClaveBase(…)';
}

/// La app es más antigua que la base. No se toca el archivo.
class BaseMasNueva implements Exception {
  const BaseMasNueva(this.version);
  final int version;
  @override
  String toString() =>
      'La base es de la versión $version y esta app solo conoce la '
      '$versionEsquema. Actualiza Rodaje.';
}

/// El archivo está cifrado con otra clave, o no es una base de datos.
class BaseIlegible implements Exception {
  const BaseIlegible();
  @override
  String toString() => 'No se pudo leer la base con esta clave';
}

/// La copia previa a una migración no coincide con el original.
class CopiaInvalida implements Exception {
  const CopiaInvalida(this.motivo);
  final String motivo;
  @override
  String toString() => 'La copia de seguridad no es válida: $motivo';
}

/// Abre la base en [archivo]. Antes de migrar deja una copia verificada junto
/// al original.
Future<BaseRodaje> abrirBase(File archivo, {ClaveBase? clave}) async {
  if (archivo.existsSync() && archivo.lengthSync() > 0) {
    prepararArchivo(archivo, clave: clave);
  }
  return BaseRodaje(conectar(archivo, clave));
}

QueryExecutor conectar(File archivo, ClaveBase? clave) {
  // Solo viaja texto al isolate; `ClaveBase` se queda aquí.
  final hex = clave?.hex;
  return NativeDatabase.createInBackground(
    archivo,
    setup: (db) => configurarConexion(db, hex),
  );
}

/// Comprueba la versión y, si hace falta migrar, copia el archivo.
/// Devuelve la copia, o `null` si no hizo falta.
File? prepararArchivo(
  File archivo, {
  ClaveBase? clave,
  int versionApp = versionEsquema,
}) {
  final db = sqlite3.open(archivo.path);
  try {
    configurarConexion(db, clave?.hex);
    final version = db.userVersion;
    if (version > versionApp) throw BaseMasNueva(version);
    if (version == 0 || version == versionApp) return null;
    final copia = File('${archivo.path}.v$version.copia');
    copiarVerificada(db, copia, clave: clave);
    return copia;
  } finally {
    db.close();
  }
}

/// Prepara una conexión recién abierta. Debe ejecutarse antes que nada.
void configurarConexion(Database db, String? claveHex) {
  // Dart puede recurrir en silencio al SQLite del sistema si el propio no
  // carga. Con ese, `PRAGMA key` no haría nada y todo se guardaría en claro.
  if (db.select('PRAGMA cipher').isEmpty) {
    throw StateError('Se cargó un SQLite sin cifrado en lugar de sqlite3mc');
  }
  if (claveHex != null) {
    db.execute("PRAGMA cipher = 'chacha20'");
    db.execute("PRAGMA key = 'raw:$claveHex'");
  }
  try {
    db.select('SELECT count(*) FROM sqlite_master');
  } on SqliteException catch (e) {
    if (e.resultCode == SqlError.SQLITE_NOTADB) throw const BaseIlegible();
    rethrow;
  }
}

/// Copia [db] en [destino] con `VACUUM INTO` y la compara con el original.
/// Una copia anterior solo se reemplaza cuando la nueva ya está verificada.
void copiarVerificada(Database db, File destino, {ClaveBase? clave}) {
  final temporal = File('${destino.path}.tmp');
  if (temporal.existsSync()) temporal.deleteSync();
  try {
    db.execute('VACUUM INTO ?', [temporal.path]);
    final copia = sqlite3.open(temporal.path, mode: OpenMode.readOnly);
    try {
      configurarConexion(copia, clave?.hex);
      exigirIntegridad(
        copia.select(consultaIntegridad),
        copia.select(consultaForaneas),
      );
      if (copia.userVersion != db.userVersion) {
        throw const CopiaInvalida('cambió la versión');
      }
      final original = _conteos(db), copiado = _conteos(copia);
      for (final tabla in original.keys) {
        if (original[tabla] != copiado[tabla]) {
          throw CopiaInvalida('faltan filas en $tabla');
        }
      }
    } finally {
      copia.close();
    }
    temporal.renameSync(destino.path);
  } finally {
    if (temporal.existsSync()) temporal.deleteSync();
  }
}

Map<String, int> _conteos(Database db) => {
  for (final t in db.select(
    "SELECT name FROM sqlite_master WHERE type = 'table'",
  ))
    t['name'] as String:
        db.select('SELECT count(*) AS n FROM "${t['name']}"').single['n']
            as int,
};
