import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/analysis/domain/costos.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';

void main() {
  final hoy = Fecha(2026, 12, 21);
  Registro lectura(Fecha f, int km) => Registro(
    id: '$f',
    tipo: TipoRegistro.lectura,
    fecha: f,
    orden: 0,
    totalM: kmAMetros(km),
  );
  // 1.000 km por trimestre, y 820 en los 82 días que van del cuarto.
  final linea = [
    lectura(Fecha(2026, 4, 1), 10000),
    lectura(Fecha(2026, 7, 1), 11000),
    lectura(Fecha(2026, 10, 1), 12000),
    lectura(Fecha(2026, 12, 21), 12820),
  ];
  LineaCosto pago(
    Fecha f,
    int pesos, {
    String categoria = 'fuel',
    GrupoCosto grupo = GrupoCosto.combustible,
    bool recurrente = true,
    Reparto? reparto,
  }) => LineaCosto(
    id: '$f-$categoria',
    fecha: f,
    categoria: categoria,
    grupo: grupo,
    importe: aCentesimas(pesos),
    recurrente: recurrente,
    reparto: reparto,
  );
  final lineas = [
    pago(Fecha(2026, 7, 10), 100000),
    pago(Fecha(2026, 9, 30), 500000, categoria: 'tire'),
    pago(Fecha(2026, 11, 10), 164000),
    pago(
      Fecha(2026, 11, 12),
      82000,
      categoria: 'part',
      grupo: GrupoCosto.mantenimiento,
      recurrente: false,
    ),
    pago(
      Fecha(2026, 10, 1),
      365000,
      categoria: 'insurance',
      grupo: GrupoCosto.propiedad,
      reparto: RepartoTiempo(Fecha(2026, 10, 1), Fecha(2027, 10, 1)),
    ),
  ];
  AnalisisCostos analizar(ConsultaCostos c) =>
      analizarCostos(c, lineas: lineas, linea: linea, hoy: hoy)!;

  test('el trimestre en curso va hasta hoy y separa la propiedad', () {
    final a = analizar(const ConsultaCostos());
    expect(a.periodo, Periodo(Fecha(2026, 10, 1), Fecha(2026, 12, 22)));
    expect((a.enCurso, a.hayAnterior), (true, true));
    // 246.000 en 820 km.
    expect(a.operativo.porKm.valor, aCentesimas(300));
    expect(a.operativo.porKmDe(GrupoCosto.combustible), aCentesimas(200));
    expect(a.operativo.porKmDe(GrupoCosto.mantenimiento), aCentesimas(100));
    // Del seguro solo corresponden 82 días.
    expect(a.propiedad.resumen.total, aCentesimas(82000));
    expect(
      analizar(
        const ConsultaCostos(base: BaseCosto.caja),
      ).propiedad.resumen.total,
      aCentesimas(365000),
    );
  });

  test('en curso compara los mismos días del anterior', () {
    final a = analizar(const ConsultaCostos());
    expect(a.otro, Periodo(Fecha(2026, 7, 1), Fecha(2026, 9, 21)));
    // La llanta del 30 de septiembre queda fuera de esos días.
    expect(a.comparacion!.anterior.resumen.total, aCentesimas(100000));
    expect(a.comparacion!.delta, isPositive);
    final completo = analizar(const ConsultaCostos(atras: 1));
    expect(completo.enCurso, isFalse);
    expect(completo.operativo.resumen.total, aCentesimas(600000));
    expect(completo.otro, Periodo(Fecha(2026, 4, 1), Fecha(2026, 7, 1)));
  });

  test('sin historial antes no hay comparación', () {
    final a = analizar(const ConsultaCostos(atras: 2));
    expect((a.otro, a.comparacion, a.hayAnterior), (null, null, false));
    expect(
      analizar(const ConsultaCostos(contra: Contra.anioPasado)).otro,
      isNull,
    );
    final todo = analizar(const ConsultaCostos(rango: null));
    expect(todo.periodo, Periodo(Fecha(2026, 4, 1), Fecha(2026, 12, 22)));
    expect(todo.comparacion, isNull);
  });

  test('los filtros valen para los dos lados y se aplican antes', () {
    final a = analizar(
      const ConsultaCostos(
        atras: 1,
        categoriasExcluidas: {'tire'},
        extraordinarios: false,
      ),
    );
    expect(a.operativo.resumen.total, aCentesimas(100000));
    expect(
      analizar(
        const ConsultaCostos(extraordinarios: false),
      ).operativo.porKm.valor,
      aCentesimas(200),
    );
    expect(
      analizar(
        const ConsultaCostos(categoriasExcluidas: {'insurance'}),
      ).propiedad.resumen.total,
      0,
    );
  });

  test('sin registros no hay nada que analizar', () {
    expect(
      analizarCostos(
        const ConsultaCostos(),
        lineas: const [],
        linea: const [],
        hoy: hoy,
      ),
      isNull,
    );
  });
}
