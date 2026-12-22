import 'dart:convert';
import 'dart:io';

import 'package:cryptography/dart.dart';
import 'package:sqlite3/sqlite3.dart';

import 'apertura.dart';
import 'integridad.dart';

/// Así empieza toda base de SQLite sin cifrar. Una cifrada empieza con bytes
/// al azar.
final _cabeceraEnClaro = ascii.encode('SQLite format 3\u0000');

/// Si [archivo] está cifrado. Lo dice el propio archivo, no un ajuste: así
/// nunca se intenta abrir con la clave equivocada. Un archivo vacío o que no
/// existe no lo está.
bool estaCifrada(File archivo) {
  if (!archivo.existsSync() || archivo.lengthSync() == 0) return false;
  final f = archivo.openSync();
  try {
    final inicio = f.readSync(_cabeceraEnClaro.length);
    for (var i = 0; i < _cabeceraEnClaro.length; i++) {
      if (i >= inicio.length || inicio[i] != _cabeceraEnClaro[i]) return true;
    }
    return false;
  } finally {
    f.closeSync();
  }
}

/// Las copias que se guardan junto a la base. Tienen los mismos datos, así
/// que se cifran o descifran con ella.
List<File> copiasDeLaBase(File archivo) => [
  for (final f in archivo.parent.listSync().whereType<File>())
    if (RegExp(
      '^${RegExp.escape(_nombre(archivo))}'
      r'(\.v\d+\.copia|\.antes-de-restaurar)$',
    ).hasMatch(_nombre(f)))
      f,
]..sort((a, b) => a.path.compareTo(b.path));

String _nombre(File f) => f.uri.pathSegments.last;

/// Un cambio de cifrado ya preparado y comprobado, listo para aplicar.
final class CambioDeCifrado {
  CambioDeCifrado._(this.archivo, this.huella, this.reemplazos);

  final File archivo;

  /// Los datos de la base cuando se preparó. Si cambian, no se aplica.
  final String huella;

  /// Cada archivo y la copia ya convertida que lo reemplaza.
  final Map<String, String> reemplazos;

  /// Borra lo preparado sin tocar nada más.
  void descartar() {
    for (final temporal in reemplazos.values) {
      final f = File(temporal);
      if (f.existsSync()) f.deleteSync();
    }
  }
}

/// Algo se escribió en la base mientras se preparaba el cambio.
class BaseCambiada implements Exception {
  const BaseCambiada();
  @override
  String toString() => 'La base cambió mientras se preparaba el cifrado';
}

/// Prepara junto a la base una copia de ella y de cada una de sus copias con
/// el cifrado nuevo: con [nueva], o en claro si es `null`. Cada una se abre
/// con la clave nueva y se compara con su original antes de darla por buena.
///
/// La base puede seguir abierta: `VACUUM INTO` copia un estado coherente. Los
/// originales no se tocan hasta [aplicarCambioDeCifrado].
CambioDeCifrado prepararCambioDeCifrado(
  File archivo, {
  ClaveBase? actual,
  ClaveBase? nueva,
}) {
  final reemplazos = <String, String>{};
  final cambio = CambioDeCifrado._(archivo, '', reemplazos);
  try {
    String? huella;
    for (final f in [archivo, ...copiasDeLaBase(archivo)]) {
      // Una copia hecha antes de cifrar está en claro, y una que se convirtió
      // en un intento interrumpido ya tiene la clave nueva.
      final clave = estaCifrada(f) ? _claveQueAbre(f, [actual, nueva]) : null;
      final yaEsta =
          estaCifrada(f) == (nueva != null) && clave?.hex == nueva?.hex;
      if (yaEsta) {
        if (f.path == archivo.path) huella = _huellaDe(f, clave);
        continue;
      }
      final temporal = File('${f.path}.cifrado.tmp');
      reemplazos[f.path] = temporal.path;
      final h = _convertir(f, temporal, clave: clave, nueva: nueva);
      if (f.path == archivo.path) huella = h;
    }
    return CambioDeCifrado._(archivo, huella!, reemplazos);
  } on Object {
    cambio.descartar();
    rethrow;
  }
}

/// La primera de [candidatas] con que [f] se abre.
ClaveBase? _claveQueAbre(File f, List<ClaveBase?> candidatas) {
  for (final c in candidatas.nonNulls) {
    final db = sqlite3.open(f.path, mode: OpenMode.readOnly);
    try {
      configurarConexion(db, c.hex);
      return c;
    } on BaseIlegible {
      continue;
    } finally {
      db.close();
    }
  }
  throw const BaseIlegible();
}

String _huellaDe(File f, ClaveBase? clave) {
  final db = sqlite3.open(f.path, mode: OpenMode.readOnly);
  try {
    configurarConexion(db, clave?.hex);
    return huellaDeDatos(db);
  } finally {
    db.close();
  }
}

/// Borra lo que dejó un cambio de cifrado interrumpido. Puede estar en claro.
void borrarCambiosInterrumpidos(File archivo) {
  for (final f in archivo.parent.listSync().whereType<File>()) {
    if (_nombre(f).startsWith(_nombre(archivo)) &&
        _nombre(f).endsWith('.cifrado.tmp')) {
      f.deleteSync();
    }
  }
}

/// Reemplaza la base y sus copias por las preparadas. Nadie debe tener la
/// base abierta. Si cambió desde que se preparó, no reemplaza nada.
void aplicarCambioDeCifrado(CambioDeCifrado cambio, {ClaveBase? actual}) {
  try {
    // La base va de última: si algo falla antes, sigue como estaba.
    final orden = [
      for (final o in cambio.reemplazos.keys)
        if (o != cambio.archivo.path) o,
      cambio.archivo.path,
    ];
    // Un diario pendiente de la base vieja se aplicaría sobre la nueva.
    for (final original in orden) {
      for (final sufijo in const ['-journal', '-wal', '-shm']) {
        if (File('$original$sufijo').existsSync()) {
          throw StateError('La base actual no se cerró bien');
        }
      }
    }
    if (_huellaDe(cambio.archivo, actual) != cambio.huella) {
      throw const BaseCambiada();
    }
    for (final original in orden) {
      File(cambio.reemplazos[original]!).renameSync(original);
    }
  } finally {
    cambio.descartar();
  }
}

/// Copia [origen] en [destino] con el cifrado nuevo y la comprueba. Devuelve
/// la huella de los datos.
String _convertir(
  File origen,
  File destino, {
  required ClaveBase? clave,
  required ClaveBase? nueva,
}) {
  if (destino.existsSync()) destino.deleteSync();
  final db = sqlite3.open(origen.path, mode: OpenMode.readOnly);
  try {
    configurarConexion(db, clave?.hex);
    final huella = huellaDeDatos(db);
    // Sale con el mismo cifrado que el origen.
    db.execute('VACUUM INTO ?', [destino.path]);

    final copia = sqlite3.open(destino.path);
    try {
      configurarConexion(copia, clave?.hex);
      // sqlite3mc no cambia la clave de una base en modo WAL.
      copia.execute('PRAGMA journal_mode = DELETE');
      if (nueva != null) {
        copia.execute("PRAGMA cipher = 'chacha20'");
        copia.execute("PRAGMA rekey = 'raw:${nueva.hex}'");
      } else {
        copia.execute("PRAGMA rekey = ''");
      }
    } finally {
      copia.close();
    }

    if (estaCifrada(destino) != (nueva != null)) {
      throw const CopiaInvalida('el cifrado no cambió');
    }
    final comprobada = sqlite3.open(destino.path, mode: OpenMode.readOnly);
    try {
      configurarConexion(comprobada, nueva?.hex);
      exigirIntegridad(
        comprobada.select(consultaIntegridad),
        comprobada.select(consultaForaneas),
      );
      if (comprobada.userVersion != db.userVersion) {
        throw const CopiaInvalida('cambió la versión');
      }
      if (huellaDeDatos(comprobada) != huella) {
        throw const CopiaInvalida('los datos no coinciden');
      }
    } finally {
      comprobada.close();
    }
    return huella;
  } finally {
    db.close();
  }
}

/// Resume el esquema y todas las filas de todas las tablas. Dos bases con la
/// misma huella tienen los mismos datos, cifradas o no.
String huellaDeDatos(Database db) {
  final partes = <String>['v${db.userVersion}'];
  for (final t in db.select(
    "SELECT name, sql FROM sqlite_master WHERE type IN ('table', 'index', "
    "'view', 'trigger') ORDER BY type, name",
  )) {
    partes.add('${t['name']}:${t['sql']}');
  }
  for (final t in db.select(
    "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
  )) {
    final filas = [
      for (final f in db.select('SELECT * FROM "${t['name']}"'))
        jsonEncode([
          for (final v in f.values) v is List<int> ? base64.encode(v) : v,
        ]),
    ]..sort();
    partes
      ..add('#${t['name']}:${filas.length}')
      ..addAll(filas);
  }
  final h = const DartSha256().hashSync(utf8.encode(partes.join('\n')));
  return base64.encode(h.bytes);
}
