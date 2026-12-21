import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/analysis/domain/propiedad.dart';
import 'package:rodaje/features/garage/domain/moto.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';

void main() {
  final tableros = [
    Tablero(
      TramoOdometro(
        id: 's1',
        seq: 1,
        lecturaInicialM: kmAMetros(5000),
        aperturaM: kmAMetros(5000),
      ),
      Fecha(2025, 1, 1),
    ),
  ];
  Registro lectura(Fecha f, int km) => Registro(
    id: '$f',
    tipo: TipoRegistro.lectura,
    fecha: f,
    orden: 0,
    tableroId: 's1',
    totalM: kmAMetros(km),
  );
  final linea = [
    lectura(Fecha(2025, 1, 1), 5000),
    lectura(Fecha(2025, 1, 11), 5100),
    lectura(Fecha(2026, 1, 1), 9100),
  ];
  final lineas = [
    for (final (i, (grupo, pesos)) in const [
      (GrupoCosto.combustible, 2000000),
      (GrupoCosto.mantenimiento, 1000000),
      (GrupoCosto.propiedad, 150000),
    ].indexed)
      LineaCosto(
        id: '$i',
        fecha: Fecha(2025, 6, 1),
        categoria: '$i',
        grupo: grupo,
        importe: aCentesimas(pesos),
      ),
  ];
  AnalisisPropiedad analizar(ValorDeMoto v, [List<Registro>? otra]) =>
      analizarPropiedad(
        valor: v,
        lineas: lineas,
        linea: otra ?? linea,
        tableros: tableros,
      )!;
  final precio = aCentesimas(8000000), actual = aCentesimas(6200000);

  test('la compra no se suma aparte de la depreciación', () {
    // Comprada con 100 km: hasta 9.100 son los 9.000 km de la especificación.
    final a = analizar(
      ValorDeMoto(
        compradaEl: Fecha(2024, 3, 1),
        precio: precio,
        lecturaCompraM: kmAMetros(100),
        actual: actual,
      ),
    );
    expect(a.costo.depreciacion, aCentesimas(1800000));
    expect(a.costo.total, aCentesimas(4950000));
    expect(a.distanciaM, kmAMetros(9000));
    expect(a.costo.porKm, aCentesimas(550));
    expect(a.falta, isNull);
    expect(a.sinGastosHasta, Fecha(2025, 1, 1));
    expect(
      a.porGrupo.values.fold(0, (s, x) => s + x),
      a.costo.gastos,
      reason: 'el desglose suma los gastos',
    );
  });

  test(
    'sin el valor de hoy es «sin depreciación» desde el primer registro',
    () {
      final a = analizar(ValorDeMoto(precio: precio));
      expect(a.falta, FaltaEnPropiedad.valorActual);
      expect(a.costo.depreciacion, isNull);
      expect(a.costo.porKm, aCentesimas(3150000) / 4100);
      expect(a.desde, Fecha(2025, 1, 1));
      expect(analizar(const ValorDeMoto()).falta, FaltaEnPropiedad.precio);
    },
  );

  test('sin saber los km de la compra no divide la depreciación', () {
    final a = analizar(
      ValorDeMoto(
        compradaEl: Fecha(2024, 3, 1),
        precio: precio,
        actual: actual,
      ),
    );
    expect(a.falta, FaltaEnPropiedad.odometroDeCompra);
    expect((a.costo.porKm, a.distanciaM), (null, null));
    expect(a.costo.total, aCentesimas(4950000));
  });

  test('una compra dentro del historial toma los km de sus lecturas', () {
    final a = analizar(
      ValorDeMoto(
        compradaEl: Fecha(2025, 1, 6),
        precio: precio,
        actual: actual,
      ),
    );
    expect(a.distanciaM, kmAMetros(9100 - 5050));
    expect(a.sinGastosHasta, isNull);
  });

  test('un odómetro de compra mayor que el actual no cuadra', () {
    final a = analizar(
      ValorDeMoto(
        precio: precio,
        actual: actual,
        lecturaCompraM: kmAMetros(20000),
      ),
    );
    expect(a.falta, FaltaEnPropiedad.odometroDeCompra);
  });

  test('con pocos km hay total pero no costo por km', () {
    final a = analizar(
      ValorDeMoto(
        precio: precio,
        actual: actual,
        lecturaCompraM: kmAMetros(5000),
      ),
      [linea[0], lectura(Fecha(2025, 1, 5), 5050)],
    );
    expect(a.falta, FaltaEnPropiedad.distancia);
    expect(a.costo.porKm, isNull);
  });
}
