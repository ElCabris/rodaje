import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/db/integridad.dart';
import 'package:rodaje/features/analysis/data/alertas_drift.dart';
import 'package:rodaje/features/analysis/domain/alertas.dart';
import 'package:rodaje/features/garage/data/motos_drift.dart';
import 'package:rodaje/features/maintenance/data/taller_drift.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/maintenance/domain/revisar_intervencion.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';

import '../../apoyo/base_de_prueba.dart';

void main() {
  late BaseDePrueba p;
  late AlertasDrift alertas;
  late TallerDrift taller;
  final hoy = Fecha(2026, 12, 21);

  setUp(() async {
    p = await BaseDePrueba.abrir();
    addTearDown(() => comprobarIntegridad(p.base));
    await p.conMoto();
    alertas = AlertasDrift(p.base, p.escritor);
    taller = TallerDrift(p.base, p.escritor);
  });

  Future<String> intervencion(
    int dia,
    int km, {
    List<Trabajo> trabajos = const [Trabajo('sistema.bolts.inspect')],
    List<Repuesto> repuestos = const [],
    TipoIntervencion tipo = TipoIntervencion.preventivo,
  }) async {
    final b = BorradorIntervencion(
      fecha: Fecha(2026, 4, dia),
      lecturaM: kmAMetros(km),
      tipo: tipo,
      trabajos: trabajos,
      repuestos: repuestos,
    );
    final revision = revisarIntervencion(
      b,
      hoy: hoy,
      linea: await BitacoraDrift(p.base, p.escritor).observar('v1').first,
      tableros: await MotosDrift(
        p.base,
        p.escritor,
      ).observarTableros('v1').first,
    );
    return taller.guardar('v1', b, revision);
  }

  Future<List<AlertaGuardada>> guardadas() => alertas.observar('v1').first;
  Future<int> anotaciones() async =>
      (await p.base.select(p.base.changeLog).get()).length;

  Alerta pico(List<String> observados, List<String> base, {Nivel? nivel}) =>
      Alerta(
        regla: 'consumo.pico',
        version: 1,
        nivel: nivel ?? Nivel.advertencia,
        huella: 'consumo.pico:${observados.first}',
        observados: observados,
        base: base,
        calculo: const {'z': 3.1, 'n_base': 2},
        causas: const ['presion_llantas_baja'],
        acciones: const ['medir_presion_en_frio'],
      );

  test('guarda lo detectado con su evidencia, y solo lo que cambia', () async {
    final [a, b, c] = [
      for (var i = 1; i <= 3; i++) await intervencion(i, 10000 + 100 * i),
    ];
    final firmas = {a: 'fa', b: 'fb', c: 'fc'};
    await alertas.conciliar(
      'v1',
      Deteccion([
        pico([c], [a, b]),
      ], firmas),
    );
    final [g] = await guardadas();
    expect(g.estado, EstadoAlerta.nueva);
    expect(
      [g.alerta.observados, g.alerta.base],
      [
        [c],
        [a, b],
      ],
    );
    expect(g.alerta.calculo, {'z': 3.1, 'n_base': 2});
    expect(g.alerta.causas, ['presion_llantas_baja']);
    expect(g.alerta.acciones, ['medir_presion_en_frio']);
    expect(g.firmas, firmas);
    expect(g.detectadaEl, Fecha.deInstante(DateTime.now()));

    // Lo mismo otra vez no escribe nada, ni en la auditoría.
    final antes = await anotaciones();
    await alertas.conciliar(
      'v1',
      Deteccion([
        pico([c], [a, b]),
      ], firmas),
    );
    expect(await anotaciones(), antes);

    // b pasa de la base a lo observado y a sale.
    await alertas.conciliar(
      'v1',
      Deteccion([
        pico([c, b], [], nivel: Nivel.prioritaria),
      ], firmas),
    );
    final [g2] = await guardadas();
    expect((g2.id, g2.alerta.nivel), (g.id, Nivel.prioritaria));
    expect(
      [g2.alerta.observados, g2.alerta.base],
      [
        [b, c],
        <String>[],
      ],
    );
    expect(await p.base.select(p.base.anomalyEvidence).get(), hasLength(2));

    await alertas.conciliar('v1', Deteccion(const [], firmas));
    expect((await guardadas()).single.estado, EstadoAlerta.obsoleta);
  });

  test('el id sale de la moto y la huella', () async {
    const gasto = Alerta(
      regla: 'gasto.mensual',
      version: 1,
      nivel: Nivel.informativo,
      huella: 'gasto.mensual:2026-11',
      observados: [],
      calculo: {'importe': 1},
    );
    final otra = await BaseDePrueba.abrir();
    await otra.conMoto();
    final ids = [
      for (final x in [p, otra])
        await () async {
          final r = AlertasDrift(x.base, x.escritor);
          await r.conciliar('v1', const Deteccion([gasto], {}));
          return (await r.observar('v1').first).single.id;
        }(),
    ];
    expect(ids.first, ids.last);
    await otra.base.close();
  });

  test('marcar guarda el estado y la razón, y se deshace', () async {
    final a = await intervencion(1, 10100);
    await alertas.conciliar(
      'v1',
      Deteccion([
        pico([a], []),
      ], const {}),
    );
    final id = (await guardadas()).single.id;
    final deshacer = await alertas.marcar(
      id,
      EstadoAlerta.descartada,
      razon: RazonDescarte.carga,
    );
    var g = (await guardadas()).single;
    expect((g.estado, g.razon), (EstadoAlerta.descartada, RazonDescarte.carga));

    // Si empeora vuelve como nueva y la razón ya no aplica.
    await alertas.conciliar(
      'v1',
      Deteccion([
        pico([a], [], nivel: Nivel.prioritaria),
      ], const {}),
    );
    g = (await guardadas()).single;
    expect((g.estado, g.razon), (EstadoAlerta.nueva, null));

    await deshacer();
    g = (await guardadas()).single;
    expect(g.estado, EstadoAlerta.nueva, reason: 'deshacer no pisa lo nuevo');
    await alertas.marcar(id, EstadoAlerta.resuelta, razon: RazonDescarte.carga);
    g = (await guardadas()).single;
    expect((g.estado, g.razon), (EstadoAlerta.resuelta, null));
    for (final e in [EstadoAlerta.nueva, EstadoAlerta.obsoleta]) {
      expect(() => alertas.marcar(id, e), throwsArgumentError);
    }
  });

  test('del taller toma reemplazos y reparaciones, no los fluidos', () async {
    await p.escritor.transaccion(
      (e) => e.insertar(
        p.base.maintenancePlans,
        MaintenancePlansCompanion(
          id: const Value('plan'),
          vehicleId: const Value('v1'),
          procedureId: const Value('sistema.brake_front.replace'),
          intervalM: Value(kmAMetros(8000)),
          sourceKind: const Value('user'),
        ),
      ),
    );
    final a = await intervencion(
      1,
      10100,
      trabajos: const [
        Trabajo('sistema.brake_front.replace'),
        Trabajo('sistema.engine_oil.replace'),
        Trabajo('sistema.chain.lubricate'),
      ],
      repuestos: [
        Repuesto(
          'Bombillo Stop',
          lado: Lado.trasero,
          importe: aCentesimas(5000),
        ),
        // La clase se sabe por su línea de costo.
        Repuesto(
          'Llanta',
          clase: ClaseRepuesto.llanta,
          importe: aCentesimas(90000),
        ),
        const Repuesto(
          'Aceite',
          clase: ClaseRepuesto.lubricante,
          cantidad: 1000,
          unidad: UnidadRepuesto.mililitro,
        ),
      ],
    );
    final b = await intervencion(
      2,
      10200,
      tipo: TipoIntervencion.correctivo,
      trabajos: const [Trabajo('sistema.clutch.adjust')],
    );
    final h = await alertas.observarTaller('v1').first;
    expect(
      {
        for (final r in h.reemplazos)
          (r.registroId, r.pieza, r.posicion, r.intervaloM, r.esDeSeguridad),
      },
      {
        (a, 'brake_front', null, kmAMetros(8000), true),
        (a, 'bombillo-stop', 'rear', null, false),
        (a, 'llanta', null, null, true),
      },
    );
    expect(h.reemplazos.first.totalM, kmAMetros(10100));
    expect(
      [for (final c in h.correctivos) (c.registroId, c.totalM)],
      [(b, kmAMetros(10200))],
    );
  });
}
