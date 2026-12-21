import 'package:drift/drift.dart';
import 'package:motor/motor.dart';

import 'base.dart';
import 'escritura.dart';
import 'registros.dart';

/// Guarda un dato suelto de la moto en `vehicle_specs`: corrige el vigente en su
/// sitio, lo crea si falta o, con [valor] nulo, lo retira.
///
/// Van ahí, y no en `app_settings`, los que son de la moto y no del teléfono:
/// se auditan y entran en el respaldo.
Future<void> guardarDato(
  Escritura e,
  BaseRodaje base, {
  required String motoId,
  required String clave,

  /// Un número o un texto.
  required Object? valor,
  required Fecha desde,
  String? unidad,

  /// El dato vale desde [desde] aunque ya hubiera uno, como un avalúo nuevo. Si
  /// no, corregirlo conserva la fecha que tenía.
  bool nuevaFecha = false,
}) async {
  final specs = base.vehicleSpecs;
  final vigente =
      await (base.select(specs)..where(
            (s) =>
                s.vehicleId.equals(motoId) &
                s.specKey.equals(clave) &
                s.validTo.isNull() &
                s.deletedAt.isNull(),
          ))
          .getSingleOrNull();
  if (valor == null) {
    if (vigente != null) await e.borrar(specs, vigente.id);
    return;
  }
  final fila = VehicleSpecsCompanion(
    valueNum: Value(valor is num ? valor.toDouble() : null),
    valueText: Value(valor is String ? valor : null),
  );
  if (vigente != null) {
    await e.actualizar(
      specs,
      vigente.id,
      nuevaFecha ? fila.copyWith(validFrom: Value('$desde')) : fila,
      motivo: 'corrección de la ficha',
    );
    return;
  }
  await e.insertar(
    specs,
    fila.copyWith(
      id: Value(nuevoId()),
      vehicleId: Value(motoId),
      specKey: Value(clave),
      unit: Value(unidad),
      sourceKind: const Value('user'),
      validFrom: Value('$desde'),
    ),
  );
}
