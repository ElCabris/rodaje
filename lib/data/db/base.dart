import 'package:drift/drift.dart';

import 'integridad.dart';

part 'base.g.dart';

/// Versión del esquema. Al subirla: `drift_dev schema dump` y un paso nuevo en
/// [BaseRodaje._migrar]. Un paso publicado no se edita.
const int versionEsquema = 1;

@DriftDatabase(
  include: {
    'esquema/moto.drift',
    'esquema/bitacora.drift',
    'esquema/costos.drift',
    'esquema/mantenimiento.drift',
    'esquema/analisis.drift',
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
    throw UnsupportedError('No hay migración de la versión $desde a la $hasta');
  }
}
