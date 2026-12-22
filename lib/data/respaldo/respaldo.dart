import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';
// Drift envuelve así los errores de la base cuando corre en otro isolate.
// ignore: experimental_member_use
import 'package:drift/remote.dart';
import 'package:motor/motor.dart';
import 'package:sqlite3/sqlite3.dart';

import '../adjuntos/almacen.dart';
import '../db/ajustes.dart';
import '../db/apertura.dart';
import '../db/base.dart';
import '../db/base_antigua.dart';
import '../db/integridad.dart';
import '../../features/settings/domain/respaldo.dart';
import 'paquete.dart';
import 'sobre.dart';

const extensionRespaldo = 'bmoto';

/// `respaldo-2026-12-21.bmoto`
String nombreRespaldo(DateTime cuando) =>
    'respaldo-${Fecha.deInstante(cuando)}.$extensionRespaldo';

/// Crea un respaldo de [base] y lo comprueba leyéndolo de vuelta.
///
/// Sin [contrasena] el archivo queda en claro: quien lo tenga puede leerlo.
Future<Uint8List> crearRespaldo(
  BaseRodaje base, {
  required AlmacenDeAdjuntos adjuntos,
  String? contrasena,
  ParametrosKdf? kdf,
  DateTime Function() ahora = DateTime.now,
  AlAvanzar? alAvanzar,
}) async {
  final creado = ahora();
  alAvanzar?.call(EtapaRespaldo.leer);
  final (tablas, fotos) = await _leerTodo(base);
  final carpeta = adjuntos.carpeta.path, hex = adjuntos.clave?.hex;
  return _enIsolate(alAvanzar, (avisar) async {
    avisar(EtapaRespaldo.fotos);
    // En el respaldo van en claro: lo protege su propia contraseña.
    final almacen = AlmacenDeAdjuntos(
      Directory(carpeta),
      clave: hex == null ? null : ClaveBase(hex),
    );
    final leidas = {for (final sha in fotos) sha: almacen.leer(sha)};
    final paquete = Paquete(
      esquema: versionEsquema,
      creado: creado,
      tablas: tablas,
      adjuntos: {
        for (final MapEntry(key: sha, :value) in leidas.entries) sha: ?value,
      },
      adjuntosFaltantes: {
        for (final MapEntry(key: sha, :value) in leidas.entries)
          if (value == null) sha,
      },
    );
    avisar(contrasena == null ? EtapaRespaldo.armar : EtapaRespaldo.cifrar);
    final claro = empaquetar(paquete);
    final archivo = contrasena == null
        ? claro
        : await cifrar(
            claro,
            contrasena,
            kdf: kdf ?? await ParametrosKdf.calibrar(),
          );
    avisar(EtapaRespaldo.comprobar);
    final leido = await _abrir(archivo, contrasena);
    for (final MapEntry(key: nombre, value: t) in paquete.tablas.entries) {
      if (leido.tablas[nombre]?.sha256 != t.sha256) {
        throw RespaldoDanado('la tabla $nombre no se guardó bien');
      }
    }
    if (leido.adjuntos.length != paquete.adjuntos.length) {
      throw const RespaldoDanado('una foto no se guardó bien');
    }
    return archivo;
  });
}

/// Corre [trabajo] en otro isolate. A [alAvanzar] no se lo puede llevar: le
/// llegan las etapas por un puerto. Las que lleguen después del resultado se
/// pierden, y no importa.
Future<T> _enIsolate<T>(
  AlAvanzar? alAvanzar,
  FutureOr<T> Function(void Function(EtapaRespaldo) avisar) trabajo,
) async {
  final puerto = ReceivePort()
    ..listen((i) => alAvanzar?.call(EtapaRespaldo.values[i as int]));
  try {
    return await _correr(trabajo, puerto.sendPort);
  } finally {
    puerto.close();
  }
}

/// Aparte de [_enIsolate]: un closure viaja con todo lo que capturan los demás
/// closures de su función, y ahí estaría `alAvanzar`, que en la app arrastra
/// la pantalla y no se puede enviar.
Future<T> _correr<T>(
  FutureOr<T> Function(void Function(EtapaRespaldo) avisar) trabajo,
  SendPort envio,
) => Isolate.run(() => trabajo((e) => envio.send(e.index)));

/// Aparte, para que el isolate no intente llevarse la base.
Future<(Map<String, TablaVolcada>, List<String>)> _leerTodo(BaseRodaje base) =>
    base.transaction(
      () async => (await _volcar(base), (await _fotos(base)).keys.toList()),
    );

Future<Paquete> _abrir(Uint8List archivo, String? contrasena) async {
  if (!estaCifrado(archivo)) return desempaquetar(archivo);
  if (contrasena == null) throw const FaltaContrasena();
  return desempaquetar(await descifrar(archivo, contrasena));
}

/// Los ajustes son de cada teléfono: no se respaldan ni se restauran.
const _ajustes = 'app_settings';

typedef _Tabla = ({List<String> columnas, List<String> clave});

/// Tablas de datos según la propia base: sirve para cualquier versión.
Future<Map<String, _Tabla>> _tablasDeDatos(GeneratedDatabase base) async {
  final filas = await base
      .customSelect(
        'SELECT t.name AS tabla, c.name AS columna, c.pk AS clave '
        'FROM sqlite_master t, pragma_table_info(t.name) c '
        "WHERE t.type = 'table' AND t.name NOT LIKE 'sqlite_%' "
        'AND t.name <> ? ORDER BY t.name, c.cid',
        variables: [const Variable(_ajustes)],
      )
      .get();
  final columnas = <String, List<String>>{};
  final claves = <String, Map<int, String>>{};
  for (final f in filas) {
    final tabla = f.read<String>('tabla'), columna = f.read<String>('columna');
    (columnas[tabla] ??= []).add(columna);
    final orden = f.read<int>('clave');
    if (orden > 0) (claves[tabla] ??= {})[orden] = columna;
  }
  return {
    for (final MapEntry(key: tabla, :value) in columnas.entries)
      tabla: (
        columnas: value,
        clave: [
          for (final k in claves[tabla]!.keys.toList()..sort())
            claves[tabla]![k]!,
        ],
      ),
  };
}

String _lista(List<String> nombres) => nombres.map((n) => '"$n"').join(', ');

/// Una sola transacción, para que ninguna escritura quede a medias en la copia.
Future<Map<String, TablaVolcada>> _volcar(GeneratedDatabase base) =>
    base.transaction(
      () async => {
        for (final MapEntry(key: nombre, value: t) in (await _tablasDeDatos(
          base,
        )).entries)
          nombre: TablaVolcada([
            for (final f
                in await base
                    .customSelect(
                      'SELECT ${_lista(t.columnas)} FROM "$nombre" '
                      'ORDER BY ${_lista(t.clave)}',
                    )
                    .get())
              f.data,
          ]),
      },
    );

/// Las fotos de los registros vigentes y la fecha de alguno que la usa.
Future<Map<String, Fecha>> _fotos(GeneratedDatabase base) async => {
  for (final f in await base.customSelect(consultaAdjuntosVigentes).get())
    f.read<String>('sha256'): Fecha.leer(f.read('fecha')),
};

AlmacenDeAdjuntos _fotosDe(File temporal) =>
    AlmacenDeAdjuntos(Directory('${temporal.path}.adjuntos'));

/// La base temporal con un respaldo ya comprobado, y sus fotos al lado.
final class RestauracionEnArchivo implements RestauracionLista {
  const RestauracionEnArchivo._(this._temporal, this.resumen);
  final File _temporal;

  @override
  final ResumenRespaldo resumen;

  @override
  void descartar() => _limpiar(_temporal);
}

/// Carga [archivo] en una base temporal junto a [destino] y lo comprueba todo.
/// La base actual no se toca.
Future<RestauracionEnArchivo> prepararRestauracion(
  Uint8List archivo, {
  required File destino,
  String? contrasena,
  ClaveBase? clave,
  AlAvanzar? alAvanzar,
}) async {
  alAvanzar?.call(EtapaRespaldo.abrir);
  final paquete = await Isolate.run(() => _abrir(archivo, contrasena));
  if (paquete.esquema > versionEsquema) throw const RespaldoMasNuevo();
  final esAntiguo = esquemasAnteriores.containsKey(paquete.esquema);
  if (!esAntiguo && paquete.esquema != versionEsquema) {
    throw RespaldoDanado('no existe el esquema ${paquete.esquema}');
  }

  // En la misma carpeta, para que el reemplazo sea un cambio de nombre.
  final temporal = File('${destino.path}.restaurando');
  _limpiar(temporal);
  try {
    alAvanzar?.call(EtapaRespaldo.cargar);
    if (esAntiguo) {
      await _llenar(
        BaseAntigua(conectar(temporal, clave), paquete.esquema),
        paquete,
      );
    } else {
      await _llenar(BaseRodaje(conectar(temporal, clave)), paquete);
    }
    final carpeta = _fotosDe(temporal).carpeta.path;
    final fotos = paquete.adjuntos, hex = clave?.hex;
    await Isolate.run(() {
      // Como la base que las acompaña: cifradas si ella lo está.
      final almacen = AlmacenDeAdjuntos(
        Directory(carpeta),
        clave: hex == null ? null : ClaveBase(hex),
      );
      fotos.values.forEach(almacen.guardar);
    });
    // Al abrirla se migra si hace falta, con las mismas comprobaciones que una
    // base instalada.
    alAvanzar?.call(EtapaRespaldo.revisar);
    final base = BaseRodaje(conectar(temporal, clave));
    try {
      return RestauracionEnArchivo._(temporal, await _resumir(base, paquete));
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

/// Carga el respaldo en una base recién creada, comprueba que quedó igual y la
/// cierra.
Future<void> _llenar(GeneratedDatabase base, Paquete paquete) async {
  try {
    await _cargar(base, paquete);
    await comprobarIntegridad(base);
    final cargado = await _volcar(base);
    for (final MapEntry(key: nombre, value: t) in paquete.tablas.entries) {
      if (cargado[nombre]!.sha256 != t.sha256) {
        throw RespaldoDanado('la tabla $nombre cambió al cargarla');
      }
    }
  } finally {
    await base.close();
  }
}

Future<void> _cargar(GeneratedDatabase base, Paquete paquete) async {
  final tablas = await _tablasDeDatos(base);
  if (!paquete.tablas.keys.toSet().containsAll(tablas.keys) ||
      paquete.tablas.length != tablas.length) {
    throw const RespaldoDanado('no tiene las tablas esperadas');
  }
  await base.transaction(() async {
    // Las referencias se comprueban al confirmar, no fila a fila.
    await base.customStatement('PRAGMA defer_foreign_keys = ON');
    for (final nombre in tablas.keys) {
      // La base nueva trae datos de fábrica; mandan los del respaldo.
      await base.customStatement('DELETE FROM "$nombre"');
    }
    for (final MapEntry(key: nombre, value: t) in tablas.entries) {
      // Los nombres salen del esquema, nunca del archivo.
      final columnas = t.columnas;
      final sql =
          'INSERT INTO "$nombre" (${_lista(columnas)}) '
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
  final fotos = await _fotos(base);
  return ResumenRespaldo(
    creado: paquete.creado,
    fotos: fotos.length,
    fotosFaltantes: [
      for (final MapEntry(key: sha, :value) in fotos.entries)
        if (!paquete.adjuntos.containsKey(sha)) value,
    ]..sort(),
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
  RestauracionEnArchivo lista, {
  required BaseRodaje actual,
  required File archivo,
  ClaveBase? clave,
}) async {
  final ajustes = [
    for (final a in await actual.select(actual.appSettings).get())
      [a.key, a.valueJson],
  ];
  await actual.close();

  // Lo que se restaura ya está respaldado: no hay que recordarlo.
  final creado = '${Fecha.deInstante(lista.resumen.creado.toLocal())}';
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
      nueva.execute(
        'INSERT OR REPLACE INTO app_settings ("key", value_json) VALUES '
        '(?, json_quote(?)), (?, (SELECT json_quote(CAST(coalesce(max(seq), 0) '
        'AS TEXT)) FROM change_log))',
        [Ajustes.respaldoFecha, creado, Ajustes.respaldoRenglon],
      );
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
    // Antes que la base: si algo falla, solo sobran fotos.
    AlmacenDeAdjuntos.junto(File(ruta)).recibirDe(_fotosDe(File(temporal)));
    // Atómico: si el teléfono se apaga, queda la vieja o la nueva, entera.
    File(temporal).renameSync(ruta);
  });
  return File('$ruta.antes-de-restaurar');
}

const _diarios = ['-journal', '-wal', '-shm'];

void _limpiar(File temporal) {
  _fotosDe(temporal).borrar();
  for (final sufijo in ['', ..._diarios]) {
    final f = File('${temporal.path}$sufijo');
    if (f.existsSync()) f.deleteSync();
  }
}
