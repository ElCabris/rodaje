import 'package:drift/drift.dart';

import 'integridad.dart';
import 'migracion_3.dart';
import 'semillas.dart';

part 'base.g.dart';

/// Versión del esquema. Al subirla: `drift_dev schema dump` y un paso nuevo en
/// [BaseRodaje._migrar]. Un paso publicado no se edita.
const int versionEsquema = 3;

@DriftDatabase(
  include: {
    'esquema/moto.drift',
    'esquema/bitacora.drift',
    'esquema/costos.drift',
    'esquema/mantenimiento.drift',
    'esquema/analisis.drift',
    'esquema/documentos.drift',
    'esquema/sistema.drift',
    'esquema/vistas.drift',
  },
)
class BaseRodaje extends _$BaseRodaje {
  BaseRodaje(super.e);

  @override
  int get schemaVersion => versionEsquema;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => transaction(() async {
      await m.createAll();
      await customStatement(procedimientosV2);
      await comprobarIntegridad(this);
    }),
    // La comprobación va dentro de la transacción: si algo queda mal, la
    // migración se revierte y el archivo sigue como estaba.
    onUpgrade: (m, desde, hasta) => transaction(() async {
      await _migrar(m, desde, hasta);
      await comprobarIntegridad(this);
    }),
    // Después de migrar: con las claves foráneas activas no se puede
    // reconstruir una tabla.
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<void> _migrar(Migrator m, int desde, int hasta) async {
    for (var version = desde; version < hasta; version++) {
      switch (version) {
        case 1:
          await _de1a2();
        case 2:
          for (final sql in pasoA3) {
            await customStatement(sql);
          }
        default:
          throw UnsupportedError('No hay migración desde la versión $version');
      }
    }
  }

  /// La marca «por revisar» y los procedimientos incluidos.
  Future<void> _de1a2() async {
    await customStatement(
      'ALTER TABLE entries ADD COLUMN '
      'review_json TEXT CHECK (json_valid(review_json))',
    );
    await customStatement(procedimientosV2);
  }
}
