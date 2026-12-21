import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';
// Drift envuelve así los errores de la base cuando corre en otro isolate.
// ignore: experimental_member_use
import 'package:drift/remote.dart';
import 'package:motor/motor.dart';
import 'package:sqlite3/sqlite3.dart';

import '../db/apertura.dart';
import '../db/base.dart';
import '../db/integridad.dart';
import 'errores.dart';
import 'paquete.dart';
import 'sobre.dart';

const extensionRespaldo = 'bmoto';

/// `respaldo-2026-12-21.bmoto`
String nombreRespaldo(DateTime cuando) =>
    'respaldo-${Fecha.deInstante(cuando)}.$extensionRespaldo';

/// Lo que hay dentro de un respaldo, para decidir antes de reemplazar nada.
final class ResumenRespaldo {
  const ResumenRespaldo({
    required this.creado,
    required this.motos,
    required this.registros,
    this.desde,
    this.hasta,
  });

  final DateTime creado;
  final List<String> motos;

  /// Registros vigentes, sin contar los borrados.
  final int registros;
  final Fecha? desde;
  final Fecha? hasta;
}

/// Crea un respaldo de [base] y lo comprueba leyéndolo de vuelta.
///
/// Sin [contrasena] el archivo queda en claro: quien lo tenga puede leerlo.
Future<Uint8List> crearRespaldo(
  BaseRodaje base, {
  String? contrasena,
  ParametrosKdf? kdf,
  DateTime Function() ahora = DateTime.now,
}) async {
  final paquete = Paquete(
    esquema: versionEsquema,
    creado: ahora(),
    tablas: await _volcar(base),
  );
  return Isolate.run(() async {
    final claro = empaquetar(paquete);
    final archivo = contrasena == null
        ? claro
        : await cifrar(
            claro,
            contrasena,
            kdf: kdf ?? await ParametrosKdf.calibrar(),
          );
    final leido = await _abrir(archivo, contrasena);
    for (final MapEntry(key: nombre, value: t) in paquete.tablas.entries) {
      if (leido.tablas[nombre]?.sha256 != t.sha256) {
        throw RespaldoDanado('la tabla $nombre no se guardó bien');
      }
    }
    return archivo;
  });
}

Future<Paquete> _abrir(Uint8List archivo, String? contrasena) async {
  if (!estaCifrado(archivo)) return desempaquetar(archivo);
  if (contrasena == null) throw const FaltaContrasena();
  return desempaquetar(await descifrar(archivo, contrasena));
}

/// Los ajustes son de cada teléfono: no se respaldan ni se restauran.
List<TableInfo<Table, Object?>> _tablasDeDatos(BaseRodaje base) => [
  for (final t in base.allTables)
    if (t.actualTableName != base.appSettings.actualTableName) t,
];

/// Una sola transacción, para que ninguna escritura quede a medias en la copia.
Future<Map<String, TablaVolcada>> _volcar(BaseRodaje base) => base.transaction(
  () async => {
    for (final t in _tablasDeDatos(base))
      t.actualTableName: TablaVolcada([
        for (final f
            in await base
                .customSelect(
                  'SELECT * FROM "${t.actualTableName}" ORDER BY '
                  '${[for (final c in t.$primaryKey) '"${c.name}"'].join(', ')}',
                )
                .get())
          f.data,
      ]),
  },
);

/// Un respaldo ya cargado en una base aparte y comprobado. Falta que el usuario
/// confirme: [reemplazarBase] lo aplica y [descartar] lo olvida.
final class RestauracionLista {
  const RestauracionLista._(this._temporal, this.resumen);
  final File _temporal;
  final ResumenRespaldo resumen;

  void descartar() => _limpiar(_temporal);
}

/// Carga [archivo] en una base temporal junto a [destino] y lo comprueba todo.
/// La base actual no se toca.
Future<RestauracionLista> prepararRestauracion(
  Uint8List archivo, {
  required File destino,
  String? contrasena,
  ClaveBase? clave,
}) async {
  final paquete = await Isolate.run(() => _abrir(archivo, contrasena));
  if (paquete.esquema > versionEsquema) throw const RespaldoMasNuevo();
  if (paquete.esquema < versionEsquema) {
    // Con el esquema 2 habrá que crear aquí la base antigua y migrarla. La
    // prueba «restaura todas las versiones publicadas» falla hasta entonces.
    throw RespaldoDanado('esquema ${paquete.esquema} sin migración');
  }

  // En la misma carpeta, para que el reemplazo sea un cambio de nombre.
  final temporal = File('${destino.path}.restaurando');
  _limpiar(temporal);
  try {
    final base = await abrirBase(temporal, clave: clave);
    try {
      await _cargar(base, paquete);
      await comprobarIntegridad(base);
      final cargado = await _volcar(base);
      for (final MapEntry(key: nombre, value: t) in paquete.tablas.entries) {
        if (cargado[nombre]!.sha256 != t.sha256) {
          throw RespaldoDanado('la tabla $nombre cambió al cargarla');
        }
      }
      return RestauracionLista._(temporal, await _resumir(base, paquete));
    } finally {
      await base.close();
    }
  } on ErrorRespaldo {
    _limpiar(temporal);
    rethrow;
  } on BaseDanada catch (e) {
    _limpiar(temporal);
    throw RespaldoDanado(e.detalles.first);
  } on Object catch (e) {
    _limpiar(temporal);
    if (!_incumpleRegla(e)) rethrow;
    throw const RespaldoDanado('hay referencias a datos que no están');
  }
}

/// La base rechazó los datos. Lo demás, como un disco lleno, no es culpa del
/// respaldo y no debe decirse que lo es.
bool _incumpleRegla(Object error) {
  final causa = error is DriftRemoteException ? error.remoteCause : error;
  return causa is SqliteException &&
      causa.resultCode == SqlError.SQLITE_CONSTRAINT;
}

Future<void> _cargar(BaseRodaje base, Paquete paquete) async {
  final tablas = {for (final t in _tablasDeDatos(base)) t.actualTableName: t};
  if (!paquete.tablas.keys.toSet().containsAll(tablas.keys) ||
      paquete.tablas.length != tablas.length) {
    throw const RespaldoDanado('no tiene las tablas esperadas');
  }
  await base.transaction(() async {
    // Las referencias se comprueban al confirmar, no fila a fila.
    await base.customStatement('PRAGMA defer_foreign_keys = ON');
    for (final t in tablas.values) {
      // La base nueva trae categorías de fábrica; mandan las del respaldo.
      await base.customStatement('DELETE FROM "${t.actualTableName}"');
    }
    for (final MapEntry(key: nombre, value: t) in tablas.entries) {
      // Los nombres salen del esquema, nunca del archivo.
      final columnas = [for (final c in t.$columns) c.name];
      final sql =
          'INSERT INTO "$nombre" (${columnas.map((c) => '"$c"').join(', ')}) '
          'VALUES (${List.filled(columnas.length, '?').join(', ')})';
      for (final fila in paquete.tablas[nombre]!.filas) {
        if (fila.length != columnas.length ||
            !columnas.every(fila.containsKey)) {
          throw RespaldoDanado('columnas inesperadas en $nombre');
        }
        final valores = [for (final c in columnas) fila[c]];
        if (valores.any((v) => v != null && v is! num && v is! String)) {
          throw RespaldoDanado('valor inesperado en $nombre');
        }
        try {
          await base.customStatement(sql, valores);
        } on Object catch (e) {
          if (!_incumpleRegla(e)) rethrow;
          throw RespaldoDanado('una fila de $nombre no es válida');
        }
      }
    }
  });
}

Future<ResumenRespaldo> _resumir(BaseRodaje base, Paquete paquete) async {
  final motos = await base
      .customSelect(
        'SELECT nickname FROM vehicles WHERE deleted_at IS NULL '
        'ORDER BY created_at, id',
      )
      .get();
  final r = await base
      .customSelect(
        'SELECT count(*) AS n, min(occurred_on) AS desde, '
        'max(occurred_on) AS hasta FROM v_timeline',
      )
      .getSingle();
  Fecha? fecha(String columna) => switch (r.read<String?>(columna)) {
    null => null,
    final f => Fecha.leer(f),
  };
  return ResumenRespaldo(
    creado: paquete.creado,
    motos: [for (final m in motos) m.read('nickname')],
    registros: r.read('n'),
    desde: fecha('desde'),
    hasta: fecha('hasta'),
  );
}

/// Pone el respaldo en el lugar de la base actual, que queda en
/// `<archivo>.antes-de-restaurar`. Cierra [actual]: después hay que volver a
/// abrir la base.
Future<File> reemplazarBase(
  RestauracionLista lista, {
  required BaseRodaje actual,
  required File archivo,
  ClaveBase? clave,
}) async {
  final ajustes = [
    for (final a in await actual.select(actual.appSettings).get())
      [a.key, a.valueJson],
  ];
  await actual.close();

  final ruta = archivo.path, temporal = lista._temporal.path;
  final hex = clave?.hex;
  await Isolate.run(() {
    final clave = hex == null ? null : ClaveBase(hex);
    final nueva = sqlite3.open(temporal);
    try {
      configurarConexion(nueva, hex);
      for (final a in ajustes) {
        nueva.execute(
          'INSERT OR REPLACE INTO app_settings ("key", value_json) '
          'VALUES (?, ?)',
          a,
        );
      }
    } finally {
      nueva.close();
    }
    final vieja = sqlite3.open(ruta);
    try {
      configurarConexion(vieja, hex);
      copiarVerificada(vieja, File('$ruta.antes-de-restaurar'), clave: clave);
    } finally {
      vieja.close();
    }
    // Un diario pendiente de la base vieja se aplicaría sobre la nueva.
    for (final sufijo in _diarios) {
      if (File('$ruta$sufijo').existsSync()) {
        throw StateError('La base actual no se cerró bien');
      }
    }
    // Atómico: si el teléfono se apaga, queda la vieja o la nueva, entera.
    File(temporal).renameSync(ruta);
  });
  return File('$ruta.antes-de-restaurar');
}

const _diarios = ['-journal', '-wal', '-shm'];

void _limpiar(File temporal) {
  for (final sufijo in ['', ..._diarios]) {
    final f = File('${temporal.path}$sufijo');
    if (f.existsSync()) f.deleteSync();
  }
}
