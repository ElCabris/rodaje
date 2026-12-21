import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/db/integridad.dart';
import 'package:rodaje/features/garage/data/motos_drift.dart';
import 'package:rodaje/features/garage/domain/cambio_tablero.dart';
import 'package:rodaje/features/maintenance/data/taller_drift.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/maintenance/domain/revisar_intervencion.dart';
import 'package:rodaje/features/planner/data/planes_drift.dart';
import 'package:rodaje/features/planner/domain/agenda.dart';
import 'package:rodaje/features/planner/domain/plan_de_moto.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';
import 'package:rodaje/features/timeline/domain/ubicar.dart';

import '../../apoyo/base_de_prueba.dart';

const _aceite = 'sistema.engine_oil.replace';
const _nivel = 'sistema.engine_oil.inspect';
const _cadena = 'sistema.chain.lubricate';

void main() {
  late BaseDePrueba p;
  late PlanesDrift planes;
  late TallerDrift taller;
  late BitacoraDrift bitacora;
  late MotosDrift motos;
  var hoy = Fecha(2026, 4, 1);

  setUp(() async {
    hoy = Fecha(2026, 4, 1);
    p = await BaseDePrueba.abrir();
    addTearDown(() => comprobarIntegridad(p.base));
    await p.conMoto();
    planes = PlanesDrift(p.base, p.escritor);
    taller = TallerDrift(p.base, p.escritor);
    bitacora = BitacoraDrift(p.base, p.escritor);
    motos = MotosDrift(p.base, p.escritor);
  });

  Future<void> leer(Fecha f, int km) async => bitacora.guardarLectura(
    motoId: 'v1',
    fecha: f,
    ubicacion: ubicar(
      fecha: f,
      lecturaM: kmAMetros(km),
      linea: await bitacora.observar('v1').first,
      tableros: await motos.observarTableros('v1').first,
    ),
  );

  Future<String> hacer(Fecha f, int km, List<String> trabajos) async {
    final b = BorradorIntervencion(
      fecha: f,
      lecturaM: kmAMetros(km),
      trabajos: [for (final t in trabajos) Trabajo(t)],
    );
    return taller.guardar(
      'v1',
      b,
      revisarIntervencion(
        b,
        hoy: hoy,
        linea: await bitacora.observar('v1').first,
        tableros: await motos.observarTableros('v1').first,
      ),
    );
  }

  Future<RevisionPlan> revisar(
    BorradorPlan b, {
    Set<String> ocupados = const {},
  }) async => revisarPlan(
    b,
    hoy: hoy,
    linea: await bitacora.observar('v1').first,
    tableros: await motos.observarTableros('v1').first,
    ocupados: ocupados,
  );

  Future<String> planear(
    String procedimiento, {
    int? km,
    Lapso? lapso,
    Fecha? desde,
    int? desdeKm,
  }) async {
    final b = BorradorPlan(
      procedimientoId: procedimiento,
      intervaloM: km == null ? null : kmAMetros(km),
      lapso: lapso,
      baseFecha: desde,
      baseLecturaM: desdeKm == null ? null : kmAMetros(desdeKm),
    );
    return planes.crear('v1', b, await revisar(b));
  }

  Future<Agenda> agenda() async => armarAgenda(
    planes: await planes.observar().first,
    realizaciones: (await planes.observarRealizaciones().first)['v1'] ?? [],
    lecturas: (await planes.observarLecturas().first)['v1'] ?? [],
    hoy: hoy,
  );
  Future<List<(String, EstadoPlan)>> estados() async => [
    for (final e in (await agenda()).planes)
      (e.plan.procedimiento.id, e.situacion.estado),
  ];

  test('pasa por los cuatro estados y se reprograma al hacerlo', () async {
    await leer(Fecha(2026, 3, 1), 10000);
    await planear(_aceite, km: 3000);
    expect(await estados(), [(_aceite, EstadoPlan.sinBase)]);

    await hacer(Fecha(2026, 3, 1), 10000, [_aceite]);
    expect(await estados(), [(_aceite, EstadoPlan.pendiente)]);
    await leer(Fecha(2026, 3, 30), 12850);
    expect(await estados(), [(_aceite, EstadoPlan.proximo)]);
    await leer(Fecha(2026, 4, 1), 13100);
    var s = (await agenda()).planes.single.situacion;
    expect((s.estado, s.restanteM), (EstadoPlan.vencido, kmAMetros(-100)));

    // Revisar el nivel no es cambiar el aceite.
    await hacer(hoy, 13100, [_nivel]);
    expect(await estados(), [(_aceite, EstadoPlan.vencido)]);

    // Cuenta desde lo que se hizo, no desde lo que tocaba.
    final id = await hacer(hoy, 13100, [_aceite]);
    s = (await agenda()).planes.single.situacion;
    expect((s.estado, s.restanteM), (EstadoPlan.pendiente, kmAMetros(3000)));

    // Borrar o corregir la intervención vuelve a la anterior.
    await bitacora.borrar(id);
    expect(await estados(), [(_aceite, EstadoPlan.vencido)]);
  });

  test('la base declarada sirve hasta que haya una registrada', () async {
    await leer(Fecha(2026, 3, 1), 10000);
    await planear(_aceite, km: 3000, desde: Fecha(2026, 1, 10), desdeKm: 9000);
    final s = (await agenda()).planes.single.situacion;
    expect(s.restanteM, kmAMetros(2000));
    expect(s.ultima!.registroId, isNull);
    await hacer(Fecha(2026, 3, 2), 10000, [_aceite]);
    expect((await agenda()).planes.single.situacion.restanteM, kmAMetros(3000));
  });

  test('la base se convierte a distancia real y vuelve igual', () async {
    await leer(Fecha(2026, 3, 1), 10000);
    await motos.cambiarTablero(
      'v1',
      planearCambioDeTablero(
        cambio: CambioTablero(
          fecha: Fecha(2026, 3, 20),
          lecturaFinalM: kmAMetros(11000),
          lecturaInicialM: 0,
        ),
        linea: await bitacora.observar('v1').first,
        tableros: await motos.observarTableros('v1').first,
      ),
    );
    await leer(Fecha(2026, 4, 1), 200);
    final tableros = await motos.observarTableros('v1').first;
    for (final (fecha, km, total) in [
      (Fecha(2026, 2, 1), 9000, 9000),
      (Fecha(2026, 3, 10), 10500, 10500),
      (Fecha(2026, 3, 25), 100, 11100),
      (null, 150, 11150),
    ]) {
      final r = await revisar(
        BorradorPlan(
          procedimientoId: _aceite,
          intervaloM: kmAMetros(3000),
          baseFecha: fecha,
          baseLecturaM: kmAMetros(km),
        ),
      );
      expect(r.faltan, isEmpty);
      expect(r.baseTotalM, kmAMetros(total));
      expect(
        lecturaDeBase(
          Realizacion(
            procedimientoId: _aceite,
            fecha: fecha,
            totalM: r.baseTotalM,
          ),
          tableros,
        ),
        kmAMetros(km),
      );
    }
  });

  test('dice qué falta', () async {
    await leer(Fecha(2026, 3, 1), 10000);
    expect((await revisar(const BorradorPlan())).faltan, {
      FaltaEnPlan.procedimiento,
      FaltaEnPlan.intervalo,
    });
    final malo = await revisar(
      BorradorPlan(
        procedimientoId: _aceite,
        intervaloM: kmAMetros(3000),
        delManual: true,
        referencia: ' ',
        baseLecturaM: kmAMetros(12000),
      ),
      ocupados: {_aceite},
    );
    expect(malo.faltan, {
      FaltaEnPlan.repetido,
      FaltaEnPlan.referencia,
      FaltaEnPlan.baseNoCuadra,
    });
    expect(
      (await revisar(
        BorradorPlan(
          procedimientoId: _aceite,
          lapso: const Lapso(6, UnidadTiempo.mes),
          baseFecha: Fecha(2026, 5, 1),
        ),
      )).faltan,
      {FaltaEnPlan.baseFutura},
    );
  });

  test('corregir y quitar un plan se puede deshacer', () async {
    final id = await planear(_aceite, km: 3000);
    final b = BorradorPlan(
      procedimientoId: _aceite,
      lapso: const Lapso(6, UnidadTiempo.mes),
      delManual: true,
      referencia: 'Manual, pág. 45',
    );
    final deshacer = await planes.editar(id, b, await revisar(b));
    var plan = (await planes.observar().first).single;
    expect((plan.regla.intervaloM, plan.referencia), (null, 'Manual, pág. 45'));
    expect(plan.regla.lapso!.cantidad, 6);
    await deshacer();
    plan = (await planes.observar().first).single;
    expect((plan.regla.intervaloM, plan.referencia), (kmAMetros(3000), null));

    final volver = await planes.quitar(id);
    expect(await planes.observar().first, isEmpty);
    // Quitado, se puede volver a planear lo mismo.
    final otro = await planear(_aceite, km: 2000);
    await planes.quitar(otro);
    await volver();
    expect(await planes.observar().first, hasLength(1));
  });

  test('en intervalos cortos el margen se acorta', () async {
    await planear(_cadena, km: 500, lapso: const Lapso(2, UnidadTiempo.semana));
    await planear(_aceite, km: 3000, lapso: const Lapso(1, UnidadTiempo.anio));
    final [cadena, aceite] = await planes.observar().first;
    expect((cadena.regla.avisoM, cadena.regla.avisoDias), (kmAMetros(125), 3));
    expect((aceite.regla.avisoM, aceite.regla.avisoDias), (kmAMetros(200), 15));
  });

  test('una moto archivada no cuenta', () async {
    await leer(Fecha(2026, 3, 1), 10000);
    await planear(_aceite, km: 3000);
    await p.escritor.transaccion(
      (e) => e.actualizar(
        p.base.vehicles,
        'v1',
        const VehiclesCompanion(status: Value('archived')),
      ),
    );
    expect(await planes.observar().first, isEmpty);
    expect(await planes.observarLecturas().first, isEmpty);
  });

  group('avisos', () {
    test('al acercarse y al tocar, juntando los del mismo día', () async {
      await leer(Fecha(2026, 3, 2), 10000);
      await leer(hoy, 10600); // 20 km al día.
      await hacer(hoy, 10600, [_aceite, _nivel]);
      await planear(_aceite, km: 3000);
      await planear(_nivel, km: 3000);
      final avisos = avisosDe(await agenda(), hoy);
      expect(
        [
          for (final a in avisos)
            (a.dia, a.planes.map((x) => x.$2.name).join(' ')),
        ],
        [
          (hoy.masDias(140), 'seAcerca seAcerca'),
          (hoy.masDias(150), 'toca toca'),
        ],
      );
      // Abrir la app otro día no los mueve.
      hoy = hoy.masDias(10);
      expect(
        avisosDe(await agenda(), hoy).map((a) => a.dia),
        avisos.map((a) => a.dia),
      );
    });

    test('lo vencido se repite cada semana', () async {
      await planear(
        _aceite,
        lapso: const Lapso(1, UnidadTiempo.mes),
        desde: Fecha(2026, 2, 20),
      );
      final [aviso] = avisosDe(await agenda(), hoy);
      expect(aviso.planes.single.$2, MotivoAviso.vencido);
      // Venció el 20 de marzo; el 27 ya pasó.
      expect(aviso.dia, Fecha(2026, 4, 3));
    });

    test('pide el odómetro a las dos semanas, si hace falta', () async {
      await leer(Fecha(2026, 3, 25), 10000);
      expect(cuandoPedirLectura(await agenda(), hoy), isNull);
      await planear(_aceite, km: 3000);
      expect(
        cuandoPedirLectura(await agenda(), hoy),
        isNull,
        reason: 'sin base no se está contando nada',
      );
      await hacer(Fecha(2026, 3, 25), 10000, [_aceite]);
      expect(cuandoPedirLectura(await agenda(), hoy), Fecha(2026, 4, 8));
      hoy = Fecha(2026, 4, 9);
      expect(cuandoPedirLectura(await agenda(), hoy), Fecha(2026, 4, 22));
    });
  });
}
