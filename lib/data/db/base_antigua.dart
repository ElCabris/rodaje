import 'package:drift/drift.dart';

import 'esquema_v1.dart';
import 'esquema_v2.dart';

/// Versiones anteriores que se pueden crear vacías.
const esquemasAnteriores = {1: esquemaV1, 2: esquemaV2};

/// Base vacía con el esquema de una versión anterior. Solo sirve para cargar un
/// respaldo antiguo, que después se migra igual que una base instalada.
class BaseAntigua extends GeneratedDatabase {
  BaseAntigua(super.e, this.schemaVersion);

  @override
  final int schemaVersion;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) => transaction(() async {
      for (final sql in esquemasAnteriores[schemaVersion]!) {
        await customStatement(sql);
      }
    }),
  );
}
