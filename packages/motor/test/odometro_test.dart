import 'package:motor/motor.dart';
import 'package:test/test.dart';

import 'vectores.dart';

void main() {
  final v = mapa(vectores['odometro']);

  List<TramoOdometro> tramos({int? finS1}) => [
    for (final t in mapas(v['tramos']))
      TramoOdometro(
        id: t['id']! as String,
        seq: t['seq']! as int,
        lecturaInicialM: t['inicio_m']! as int,
        lecturaFinalM: t['id'] == 's1' && finS1 != null
            ? finS1
            : t['fin_m'] as int?,
        aperturaM: t['apertura_m'] as int?,
        saltoM: t['salto_m']! as int,
        estadoSalto: saltos[t['salto']]!,
      ),
  ];

  test('reproduce los totales de la especificación', () {
    final odometro = Odometro(tramos());
    for (final l in mapas(v['lecturas'])) {
      expect(
        odometro.total(l['tramo']! as String, l['lectura_m']! as int),
        l['total_m'],
      );
    }
  });

  test('corregir la lectura final desplaza lo posterior y nada más', () {
    final antes = Odometro(tramos()),
        despues = Odometro(tramos(finS1: 10580000));
    expect(despues.total('s2', 145000) - antes.total('s2', 145000), 20000);
    expect(despues.total('s1', 10500000), antes.total('s1', 10500000));
  });

  test('informa el peor salto que se cruza', () {
    final o = Odometro(tramos());
    expect(o.saltoEntre('s1', 's1'), EstadoSalto.ninguno);
    expect(o.saltoEntre('s1', 's2'), EstadoSalto.ninguno);
    expect(o.saltoEntre('s1', 's3'), EstadoSalto.estimado);
  });

  test('rechaza una secuencia de tableros incoherente', () {
    const abierto = TramoOdometro(
      id: 'a',
      seq: 1,
      lecturaInicialM: 0,
      aperturaM: 0,
    );
    const segundo = TramoOdometro(id: 'b', seq: 2, lecturaInicialM: 0);
    expect(() => Odometro([abierto, segundo]), throwsArgumentError);
    expect(() => Odometro([segundo]), throwsArgumentError);
    expect(() => Odometro([]), throwsArgumentError);
  });

  group('distancia entre fechas', () {
    final i = mapa(v['interpolacion']);
    final puntos = [
      for (final p in filas(i['puntos']))
        PuntoOdometro(fecha(p[0]), p[1]! as int),
    ];

    test('reproduce la interpolación', () {
      expect(
        interpolarTotal(puntos, fecha(i['fecha'])),
        closeTo(i['total_m']! as double, 1e-3),
      );
    });

    test('no extrapola fuera de las lecturas', () {
      expect(interpolarTotal(puntos, Fecha(2026, 3, 23)), isNull);
      expect(interpolarTotal(puntos, Fecha(2026, 4, 3)), isNull);
    });

    test('recorta el periodo a lo medido y lo declara', () {
      final r = distanciaEnPeriodo(puntos, Periodo.mes(2026, 4));
      expect(r.periodo, Periodo(Fecha(2026, 4, 1), Fecha(2026, 4, 3)));
      expect(r.calidad, Calidad.estimada);
      expect(r.valor, closeTo(10705000 - 10682222.2222, 1e-3));
    });

    test('las partes de un periodo suman el total', () {
      final marzo = distanciaEnPeriodo(puntos, Periodo.mes(2026, 3)).valor!;
      final abril = distanciaEnPeriodo(puntos, Periodo.mes(2026, 4)).valor!;
      expect(marzo + abril, closeTo(205000, 1e-6));
    });

    test('sin lecturas en el periodo no hay cifra', () {
      final r = distanciaEnPeriodo(puntos, Periodo.mes(2026, 8));
      expect(r.hayCifra, isFalse);
      expect(r.motivo, Motivo.sinLecturas);
    });
  });

  group('ritmo diario', () {
    final hoy = Fecha(2026, 4, 30);
    test('usa solo los últimos 60 días', () {
      final r = ritmoDiario([
        PuntoOdometro(Fecha(2025, 1, 1), 0),
        PuntoOdometro(Fecha(2026, 4, 1), 1000000),
        PuntoOdometro(Fecha(2026, 4, 21), 1400000),
      ], hoy);
      expect(r.valor, 20000);
      expect(r.n, 2);
    });

    test('exige 14 días cubiertos', () {
      final r = ritmoDiario([
        PuntoOdometro(Fecha(2026, 4, 20), 0),
        PuntoOdometro(Fecha(2026, 4, 28), 500000),
      ], hoy);
      expect(r.motivo, Motivo.muestraInsuficiente);
    });
  });
}
