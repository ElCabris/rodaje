import 'package:motor/motor.dart';
import 'package:test/test.dart';

import 'vectores.dart';

const _combinaciones = {
  'first': Combinacion.primero,
  'last': Combinacion.todos,
};

void main() {
  final v = mapa(vectores['intervalos']);

  test('reproduce los casos de la especificación', () {
    final p = mapa(v['plan']), u = mapa(v['ultima']);
    for (final c in mapas(v['casos'])) {
      final s = evaluarPlan(
        Plan(
          procedimientoId: 'aceite',
          intervaloM: p['intervalo_m']! as int,
          lapso: Lapso(p['meses']! as int, UnidadTiempo.mes),
          combinacion: _combinaciones[c['combinar']]!,
          avisoM: p['aviso_m']! as int,
          avisoDias: p['aviso_dias']! as int,
        ),
        ultima: Realizacion(
          procedimientoId: 'aceite',
          fecha: fecha(u['fecha']),
          totalM: u['total_m']! as int,
        ),
        totalActualM: c['total_m']! as int,
        hoy: fecha(c['hoy']),
      );
      expect(s.estado.name, c['estado'], reason: '$c');
      expect(s.restanteM, c['restante_m']);
      expect(s.restanteDias, c['restante_dias']);
    }
  });

  test('suma meses recortando al último día', () {
    for (final f in filas(v['meses'])) {
      expect(fecha(f[0]).masMeses(f[1]! as int), fecha(f[2]));
    }
  });

  final hoy = Fecha(2026, 4, 1);
  Realizacion hecho({int? km, Fecha? el, String id = 'aceite'}) => Realizacion(
    procedimientoId: id,
    fecha: el,
    totalM: km == null ? null : kmAMetros(km),
  );
  Plan plan({
    int? km = 3000,
    int? meses,
    Combinacion c = Combinacion.primero,
  }) => Plan(
    procedimientoId: 'aceite',
    intervaloM: km == null ? null : kmAMetros(km),
    lapso: meses == null ? null : Lapso(meses, UnidadTiempo.mes),
    combinacion: c,
  );

  group('sin base', () {
    test('sin realización previa no se inventa un vencimiento', () {
      final s = evaluarPlan(plan(), ultima: null, totalActualM: 1, hoy: hoy);
      expect(s.estado, EstadoPlan.sinBase);
      expect(s.fechaPrevista, isNull);
    });

    test('con un solo criterio conocido, «primero» lo usa', () {
      final s = evaluarPlan(
        plan(meses: 1),
        ultima: hecho(el: Fecha(2026, 1, 1)),
        totalActualM: 5000000,
        hoy: hoy,
      );
      expect(s.estado, EstadoPlan.vencido);
      expect(s.restanteM, isNull);
    });

    test('con un solo criterio conocido, «todos» no afirma nada', () {
      final s = evaluarPlan(
        plan(meses: 1, c: Combinacion.todos),
        ultima: hecho(el: Fecha(2026, 1, 1)),
        totalActualM: 5000000,
        hoy: hoy,
      );
      expect(s.estado, EstadoPlan.sinBase);
    });
  });

  group('fecha prevista', () {
    test('convierte km restantes en días según el ritmo', () {
      final s = evaluarPlan(
        plan(),
        ultima: hecho(km: 10000),
        totalActualM: kmAMetros(12850),
        hoy: hoy,
        ritmoMPorDia: 20000,
      );
      expect(s.fechaPrevista, hoy.masDias(7), reason: '150 km a 20 km/día');
    });

    test('toma lo que ocurra antes', () {
      Fecha? prevista(Combinacion c) => evaluarPlan(
        plan(meses: 2, c: c),
        ultima: hecho(km: 10000, el: Fecha(2026, 3, 1)),
        totalActualM: kmAMetros(11000),
        hoy: hoy,
        ritmoMPorDia: 20000,
      ).fechaPrevista;
      expect(prevista(Combinacion.primero), Fecha(2026, 5, 1));
      expect(prevista(Combinacion.todos), hoy.masDias(100));
    });

    test('un plan vencido por km se avisa hoy, no en el pasado', () {
      final s = evaluarPlan(
        plan(),
        ultima: hecho(km: 10000),
        totalActualM: kmAMetros(14000),
        hoy: hoy,
        ritmoMPorDia: 20000,
      );
      expect(s.fechaPrevista, hoy);
      expect(s.exceso, closeTo(1 / 3, 1e-9));
    });

    test('proyecta desde la última lectura: no se aplaza sola', () {
      SituacionPlan el(Fecha dia, {int? meses}) => evaluarPlan(
        plan(meses: meses),
        ultima: hecho(km: 10000, el: Fecha(2026, 3, 1)),
        totalActualM: kmAMetros(11000),
        fechaLectura: hoy,
        hoy: dia,
        ritmoMPorDia: 20000,
      );
      // Faltan 2000 km a 20 km al día; el margen son 200.
      final prevista = hoy.masDias(100);
      for (final dias in [0, 14, 60]) {
        final s = el(hoy.masDias(dias));
        expect(s.fechaPrevista, prevista);
        expect(s.fechaAviso, hoy.masDias(90));
      }
      // Pasada la fecha, sigue sin saberse si ya los rodó.
      expect(el(hoy.masDias(130)).fechaPrevista, hoy.masDias(130));
      expect(el(hoy.masDias(130)).estado, EstadoPlan.pendiente);
      // Con tiempo también, manda lo que ocurra antes.
      expect(el(hoy, meses: 2).fechaPrevista, Fecha(2026, 5, 1));
      expect(el(hoy, meses: 2).fechaAviso, Fecha(2026, 4, 16));
    });

    test('sin ritmo conocido no hay fecha para un plan solo por km', () {
      final s = evaluarPlan(
        plan(),
        ultima: hecho(km: 10000),
        totalActualM: kmAMetros(11000),
        hoy: hoy,
      );
      expect(s.estado, EstadoPlan.pendiente);
      expect(s.fechaPrevista, isNull);
    });
  });

  test('inspeccionar no reinicia el plan de reemplazar', () {
    final historial = [
      hecho(id: 'pastillas:replace', km: 8000, el: Fecha(2025, 10, 1)),
      hecho(id: 'pastillas:inspect', km: 11000, el: Fecha(2026, 3, 1)),
    ];
    final u = ultimaRealizacion('pastillas:replace', historial)!;
    expect(u.totalM, kmAMetros(8000));
    expect(ultimaRealizacion('bujia:replace', historial), isNull);
  });

  test('al borrar la última intervención se vuelve a la anterior', () {
    final viejo = hecho(km: 7000, el: Fecha(2025, 9, 1));
    final nuevo = hecho(km: 10000, el: Fecha(2026, 3, 1));
    expect(ultimaRealizacion('aceite', [nuevo, viejo]), same(nuevo));
    expect(ultimaRealizacion('aceite', [viejo]), same(viejo));
  });

  test('rechaza un plan sin criterios o con intervalos no positivos', () {
    expect(() => plan(km: null), throwsArgumentError);
    expect(() => plan(km: 0), throwsArgumentError);
  });
}
