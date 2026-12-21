import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/db/escritura.dart';

void main() {
  late BaseRodaje base;
  late Escritor escritor;
  var ahora = DateTime.utc(2026, 12, 21, 12);

  setUp(() async {
    ahora = DateTime.utc(2026, 12, 21, 12);
    base = BaseRodaje(NativeDatabase.memory());
    addTearDown(base.close);
    escritor = await Escritor.crear(
      base,
      dispositivo: 'tel-1',
      ahora: () => ahora,
    );
  });

  const moto = VehiclesCompanion(
    id: Value('v1'),
    nickname: Value('Prueba'),
    make: Value('Ficticia'),
    model: Value('Uno'),
  );

  Future<void> crearMoto() =>
      escritor.transaccion((e) => e.insertar(base.vehicles, moto));

  Future<void> crearLavada() => escritor.transaccion((e) async {
    await e.insertar(
      base.entries,
      const EntriesCompanion(
        id: Value('r1'),
        vehicleId: Value('v1'),
        kind: Value('wash'),
        occurredOn: Value('2026-12-20'),
      ),
    );
    await e.insertar(
      base.washDetails,
      const WashDetailsCompanion(
        entryId: Value('r1'),
        washType: Value('general'),
      ),
    );
  });

  Future<List<ChangeLogData>> registro() => base.select(base.changeLog).get();
  Map<String, Object?> json(String? s) =>
      jsonDecode(s!) as Map<String, Object?>;

  test('insertar guarda la fila, su versión y su anotación', () async {
    await crearMoto();
    final v = await base.select(base.vehicles).getSingle();
    final log = (await registro()).single;
    expect((log.op, log.tableName$, log.rowId), ('insert', 'vehicles', 'v1'));
    expect(log.beforeJson, isNull);
    expect(json(log.afterJson)['nickname'], 'Prueba');
    expect(log.hlc, v.hlc);
    expect(log.syncedAt, isNull, reason: 'queda en la cola de salida');
    expect(v.createdAt, ahora.millisecondsSinceEpoch);
    expect(v.deviceId, 'tel-1');
  });

  test('actualizar conserva el valor anterior, el nuevo y el motivo', () async {
    await crearMoto();
    ahora = ahora.add(const Duration(minutes: 1));
    await escritor.transaccion(
      (e) => e.actualizar(
        base.vehicles,
        'v1',
        const VehiclesCompanion(nickname: Value('Otro')),
        motivo: 'apodo mal escrito',
      ),
    );
    final log = (await registro()).last;
    expect(json(log.beforeJson)['nickname'], 'Prueba');
    expect(json(log.afterJson)['nickname'], 'Otro');
    expect(log.reason, 'apodo mal escrito');
    final v = await base.select(base.vehicles).getSingle();
    expect(v.model, 'Uno', reason: 'lo no indicado no cambia');
    expect(v.updatedAt, greaterThan(v.createdAt));
  });

  test('borrar es lógico y se puede deshacer', () async {
    await crearMoto();
    await escritor.transaccion((e) => e.borrar(base.vehicles, 'v1'));
    expect((await base.select(base.vehicles).getSingle()).deletedAt, isNotNull);
    await escritor.transaccion((e) => e.restaurar(base.vehicles, 'v1'));
    expect((await base.select(base.vehicles).getSingle()).deletedAt, isNull);
    expect((await registro()).map((l) => l.op), [
      'insert',
      'delete',
      'restore',
    ]);
  });

  group('atomicidad', () {
    test('un error del llamador no deja ni datos ni anotaciones', () async {
      await expectLater(
        escritor.transaccion((e) async {
          await e.insertar(base.vehicles, moto);
          throw StateError('fallo a mitad');
        }),
        throwsStateError,
      );
      expect(await base.select(base.vehicles).get(), isEmpty);
      expect(await registro(), isEmpty);
    });

    test('un rechazo de la base revierte lo anterior', () async {
      await crearMoto();
      await expectLater(
        escritor.transaccion((e) async {
          await e.actualizar(
            base.vehicles,
            'v1',
            const VehiclesCompanion(nickname: Value('Otro')),
          );
          await e.insertar(
            base.entries,
            const EntriesCompanion(
              id: Value('r1'),
              vehicleId: Value('no-existe'),
              kind: Value('wash'),
              occurredOn: Value('2026-12-20'),
            ),
          );
        }),
        throwsA(isA<SqliteException>()),
      );
      expect((await base.select(base.vehicles).getSingle()).nickname, 'Prueba');
      expect(await registro(), hasLength(1));
    });

    test('si no se puede anotar, el dato tampoco se guarda', () async {
      await base.customStatement(
        'CREATE TRIGGER t BEFORE INSERT ON change_log '
        "BEGIN SELECT raise(ABORT, 'disco lleno'); END",
      );
      await expectLater(crearMoto(), throwsA(isA<SqliteException>()));
      expect(await base.select(base.vehicles).get(), isEmpty);
    });
  });

  test('cambiar un detalle actualiza la versión de su registro', () async {
    await crearMoto();
    await crearLavada();
    final antes = await base.select(base.entries).getSingle();
    await escritor.transaccion(
      (e) => e.actualizar(
        base.washDetails,
        'r1',
        const WashDetailsCompanion(washType: Value('motor')),
      ),
    );
    final despues = await base.select(base.entries).getSingle();
    expect(despues.hlc.compareTo(antes.hlc), greaterThan(0));
    final ultimas = (await registro()).reversed.take(2).toList();
    expect(ultimas.map((l) => l.tableName$), ['entries', 'wash_details']);
    expect(ultimas.map((l) => l.hlc).toSet(), {despues.hlc});
  });

  test('crear registro y detalle juntos no duplica anotaciones', () async {
    await crearMoto();
    await crearLavada();
    expect((await registro()).map((l) => '${l.op} ${l.tableName$}'), [
      'insert vehicles',
      'insert entries',
      'insert wash_details',
    ]);
  });

  test('las claves compuestas se anotan completas', () async {
    await crearMoto();
    await crearLavada();
    await escritor.transaccion((e) async {
      await e.insertar(
        base.anomalies,
        const AnomaliesCompanion(
          id: Value('a1'),
          vehicleId: Value('v1'),
          ruleCode: Value('consumo.pico'),
          ruleVersion: Value(1),
          fingerprint: Value('consumo.pico:r1'),
          level: Value('info'),
          computedJson: Value('{}'),
        ),
      );
      await e.insertar(
        base.anomalyEvidence,
        const AnomalyEvidenceCompanion(
          anomalyId: Value('a1'),
          entryId: Value('r1'),
          role: Value('observed'),
        ),
      );
    });
    expect((await registro()).last.rowId, 'a1|r1');
  });

  group('quitar', () {
    const evidencia = AnomalyEvidenceCompanion(
      anomalyId: Value('a1'),
      entryId: Value('r1'),
      role: Value('observed'),
    );
    setUp(() async {
      await crearMoto();
      await crearLavada();
      await escritor.transaccion(
        (e) => e.insertar(
          base.anomalies,
          const AnomaliesCompanion(
            id: Value('a1'),
            vehicleId: Value('v1'),
            ruleCode: Value('consumo.pico'),
            ruleVersion: Value(1),
            fingerprint: Value('consumo.pico:r1'),
            level: Value('info'),
            computedJson: Value('{}'),
          ),
        ),
      );
    });
    Future<List<AnomalyEvidenceData>> filas() =>
        base.select(base.anomalyEvidence).get();

    test('borra de verdad, anota lo que había y se deshace', () async {
      await escritor.transaccion(
        (e) => e.insertar(base.anomalyEvidence, evidencia),
      );
      final (_, deshacer) = await escritor.reversible(
        (e) => e.quitar(base.anomalyEvidence, 'a1|r1', motivo: 'ya no aplica'),
      );
      expect(await filas(), isEmpty);
      final l = (await registro()).last;
      expect(
        (l.op, l.rowId, l.reason, l.afterJson),
        ('delete', 'a1|r1', 'ya no aplica', null),
      );
      expect(json(l.beforeJson)['role'], 'observed');

      await deshacer();
      expect((await filas()).single.role, 'observed');
      expect((await registro()).last.op, 'insert');
    });

    test('deshacer un alta también la quita', () async {
      final (_, deshacer) = await escritor.reversible(
        (e) => e.insertar(base.anomalyEvidence, evidencia),
      );
      await deshacer();
      expect(await filas(), isEmpty);
    });

    test('lo que tiene borrado lógico no se quita', () async {
      await expectLater(
        escritor.transaccion((e) => e.quitar(base.entries, 'r1')),
        throwsArgumentError,
      );
      await expectLater(
        escritor.transaccion((e) => e.quitar(base.anomalyEvidence, 'a1|x')),
        throwsStateError,
      );
    });
  });

  test('las versiones crecen aunque la hora retroceda y se reabra', () async {
    await crearMoto();
    ahora = DateTime.utc(2020);
    final reabierto = await Escritor.crear(
      base,
      dispositivo: 'tel-1',
      ahora: () => ahora,
    );
    await reabierto.transaccion((e) => e.borrar(base.vehicles, 'v1'));
    final log = await registro();
    expect(log[1].hlc.compareTo(log[0].hlc), greaterThan(0));
  });

  test('rechaza filas inexistentes, claves cambiadas y uso tardío', () async {
    await crearMoto();
    Future<void> falla(Future<void> Function(Escritura e) f, Matcher m) =>
        expectLater(escritor.transaccion(f), throwsA(m));
    await falla((e) => e.borrar(base.vehicles, 'nadie'), isStateError);
    await falla(
      (e) => e.actualizar(
        base.vehicles,
        'v1',
        const VehiclesCompanion(id: Value('v2')),
      ),
      isArgumentError,
    );
    late Escritura fugada;
    await escritor.transaccion((e) async => fugada = e);
    await expectLater(fugada.borrar(base.vehicles, 'v1'), throwsStateError);
    expect(await base.select(base.vehicles).get(), hasLength(1));
  });

  test('si nada cambia no se escribe ni versión ni auditoría', () async {
    await crearMoto();
    final antes = await base.select(base.vehicles).getSingle();
    ahora = ahora.add(const Duration(days: 1));
    await escritor.transaccion(
      (e) => e.actualizar(
        base.vehicles,
        'v1',
        const VehiclesCompanion(nickname: Value('Prueba'), vin: Value(null)),
      ),
    );
    expect(await base.select(base.vehicles).getSingle(), antes);
    expect(await registro(), hasLength(1));
  });

  test('deshace una transacción completa y también queda anotado', () async {
    await crearMoto();
    await crearLavada();
    final (_, deshacer) = await escritor.reversible((e) async {
      await e.actualizar(
        base.washDetails,
        'r1',
        const WashDetailsCompanion(washType: Value('motor')),
      );
      await e.borrar(base.entries, 'r1');
      await e.insertar(
        base.vehicles,
        moto.copyWith(id: const Value('v2'), nickname: const Value('Otra')),
      );
      await e.actualizar(
        base.vehicles,
        'v1',
        const VehiclesCompanion(nickname: Value('Nueva')),
      );
    });
    // Un cambio posterior en otra columna se conserva.
    await escritor.transaccion(
      (e) => e.actualizar(
        base.vehicles,
        'v1',
        const VehiclesCompanion(modelYear: Value(2024)),
      ),
    );
    final previos = (await registro()).length;
    await deshacer();

    final motos = {
      for (final v in await base.select(base.vehicles).get()) v.id: v,
    };
    expect(motos['v1']!.nickname, 'Prueba');
    expect(motos['v1']!.modelYear, 2024);
    expect(motos['v2']!.deletedAt, isNotNull);
    expect((await base.select(base.entries).getSingle()).deletedAt, isNull);
    final lavada = await base.select(base.washDetails).getSingle();
    expect(lavada.washType, 'general');
    final nuevos = (await registro()).skip(previos);
    expect(nuevos.map((l) => l.op), containsAll(['delete', 'restore']));
    expect(nuevos.map((l) => l.reason), contains('deshacer'));
  });
}
