import 'package:motor/motor.dart';
import 'package:test/test.dart';

import 'vectores.dart';

Fecha? _o(Object? o) => o == null ? null : fecha(o);

void main() {
  final v = mapa(vectores['documentos']);

  test('propone el vencimiento como la especificación', () {
    for (final [desde, meses, vence] in filas(v['propuestos'])) {
      expect(
        vencimientoPropuesto(fecha(desde), meses! as int),
        fecha(vence),
        reason: '$desde + $meses meses',
      );
    }
  });

  test('reproduce los casos de vigencia de la especificación', () {
    for (final c in mapas(v['casos'])) {
      final s = vigenciaDe(
        [
          for (final [desde, vence] in filas(c['renovaciones']))
            (desde: _o(desde), vence: _o(vence)),
        ],
        fecha(c['hoy']),
        margenDias: c['margen']! as int,
      );
      expect(s.estado.name, c['estado'], reason: '$c');
      expect(s.vence, _o(c['vence']), reason: '$c');
      expect(s.diasRestantes, c['dias'], reason: '$c');
      expect(s.empieza, _o(c['empieza']), reason: '$c');
    }
  });

  group('bordes de fecha', () {
    final soat = (desde: Fecha(2026, 1, 15), vence: Fecha(2027, 1, 14));

    test('vence hoy: aún cubre, con 0 días y en el margen', () {
      expect(
        vigenciaDe([soat], Fecha(2027, 1, 14)),
        Vigencia(
          EstadoVigencia.proximo,
          vence: Fecha(2027, 1, 14),
          diasRestantes: 0,
        ),
      );
      expect(
        vigenciaDe([soat], Fecha(2027, 1, 15)).estado,
        EstadoVigencia.vencido,
      );
    });

    test('el margen por defecto es de 30 días y se puede cambiar', () {
      expect(margenVigenciaDias, 30);
      final hoy = Fecha(2026, 12, 14); // faltan 31
      expect(vigenciaDe([soat], hoy).estado, EstadoVigencia.vigente);
      expect(
        vigenciaDe([soat], hoy, margenDias: 31).estado,
        EstadoVigencia.proximo,
      );
      expect(
        vigenciaDe([soat], Fecha(2027, 1, 13), margenDias: 0).estado,
        EstadoVigencia.vigente,
      );
    });

    test('sin fecha de vencimiento no inventa un estado', () {
      expect(vigenciaDe(const [], Fecha(2026, 1, 1)), Vigencia.sinBase);
      expect(
        vigenciaDe([
          (desde: Fecha(2026, 1, 1), vence: null),
        ], Fecha(2026, 2, 1)),
        Vigencia.sinBase,
      );
    });

    test('el 29 de febrero cuenta como un día más', () {
      final s = vigenciaDe([
        (desde: null, vence: Fecha(2024, 3, 1)),
      ], Fecha(2024, 2, 28));
      expect(s.diasRestantes, 2);
      expect(vencimientoPropuesto(Fecha(2024, 2, 29), 12), Fecha(2025, 2, 28));
      expect(vencimientoPropuesto(Fecha(2027, 3, 1), 12), Fecha(2028, 2, 29));
      expect(vencimientoPropuesto(Fecha(2028, 2, 29), 48), Fecha(2032, 2, 28));
    });

    test('solo la última renovación decide, en el orden que lleguen', () {
      final viejas = [
        (desde: Fecha(2023, 1, 15), vence: Fecha(2024, 1, 14)),
        (desde: Fecha(2024, 1, 15), vence: Fecha(2025, 1, 14)),
        (desde: Fecha(2025, 1, 15), vence: Fecha(2026, 1, 14)),
      ];
      final esperado = vigenciaDe([soat], Fecha(2026, 6, 1));
      expect(vigenciaDe([...viejas, soat], Fecha(2026, 6, 1)), esperado);
      expect(
        vigenciaDe([soat, ...viejas.reversed], Fecha(2026, 6, 1)),
        esperado,
      );
      // Una anterior con un vencimiento más largo, por un error al anotarla.
      expect(
        vigenciaDe([
          (desde: Fecha(2025, 1, 15), vence: Fecha(2029, 1, 14)),
          soat,
        ], Fecha(2026, 6, 1)),
        esperado,
      );
    });

    test('la siguiente sin hueco alarga; con hueco, hoy está vencido', () {
      final antes = (desde: Fecha(2025, 1, 15), vence: Fecha(2026, 1, 14));
      expect(
        vigenciaDe([antes, soat], Fecha(2025, 12, 20)).vence,
        Fecha(2027, 1, 14),
      );
      final corta = (desde: Fecha(2025, 1, 15), vence: Fecha(2025, 12, 1));
      expect(
        vigenciaDe([corta, soat], Fecha(2025, 12, 21)),
        Vigencia(
          EstadoVigencia.vencido,
          vence: Fecha(2025, 12, 1),
          diasRestantes: -20,
          empieza: Fecha(2026, 1, 15),
        ),
      );
      // Vigente hoy, pero se acabará antes de que empiece la siguiente.
      expect(
        vigenciaDe([corta, soat], Fecha(2025, 11, 20)),
        Vigencia(
          EstadoVigencia.proximo,
          vence: Fecha(2025, 12, 1),
          diasRestantes: 11,
        ),
      );
      expect(
        vigenciaDe([soat], Fecha(2025, 12, 21)),
        Vigencia(EstadoVigencia.vencido, empieza: Fecha(2026, 1, 15)),
      );
    });
  });

  test('resume las multas como la especificación', () {
    final m = mapa(v['multas']);
    final r = resumirMultas([
      for (final [estado, valor] in filas(m['multas']))
        (
          estado: EstadoMulta.values.byName(estado! as String),
          valor: valor as int?,
        ),
    ]);
    final e = mapa(m['resumen']);
    expect(r.registradas, e['registradas']);
    expect(r.pendientes, e['pendientes']);
    expect(r.totalPendiente, e['total_pendiente']);
    expect(r.pendientesSinValor, e['sin_valor']);
    expect(r.impugnadas, e['impugnadas']);
    expect(r.hayPendientes, isTrue);
  });

  test('sin multas, o sin pendientes', () {
    final vacio = resumirMultas(const []);
    expect((vacio.sinMultas, vacio.hayPendientes), (true, false));
    final pagadas = resumirMultas([
      (estado: EstadoMulta.pagada, valor: 100),
      (estado: EstadoMulta.anulada, valor: 200),
    ]);
    expect((pagadas.sinMultas, pagadas.hayPendientes), (false, false));
    expect(pagadas.totalPendiente, 0);
  });

  test('Colombia es un dato: SOAT y tecnomecánica con su categoría', () {
    expect(perfilColombia.moneda, 'COP');
    expect(perfilColombia.documento('soat')?.categoria, 'insurance');
    expect(perfilColombia.documento('rtm')?.categoria, 'inspection');
    expect(perfilColombia.documento('itv'), isNull);
    expect(perfilColombia.documento(codigoDocumentoPropio), isNull);
  });
}
