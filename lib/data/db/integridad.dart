import 'package:drift/drift.dart';

/// La base no pasó `integrity_check` o `foreign_key_check`.
class BaseDanada implements Exception {
  const BaseDanada(this.detalles);
  final List<String> detalles;

  @override
  String toString() => 'Base dañada: ${detalles.join('; ')}';
}

const consultaIntegridad = 'PRAGMA integrity_check';
const consultaForaneas = 'PRAGMA foreign_key_check';

/// Interpreta el resultado de las dos comprobaciones.
void exigirIntegridad(
  List<Map<String, Object?>> integridad,
  List<Map<String, Object?>> foraneas,
) {
  final fallos = [
    for (final f in integridad)
      if (f.values.first != 'ok') '${f.values.first}',
    for (final f in foraneas)
      'referencia rota de ${f['table']} (fila ${f['rowid']}) a ${f['parent']}',
  ];
  if (fallos.isNotEmpty) throw BaseDanada(fallos);
}

Future<void> comprobarIntegridad(DatabaseConnectionUser base) async {
  Future<List<Map<String, Object?>>> filas(String sql) async =>
      (await base.customSelect(sql).get()).map((f) => f.data).toList();
  exigirIntegridad(
    await filas(consultaIntegridad),
    await filas(consultaForaneas),
  );
}
