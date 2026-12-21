import 'dart:math';

import 'package:motor/motor.dart';
import 'package:test/test.dart';

import 'vectores.dart';

LineaCosto _l(
  String id,
  Fecha f,
  num pesos, {
  GrupoCosto grupo = GrupoCosto.operacion,
  String categoria = 'wash',
  bool recurrente = true,
  Reparto? reparto,
}) => LineaCosto(
  id: id,
  fecha: f,
  categoria: categoria,
  grupo: grupo,
  importe: aCentesimas(pesos),
  recurrente: recurrente,
  reparto: reparto,
);

void main() {
  group('reparto por tiempo', () {
    final v = mapa(vectores['prorrateo']);
    final importe = v['importe_minor']! as int;
    final desde = fecha(v['desde']), hasta = fecha(v['hasta']);

    test('reproduce los meses de la especificación', () {
      final partes = (v['partes_minor']! as List<Object?>).cast<int>();
      final primero = fecha('${v['meses_desde']}-01');
      for (final (i, parte) in partes.indexed) {
        final mes = Periodo(primero.masMeses(i), primero.masMeses(i + 1));
        expect(repartirPorTiempo(importe, desde, hasta, mes), parte);
      }
      expect(partes.reduce((a, b) => a + b), importe);
    });

    test(
      'propiedad: cualquier partición suma el importe, también negativo',
      () {
        final azar = Random(11);
        for (var caso = 0; caso < 300; caso++) {
          final total = azar.nextInt(100000000) - 50000000;
          final fin = desde.masDias(1 + azar.nextInt(800));
          var suma = 0;
          for (var f = desde.masDias(-3); f < fin;) {
            final sig = f.masDias(1 + azar.nextInt(60));
            suma += repartirPorTiempo(total, desde, fin, Periodo(f, sig));
            f = sig;
          }
          expect(suma, total);
        }
      },
    );

    test('al cerrarse antes, el saldo se causa ese día', () {
      final cierre = desde.masDias(100);
      int en(Fecha a, Fecha b) => repartirPorTiempo(
        importe,
        desde,
        hasta,
        Periodo(a, b),
        cerradoEl: cierre,
      );
      final antes = en(desde, cierre), dia = en(cierre, cierre.masDias(1));
      expect(antes, importe * 100 ~/ 365);
      expect(antes + dia, importe);
      expect(en(cierre.masDias(1), hasta), 0);
    });
  });

  group('periodos', () {
    final marzo = Periodo.mes(2026, 3), abril = Periodo.mes(2026, 4);
    final puntos = [
      PuntoOdometro(Fecha(2026, 3, 1), 0),
      PuntoOdometro(Fecha(2026, 4, 1), 1000000),
      PuntoOdometro(Fecha(2026, 5, 1), 3000000),
    ];
    final seguro = _l(
      'soat',
      Fecha(2026, 3, 1),
      3650,
      grupo: GrupoCosto.propiedad,
      categoria: 'insurance',
      reparto: RepartoTiempo(Fecha(2026, 3, 1), Fecha(2027, 3, 1)),
    );
    final llanta = _l(
      'llanta',
      Fecha(2026, 3, 1),
      6000,
      grupo: GrupoCosto.mantenimiento,
      categoria: 'tire',
      reparto: RepartoDistancia(0, 6000000),
    );
    final lavada = _l('lavada', Fecha(2026, 4, 10), 500);

    test('caja registra el pago; causado lo reparte', () {
      int total(Periodo p, BaseCosto b) => resumirCostos(
        [seguro, llanta, lavada],
        p,
        base: b,
        puntos: puntos,
      ).total;
      expect(total(marzo, BaseCosto.caja), aCentesimas(9650));
      expect(total(abril, BaseCosto.caja), aCentesimas(500));
      expect(total(marzo, BaseCosto.causado), aCentesimas(310 + 1000));
      expect(total(abril, BaseCosto.causado), aCentesimas(300 + 2000 + 500));
    });

    test('el costo operativo por km excluye la propiedad', () {
      final r = costoPorKm([seguro, llanta, lavada], puntos, abril);
      expect(r.valor, aCentesimas(2500) / 2000);
      expect(r.registros, ['llanta', 'lavada']);
    });

    test('costos y distancia se recortan al mismo periodo', () {
      final tardia = _l('tardia', Fecha(2026, 5, 20), 900000);
      final r = costoPorKm(
        [lavada, tardia],
        puntos,
        Periodo(Fecha(2026, 4, 1), Fecha(2026, 6, 1)),
      );
      expect(r.periodo!.hasta, Fecha(2026, 5, 2));
      expect(r.registros, ['lavada']);
    });

    test('con menos de 100 km no hay costo por km', () {
      final r = costoPorKm(
        [lavada],
        [
          PuntoOdometro(Fecha(2026, 4, 1), 0),
          PuntoOdometro(Fecha(2026, 4, 30), 99999),
        ],
        abril,
      );
      expect(r.motivo, Motivo.distanciaInsuficiente);
    });

    test('filtros por grupo, categoría y recurrencia', () {
      final raro = _l('raro', Fecha(2026, 4, 2), 70, recurrente: false);
      Iterable<String> con(FiltroCostos f) =>
          resumirCostos([lavada, raro, seguro], abril, filtro: f).lineas;
      expect(con(const FiltroCostos()), ['lavada', 'raro']);
      expect(con(const FiltroCostos(extraordinarios: false)), ['lavada']);
      expect(con(const FiltroCostos(recurrentes: false)), ['raro']);
      expect(con(const FiltroCostos(categoriasExcluidas: {'wash'})), isEmpty);
    });

    test('un reembolso resta', () {
      final r = resumirCostos([
        lavada,
        _l('dev', Fecha(2026, 4, 11), -200),
      ], abril);
      expect(r.total, aCentesimas(300));
    });
  });

  group('costo total de propiedad', () {
    final v = mapa(vectores['tco']);
    int c(String k) => aCentesimas(v[k]! as num);

    test('no cuenta dos veces la compra', () {
      final r = costoTotalPropiedad(
        gastos: c('gastos'),
        distanciaM: kmAMetros(v['km']! as num),
        compra: c('compra'),
        valorActual: c('valor_actual'),
      );
      expect(r.porKm, aCentesimas(v['por_km']! as num));
    });

    test('sin valor actual queda explícitamente sin depreciación', () {
      final r = costoTotalPropiedad(
        gastos: 100,
        distanciaM: 200000,
        compra: c('compra'),
      );
      expect(r.depreciacion, isNull);
      expect(r.total, 100);
    });
  });

  test('proyección: exige tres meses y usa los últimos seis', () {
    expect(proyectarMes([1, 2]).motivo, Motivo.muestraInsuficiente);
    expect(proyectarMes([10, 20, 30]).calidad, Calidad.baja);
    final r = proyectarMes([999, 10, 20, 30, 40, 50, 60], programado: 5);
    expect(r.valor!.esperado, 40);
    expect(r.n, 6);
  });
}
