import 'package:motor/motor.dart';
import 'package:test/test.dart';

import 'vectores.dart';

/// Ventanas definitivas de 200 km con los consumos dados.
List<Ventana> _ventanas(Iterable<num> l100) => [
  for (final (i, c) in l100.indexed)
    Ventana(
      desdeId: 'v${i - 1}',
      id: 'v$i',
      distanciaM: 200000,
      ml: (c * 2000).round(),
      costo: 0,
      calidad: Calidad.definitiva,
      marcas: const {},
      registros: ['v$i'],
    ),
];

void main() {
  final base = (mapa(vectores['anomalia'])['base_l100']! as List<Object?>)
      .cast<num>();

  group('pico de consumo', () {
    List<Alerta> evaluar(
      List<num> l100, [
      Map<String, Veredicto> v = const {},
    ]) => const PicoConsumo().evaluar(
      Contexto(ventanas: _ventanas(l100), veredictos: v),
    );

    test('una es informativa, dos advertencia y tres altas prioritaria', () {
      expect(evaluar([...base, 3.95]).single.nivel, Nivel.informativo);
      expect(evaluar([...base, 3.95, 3.9]).single.nivel, Nivel.advertencia);
      expect(
        evaluar([...base, 3.95, 3.95, 3.95]).single.nivel,
        Nivel.prioritaria,
      );
    });

    test('tres seguidas por debajo del 20 % no llegan a prioritaria', () {
      expect(evaluar([...base, 3.7, 3.7, 3.7]).single.nivel, Nivel.advertencia);
    });

    test('cita los registros observados y la base', () {
      final a = evaluar([...base, 3.95, 3.9]).single;
      expect(a.observados, ['v8', 'v9']);
      expect(a.base, [for (var i = 0; i < 8; i++) 'v$i']);
      expect(a.calculo['n_base'], 8);
    });

    test('la huella se mantiene al agravarse', () {
      final uno = evaluar([...base, 3.95]).single;
      final tres = evaluar([...base, 3.95, 3.95, 3.95]).single;
      expect(tres.huella, uno.huella);
    });

    test('volver a lo normal cierra la alerta', () {
      expect(evaluar([...base, 3.95, 3.95, 3.25]), isEmpty);
    });

    test('la base congelada no deja que el problema se vuelva normal', () {
      final a = evaluar([...base, ...List.filled(20, 4.0)]).single;
      expect(a.nivel, Nivel.prioritaria);
      expect(a.calculo['mediana_l100'], closeTo(3.255, 1e-6));
    });

    test('con base corta el máximo es informativo; con menos de 5, nada', () {
      final corta = base.take(5).toList();
      expect(
        evaluar([...corta, 3.95, 3.95, 3.95]).single.nivel,
        Nivel.informativo,
      );
      expect(evaluar([...base.take(4), 9.0]), isEmpty);
    });

    test('una base idéntica no dispara por una diferencia trivial', () {
      expect(evaluar([...List.filled(8, 3.2), 3.3]), isEmpty);
    });

    test('un consumo menor nunca alerta', () {
      expect(evaluar([...base, 2.0, 2.0, 2.0]), isEmpty);
    });

    test('descartar cierra la alerta e incorpora la ventana a la base', () {
      final v = {'v8': Veredicto.descartada};
      expect(evaluar([...base, 3.95], v), isEmpty);
    });

    test('confirmar conserva la alerta y su huella', () {
      final antes = evaluar([...base, 3.95]).single;
      final despues = evaluar(
        [...base, 3.95, 3.95],
        {'v8': Veredicto.confirmada},
      ).single;
      expect(despues.huella, antes.huella);
      expect(despues.observados, ['v8', 'v9']);
    });

    test('lo confirmado no contamina la base después de resolverse', () {
      final v = {for (var i = 8; i < 12; i++) 'v$i': Veredicto.confirmada};
      final serie = [...base, 4.5, 4.5, 4.5, 4.5, 3.25, 3.95];
      final a = evaluar(serie, v).single;
      expect(a.base, isNot(contains('v8')));
      expect(a.observados, ['v13']);
    });

    test('las ventanas de baja calidad no participan', () {
      final baja = Ventana(
        desdeId: 'v7',
        id: 'corta',
        distanciaM: 40000,
        ml: 4000,
        costo: 0,
        calidad: Calidad.baja,
        marcas: const {Marca.distanciaCorta},
        registros: const ['corta'],
      );
      final c = Contexto(ventanas: [..._ventanas(base), baja]);
      expect(const PicoConsumo().evaluar(c), isEmpty);
    });
  });

  group('aumento progresivo', () {
    List<Alerta> evaluar(Iterable<num> l100) =>
        const AumentoProgresivo().evaluar(Contexto(ventanas: _ventanas(l100)));
    List<num> rampa(double paso, [int n = 8]) => [
      for (var i = 0; i < n; i++) 3 + paso * i,
    ];

    test('nivel según la subida total', () {
      expect(evaluar(rampa(.02)), isEmpty, reason: '+4,7 %');
      expect(evaluar(rampa(.04)).single.nivel, Nivel.informativo);
      expect(evaluar(rampa(.08)).single.nivel, Nivel.advertencia);
    });

    test('la huella no cambia mientras siga la misma tendencia', () {
      final huellas = {
        for (var n = 8; n <= 14; n++) evaluar(rampa(.08, n)).single.huella,
      };
      expect(huellas, hasLength(1));
    });

    test('una serie estable o descendente no alerta', () {
      expect(evaluar(base), isEmpty);
      expect(evaluar(rampa(.08).reversed), isEmpty);
    });
  });

  group('pieza reincidente', () {
    List<Alerta> evaluar(
      List<int> km, {
      int? intervalo = 10000,
      bool seguridad = false,
    }) => const PiezaReincidente().evaluar(
      Contexto(
        reemplazos: [
          for (final (i, k) in km.indexed)
            Reemplazo(
              registroId: 'r$i',
              pieza: 'pastillas',
              posicion: 'front',
              totalM: kmAMetros(k),
              intervaloM: intervalo == null ? null : kmAMetros(intervalo),
              esDeSeguridad: seguridad,
            ),
        ],
      ),
    );

    test('niveles por repetición y seguridad', () {
      expect(evaluar([0, 9000]), isEmpty);
      expect(evaluar([0, 4000]).single.nivel, Nivel.informativo);
      expect(evaluar([0, 4000, 8000]).single.nivel, Nivel.advertencia);
      expect(
        evaluar([0, 4000, 8000], seguridad: true).single.nivel,
        Nivel.prioritaria,
      );
    });

    test('la huella se mantiene al repetirse', () {
      expect(
        evaluar([0, 4000]).single.huella,
        evaluar([0, 4000, 8000]).single.huella,
      );
    });

    test('sin plan usa la mediana propia, con dos duraciones previas', () {
      expect(evaluar([0, 1000], intervalo: null), isEmpty);
      final a = evaluar([0, 10000, 20000, 22000], intervalo: null).single;
      expect(a.calculo['esperada_m'], 10000000);
    });

    test('posiciones distintas no se mezclan', () {
      Reemplazo r(String id, String pos, int km) => Reemplazo(
        registroId: id,
        pieza: 'pastillas',
        posicion: pos,
        totalM: kmAMetros(km),
        intervaloM: 10000000,
      );
      final c = Contexto(reemplazos: [r('a', 'front', 0), r('b', 'rear', 500)]);
      expect(const PiezaReincidente().evaluar(c), isEmpty);
    });
  });

  group('correctivos frecuentes', () {
    List<Alerta> evaluar(List<int> km, {int actual = 13000, int primero = 0}) =>
        const CorrectivosFrecuentes().evaluar(
          Contexto(
            correctivos: [
              for (final (i, k) in km.indexed) Correctivo('c$i', kmAMetros(k)),
            ],
            primerTotalM: kmAMetros(primero),
            totalActualM: kmAMetros(actual),
          ),
        );

    test('reproduce el ejemplo de la especificación', () {
      final a = evaluar([2000, 6000, 10500, 11000, 12000, 12500]).single;
      expect(a.nivel, Nivel.informativo);
      expect(a.calculo['p'], closeTo(0.0283, 5e-5));
      expect(a.base, ['c0', 'c1']);
    });

    test('dos recientes no bastan y sin historial previo no se evalúa', () {
      expect(evaluar([10500, 11000]), isEmpty);
      expect(evaluar([10500, 11000, 12000], primero: 8000), isEmpty);
    });
  });

  test('mantenimiento omitido: nivel según el exceso', () {
    Nivel nivel(int km, {bool seguridad = false}) {
      final plan = Plan(procedimientoId: 'frenos', intervaloM: 10000000);
      final s = evaluarPlan(
        plan,
        ultima: const Realizacion(
          procedimientoId: 'frenos',
          totalM: 0,
          registroId: 'm1',
        ),
        totalActualM: kmAMetros(km),
        hoy: Fecha(2026, 1, 1),
      );
      return const MantenimientoOmitido()
          .evaluar(
            Contexto(planes: [PlanEvaluado(plan, s, esDeSeguridad: seguridad)]),
          )
          .single
          .nivel;
    }

    expect(nivel(10500), Nivel.informativo);
    expect(nivel(11500), Nivel.advertencia);
    expect(nivel(13000), Nivel.advertencia);
    expect(nivel(13000, seguridad: true), Nivel.prioritaria);
  });

  test('gasto mensual alto: exige seis meses y nunca pasa de informativo', () {
    List<Alerta> evaluar(List<int> meses) => const GastoMensualAlto().evaluar(
      Contexto(
        gastoRecurrentePorMes: [
          for (final (i, x) in meses.indexed) (mes: '2026-$i', importe: x),
        ],
      ),
    );
    expect(evaluar([100, 100, 100, 100, 100, 900]), isEmpty);
    final a = evaluar([100, 110, 95, 105, 100, 98, 900]).single;
    expect(a.nivel, Nivel.informativo);
    expect(evaluar([100, 110, 95, 105, 100, 98, 115]), isEmpty);
  });

  test('detectarAnomalias ordena por nivel y no falla sin datos', () {
    expect(detectarAnomalias(const Contexto()), isEmpty);
    final a = detectarAnomalias(
      Contexto(
        ventanas: _ventanas([...base, 3.95]),
        reemplazos: const [
          Reemplazo(
            registroId: 'a',
            pieza: 'p',
            totalM: 0,
            intervaloM: 10000000,
          ),
          Reemplazo(
            registroId: 'b',
            pieza: 'p',
            totalM: 1000000,
            intervaloM: 10000000,
          ),
          Reemplazo(
            registroId: 'c',
            pieza: 'p',
            totalM: 2000000,
            intervaloM: 10000000,
          ),
        ],
      ),
    );
    expect(a.map((x) => x.regla), ['pieza.reincidente', 'consumo.pico']);
  });
}
