import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/db/escritura.dart';

/// Base en memoria con su escritor. Todos los datos son ficticios.
final class BaseDePrueba {
  BaseDePrueba._(this.base, this.escritor);

  static Future<BaseDePrueba> abrir() async {
    final base = BaseRodaje(NativeDatabase.memory());
    addTearDown(base.close);
    final escritor = await Escritor.crear(base, dispositivo: 'prueba');
    return BaseDePrueba._(base, escritor);
  }

  final BaseRodaje base;
  final Escritor escritor;

  /// Moto `v1` con un tablero que empieza en [km] el 1 de marzo de 2026.
  Future<void> conMoto({int km = 10000}) => escritor.transaccion((e) async {
    await e.insertar(
      base.vehicles,
      const VehiclesCompanion(
        id: Value('v1'),
        nickname: Value('Prueba'),
        make: Value('Ficticia'),
        model: Value('Uno'),
      ),
    );
    await e.insertar(
      base.odometerSegments,
      OdometerSegmentsCompanion(
        id: const Value('s1'),
        vehicleId: const Value('v1'),
        seq: const Value(1),
        reason: const Value('initial'),
        startedOn: const Value('2026-03-01'),
        startReadingM: Value(kmAMetros(km)),
        openingTotalM: Value(kmAMetros(km)),
      ),
    );
  });
}

final tableroInicial = TramoOdometro(
  id: 's1',
  seq: 1,
  lecturaInicialM: kmAMetros(10000),
  aperturaM: kmAMetros(10000),
);
