import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/hlc.dart';
import 'base.dart';

/// Única puerta para modificar datos del usuario.
///
/// Cada cambio y su renglón en `change_log` van en la misma transacción: o
/// quedan los dos o ninguno. Ese registro es a la vez auditoría, historial para
/// deshacer y cola de sincronización.
final class Escritor {
  Escritor._(this._base, this._reloj, this._ahora);

  /// Retoma el reloj donde quedó, para que una versión nueva siempre supere a
  /// las guardadas aunque la hora del teléfono haya retrocedido.
  static Future<Escritor> crear(
    BaseRodaje base, {
    required String dispositivo,
    DateTime Function()? ahora,
  }) async {
    final fila = await base
        .customSelect('SELECT max(hlc) AS ultimo FROM change_log')
        .getSingle();
    final ultimo = fila.read<String?>('ultimo');
    return Escritor._(
      base,
      RelojHlc(
        dispositivo,
        ahora: ahora,
        ultimo: ultimo == null ? null : Hlc.leer(ultimo),
      ),
      ahora ?? DateTime.now,
    );
  }

  final BaseRodaje _base;
  final RelojHlc _reloj;
  final DateTime Function() _ahora;

  Future<T> transaccion<T>(Future<T> Function(Escritura e) cuerpo) =>
      _base.transaction(() async {
        final e = Escritura._(_base, _reloj, _ahora);
        try {
          return await cuerpo(e);
        } finally {
          e._cerrada = true;
        }
      });

  /// Como [transaccion], y además devuelve cómo deshacerla entera.
  Future<(T, Future<void> Function())> reversible<T>(
    Future<T> Function(Escritura e) cuerpo,
  ) async {
    late int desde, hasta;
    final resultado = await transaccion((e) async {
      desde = await _ultimoRenglon();
      final r = await cuerpo(e);
      hasta = await _ultimoRenglon();
      return r;
    });
    return (resultado, () => _deshacer(desde, hasta));
  }

  Future<int> _ultimoRenglon() async =>
      (await _base
              .customSelect('SELECT coalesce(max(seq), 0) AS n FROM change_log')
              .getSingle())
          .read('n');

  /// Recorre los cambios del último al primero. Solo devuelve las columnas que
  /// se tocaron, para no pisar lo que haya cambiado después.
  Future<void> _deshacer(int desde, int hasta) => transaccion((e) async {
    final renglones =
        await (_base.select(_base.changeLog)
              ..where((l) => l.seq.isBiggerThanValue(desde))
              ..where((l) => l.seq.isSmallerOrEqualValue(hasta))
              ..orderBy([(l) => OrderingTerm.desc(l.seq)]))
            .get();
    for (final l in renglones) {
      final tabla = _base.allTables.firstWhere(
        (t) => t.actualTableName == l.tableName$,
      );
      switch (l.op) {
        case 'insert' || 'restore':
          await (Escritura._sinBorradoLogico(tabla) ? e.quitar : e.borrar)(
            tabla,
            l.rowId,
            motivo: motivoDeshacer,
          );
        case 'delete' when l.afterJson == null:
          await e._insertar(tabla, {
            for (final MapEntry(:key, :value)
                in (jsonDecode(l.beforeJson!) as Map<String, Object?>).entries)
              key: Variable<Object>(value),
          }, motivoDeshacer);
        case 'delete':
          await e.restaurar(tabla, l.rowId, motivo: motivoDeshacer);
        default:
          await e._devolver(tabla, l);
      }
    }
  });
}

const motivoDeshacer = 'deshacer';

/// Cambios dentro de una transacción. No sirve fuera de ella.
final class Escritura {
  Escritura._(this._base, this._reloj, this._ahora);

  final BaseRodaje _base;
  final RelojHlc _reloj;
  final DateTime Function() _ahora;
  final _creados = <String>{};
  bool _cerrada = false;

  /// Inserta [fila]. Las columnas de versión las pone esta clase.
  Future<void> insertar<D>(
    TableInfo<Table, D> tabla,
    Insertable<D> fila, {
    String? motivo,
  }) async {
    await _insertar(tabla, fila.toColumns(true), motivo);
  }

  Future<void> _insertar<D>(
    TableInfo<Table, D> tabla,
    Map<String, Expression<Object>> valores,
    String? motivo,
  ) async {
    _exigirAbierta();
    final hlc = _reloj.siguiente();
    final columnas = {...valores, ..._metadatos(tabla, hlc, creando: true)};
    // Al deshacer no se conoce el tipo de fila de la tabla: por eso no se usa
    // `into`, que lo exige.
    await _base.customInsert(
      'INSERT INTO "${tabla.actualTableName}" '
      '(${columnas.keys.map((c) => '"$c"').join(', ')}) '
      'VALUES (${List.filled(columnas.length, '?').join(', ')})',
      variables: [for (final v in columnas.values) _variable(v)],
      updates: {tabla},
    );
    final id = _idDe(tabla, columnas);
    _creados.add('${tabla.actualTableName}/$id');
    await _anotar(
      tabla,
      id,
      'insert',
      hlc,
      despues: await _leer(tabla, id),
      motivo: motivo,
    );
    await _tocarRegistro(tabla, id, hlc);
  }

  /// Cambia solo las columnas presentes en [cambios]. Si todas valen ya lo
  /// mismo no escribe nada: ni versión ni auditoría.
  Future<void> actualizar<D>(
    TableInfo<Table, D> tabla,
    String id,
    Insertable<D> cambios, {
    String? motivo,
  }) async {
    _exigirAbierta();
    final columnas = cambios.toColumns(false);
    final antes = await _leer(tabla, id);
    if (antes != null &&
        columnas.entries.every((c) => _vale(c.value, antes[c.key]))) {
      return;
    }
    await _modificar(tabla, id, columnas, 'update', motivo);
  }

  static bool _vale(Expression<Object> nuevo, Object? actual) =>
      switch (nuevo) {
        Variable(:final value) => value == actual,
        Constant(:final value) => value == actual,
        _ => false,
      };

  /// Deja las columnas que cambió [renglon] como estaban antes.
  Future<void> _devolver<D>(
    TableInfo<Table, D> tabla,
    ChangeLogData renglon,
  ) async {
    Map<String, Object?> leer(String? json) =>
        jsonDecode(json!) as Map<String, Object?>;
    final antes = leer(renglon.beforeJson), despues = leer(renglon.afterJson);
    final cambios = {
      for (final MapEntry(:key, :value) in antes.entries)
        if (!_columnasDeVersion.contains(key) && value != despues[key])
          key: Variable<Object>(value),
    };
    if (cambios.isEmpty) return;
    await _modificar(tabla, renglon.rowId, cambios, 'update', motivoDeshacer);
  }

  static const _columnasDeVersion = {'updated_at', 'hlc', 'device_id'};

  /// Borrado lógico: se puede deshacer y se propaga al sincronizar.
  Future<void> borrar<D>(
    TableInfo<Table, D> tabla,
    String id, {
    String? motivo,
  }) => _modificar(
    tabla,
    id,
    {'deleted_at': Variable<int>(_ahora().millisecondsSinceEpoch)},
    'delete',
    motivo,
  );

  /// Para las tablas sin `deleted_at`, como la evidencia de una alerta: borra
  /// la fila de verdad. Queda anotada con su contenido y se puede deshacer.
  Future<void> quitar<D>(
    TableInfo<Table, D> tabla,
    String id, {
    String? motivo,
  }) async {
    _exigirAbierta();
    if (!_sinBorradoLogico(tabla)) {
      throw ArgumentError('${tabla.actualTableName} se borra con borrar()');
    }
    final antes = await _leer(tabla, id);
    if (antes == null) {
      throw StateError('No existe $id en ${tabla.actualTableName}');
    }
    final hlc = _reloj.siguiente();
    await _base.customUpdate(
      'DELETE FROM "${tabla.actualTableName}" WHERE ${_filtro(tabla)}',
      variables: [for (final p in id.split('|')) Variable<String>(p)],
      updates: {tabla},
      updateKind: UpdateKind.delete,
    );
    await _anotar(tabla, id, 'delete', hlc, antes: antes, motivo: motivo);
    await _tocarRegistro(tabla, id, hlc);
  }

  static bool _sinBorradoLogico<D>(TableInfo<Table, D> tabla) =>
      !tabla.columnsByName.containsKey('deleted_at');

  Future<void> restaurar<D>(
    TableInfo<Table, D> tabla,
    String id, {
    String? motivo,
  }) => _modificar(
    tabla,
    id,
    {'deleted_at': const Constant<int>(null)},
    'restore',
    motivo,
  );

  Future<void> _modificar<D>(
    TableInfo<Table, D> tabla,
    String id,
    Map<String, Expression<Object>> cambios,
    String op,
    String? motivo, {
    Hlc? version,
  }) async {
    _exigirAbierta();
    final claves = _clave(tabla).map((c) => c.name);
    if (cambios.keys.any(claves.contains)) {
      throw ArgumentError('La clave de una fila no se puede cambiar');
    }
    final antes = await _leer(tabla, id);
    if (antes == null) {
      throw StateError('No existe $id en ${tabla.actualTableName}');
    }
    final hlc = version ?? _reloj.siguiente();
    final columnas = {...cambios, ..._metadatos(tabla, hlc)};
    if (columnas.isEmpty) return;
    // Al deshacer, la tabla sale de la auditoría y su tipo de fila no se conoce:
    // por eso no se usa `update`, que lo exige.
    await _base.customUpdate(
      'UPDATE "${tabla.actualTableName}" '
      'SET ${columnas.keys.map((c) => '"$c" = ?').join(', ')} '
      'WHERE ${_filtro(tabla)}',
      variables: [
        for (final v in columnas.values) _variable(v),
        for (final p in id.split('|')) Variable<String>(p),
      ],
      updates: {tabla},
      updateKind: UpdateKind.update,
    );
    await _anotar(
      tabla,
      id,
      op,
      hlc,
      antes: antes,
      despues: await _leer(tabla, id),
      motivo: motivo,
    );
    await _tocarRegistro(tabla, id, hlc);
  }

  /// Los detalles (`fuel_fills`, `wash_details`…) no llevan versión propia: la
  /// tiene su registro en `entries`, que debe cambiar con ellos.
  Future<void> _tocarRegistro<D>(
    TableInfo<Table, D> tabla,
    String id,
    Hlc hlc,
  ) async {
    final clave = _clave(tabla);
    if (clave.length != 1 || clave.single.name != 'entry_id') return;
    final entries = _base.entries;
    if (_creados.contains('${entries.actualTableName}/$id')) return;
    await _modificar(entries, id, {}, 'update', null, version: hlc);
  }

  Map<String, Expression<Object>> _metadatos<D>(
    TableInfo<Table, D> tabla,
    Hlc hlc, {
    bool creando = false,
  }) {
    final instante = Variable<int>(_ahora().millisecondsSinceEpoch);
    final todos = <String, Expression<Object>>{
      if (creando) 'created_at': instante,
      'updated_at': instante,
      'hlc': Variable<String>('$hlc'),
      'device_id': Variable<String>(hlc.dispositivo),
    };
    return {
      for (final e in todos.entries)
        if (tabla.columnsByName.containsKey(e.key)) e.key: e.value,
    };
  }

  List<GeneratedColumn<Object>> _clave<D>(TableInfo<Table, D> tabla) {
    final clave = tabla.$primaryKey.toList();
    if (clave.isEmpty) {
      throw ArgumentError('${tabla.actualTableName} no tiene clave primaria');
    }
    return clave;
  }

  /// Las claves compuestas se escriben `a|b`; los UUID no contienen `|`.
  String _idDe<D>(
    TableInfo<Table, D> tabla,
    Map<String, Expression<Object>> columnas,
  ) => _clave(
    tabla,
  ).map((c) => '${(columnas[c.name]! as Variable<Object>).value}').join('|');

  /// Condición que deja solo la fila de una clave, con un `?` por columna.
  String _filtro<D>(TableInfo<Table, D> tabla) =>
      _clave(tabla).map((c) => '"${c.name}" = ?').join(' AND ');

  static Variable<Object> _variable(Expression<Object> valor) =>
      switch (valor) {
        Variable() => valor,
        Constant(:final value) => Variable<Object>(value),
        _ => throw ArgumentError('Solo se guardan valores: $valor'),
      };

  Future<Map<String, Object?>?> _leer<D>(
    TableInfo<Table, D> tabla,
    String id,
  ) async {
    final fila = await _base
        .customSelect(
          'SELECT * FROM "${tabla.actualTableName}" WHERE ${_filtro(tabla)}',
          variables: [for (final p in id.split('|')) Variable<String>(p)],
        )
        .getSingleOrNull();
    return fila?.data;
  }

  Future<void> _anotar<D>(
    TableInfo<Table, D> tabla,
    String id,
    String op,
    Hlc hlc, {
    Map<String, Object?>? antes,
    Map<String, Object?>? despues,
    String? motivo,
  }) => _base
      .into(_base.changeLog)
      .insert(
        ChangeLogCompanion.insert(
          tableName$: tabla.actualTableName,
          rowId: id,
          op: op,
          beforeJson: Value(antes == null ? null : jsonEncode(antes)),
          afterJson: Value(despues == null ? null : jsonEncode(despues)),
          reason: Value(motivo),
          hlc: '$hlc',
          deviceId: hlc.dispositivo,
        ),
      );

  void _exigirAbierta() {
    if (_cerrada) throw StateError('La transacción ya terminó');
  }
}
