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
}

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
    _exigirAbierta();
    final hlc = _reloj.siguiente();
    final columnas = {
      ...fila.toColumns(true),
      ..._metadatos(tabla, hlc, creando: true),
    };
    await _base.into(tabla).insert(RawValuesInsertable<D>(columnas));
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

  /// Cambia solo las columnas presentes en [cambios].
  Future<void> actualizar<D>(
    TableInfo<Table, D> tabla,
    String id,
    Insertable<D> cambios, {
    String? motivo,
  }) => _modificar(tabla, id, cambios.toColumns(false), 'update', motivo);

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
    await (_base.update(tabla)..where((_) => _esLaFila(tabla, id))).write(
      RawValuesInsertable<D>(columnas),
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

  Expression<bool> _esLaFila<D>(TableInfo<Table, D> tabla, String id) {
    final clave = _clave(tabla), partes = id.split('|');
    return Expression.and([
      for (final (i, c) in clave.indexed)
        (c as GeneratedColumn<String>).equals(partes[i]),
    ]);
  }

  Future<Map<String, Object?>?> _leer<D>(
    TableInfo<Table, D> tabla,
    String id,
  ) async {
    final clave = _clave(tabla), partes = id.split('|');
    final fila = await _base
        .customSelect(
          'SELECT * FROM "${tabla.actualTableName}" WHERE '
          '${clave.map((c) => '"${c.name}" = ?').join(' AND ')}',
          variables: [for (final p in partes) Variable<String>(p)],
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
