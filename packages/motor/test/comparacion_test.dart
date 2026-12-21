import 'package:motor/motor.dart';
import 'package:test/test.dart';

import 'vectores.dart';

const _grupos = {
  'fuel': GrupoCosto.combustible,
  'maintenance': GrupoCosto.mantenimiento,
  'operation': GrupoCosto.operacion,
};

void main() {
  final v = mapa(vectores['comparacion']);

  test('cada rango contiene su fecha y encadena con el siguiente', () {
    for (final r in Rango.values) {
      for (
        var f = Fecha(2023, 12, 25);
        f < Fecha(2025, 1, 5);
        f = f.masDias(1)
      ) {
        final p = r.que(f);
        expect(p.contiene(f), isTrue);
        expect(r.que(p.hasta).desde, p.hasta);
      }
    }
    expect(
      Rango.trimestre.que(Fecha(2026, 12, 21)),
      Periodo(Fecha(2026, 10, 1), Fecha(2027, 1, 1)),
    );
  });

  test('reproduce los periodos comparables de la especificación', () {
    Periodo periodo(Object? o) {
      final [a, b] = (o! as List<Object?>).map(fecha).toList();
      return Periodo(a, b);
    }

    for (final c in mapas(v['periodos'])) {
      final r = periodosComparables(
        Periodo(fecha(c['desde']), fecha(c['hasta'])),
        mesesAtras: c['meses']! as int,
        hoy: fecha(c['hoy']),
      );
      expect(r.actual, periodo(c['actual']), reason: '$c');
      expect(r.anterior, periodo(c['anterior']), reason: '$c');
    }
  });

  group('costos', () {
    final c = mapa(v['costos']);
    final desde = Fecha(2026, 1, 1), medio = Fecha(2026, 2, 1);
    final a = Periodo(medio, Fecha(2026, 3, 1)), b = Periodo(desde, medio);
    final kmB = c['km_b']! as int, kmA = c['km_a']! as int;
    final puntos = [
      PuntoOdometro(desde, 0),
      PuntoOdometro(medio, kmAMetros(kmB)),
      PuntoOdometro(Fecha(2026, 3, 1), kmAMetros(kmB + kmA)),
    ];
    List<LineaCosto> lineas(String cual, Fecha dia) => [
      for (final MapEntry(:key, :value) in mapa(c[cual]).entries)
        LineaCosto(
          id: '$cual-$key',
          fecha: dia,
          categoria: key,
          grupo: _grupos[key]!,
          importe: aCentesimas(value! as num),
        ),
    ];
    final todas = [
      ...lineas('b', Fecha(2026, 1, 10)),
      ...lineas('a', Fecha(2026, 2, 10)),
    ];

    test('las diferencias por grupo suman la total', () {
      final r = ComparacionCostos(
        costoDePeriodo(todas, puntos, a),
        costoDePeriodo(todas, puntos, b),
      );
      expect(r.delta, closeTo(c['delta']! as double, 1e-12));
      for (final MapEntry(:key, :value) in mapa(c['diferencias']).entries) {
        expect(
          r.porGrupo[_grupos[key]],
          closeTo(aCentesimas(value! as num), 1e-9),
        );
      }
      expect(
        r.porGrupo.values.fold(0.0, (s, x) => s + x),
        closeTo(r.diferencia!, 1e-9),
      );
    });

    test('un grupo que solo está en un lado también cuenta', () {
      final r = ComparacionCostos(
        costoDePeriodo(
          [
            for (final l in todas)
              if (l.id != 'a-operation') l,
          ],
          puntos,
          a,
        ),
        costoDePeriodo(todas, puntos, b),
      );
      expect(r.porGrupo[GrupoCosto.operacion], -aCentesimas(30));
      expect(
        r.porGrupo.values.fold(0.0, (s, x) => s + x),
        closeTo(r.diferencia!, 1e-9),
      );
    });

    test('sin distancia suficiente no compara, pero sí suma el dinero', () {
      final corto = Periodo(medio, Fecha(2026, 2, 3));
      final r = ComparacionCostos(
        costoDePeriodo(todas, puntos, corto),
        costoDePeriodo(todas, puntos, b),
      );
      expect((r.hayCifra, r.delta, r.porGrupo.isEmpty), (false, null, true));
      expect(r.actual.porKm.motivo, Motivo.distanciaInsuficiente);
      final sinLecturas = costoDePeriodo(todas, const [], a);
      expect(sinLecturas.resumen.total, aCentesimas(240000));
      expect(sinLecturas.porKmDe(GrupoCosto.combustible), isNull);
    });

    test('si antes no costó nada, no hay porcentaje', () {
      final r = ComparacionCostos(
        costoDePeriodo(todas, puntos, a),
        costoDePeriodo(const [], puntos, b),
      );
      expect((r.diferencia, r.delta), (aCentesimas(240), null));
    });
  });
}
