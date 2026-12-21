import 'package:motor/motor.dart';
import 'package:test/test.dart';

void main() {
  final hoy = Fecha(2026, 12, 21);
  List<PrecioVisto> vistos(List<int> precios, {List<int>? km, Fecha? el}) => [
    for (final (i, p) in precios.indexed)
      PrecioVisto(
        id: 'p$i',
        fecha: el ?? hoy.masDias(-30),
        precio: p,
        anio: 2022,
        odometroM: km == null ? null : kmAMetros(km[i]),
      ),
  ];

  test('con menos de tres comparables no hay precio', () {
    final r = estimarRangoVenta(vistos([500, 600]), hoy: hoy);
    expect(r.motivo, Motivo.muestraInsuficiente);
    expect(r.n, 2);
  });

  test('con tres o cuatro, mínimo y máximo de baja confianza', () {
    final r = estimarRangoVenta(vistos([500, 700, 600]), hoy: hoy);
    expect((r.valor!.bajo, r.valor!.alto), (500, 700));
    expect(r.calidad, Calidad.baja);
  });

  test('desde cinco, percentiles 25 y 75', () {
    final r = estimarRangoVenta(vistos([100, 200, 300, 400, 5000]), hoy: hoy);
    expect((r.valor!.bajo, r.valor!.alto), (200, 400));
  });

  test('descarta los vencidos, los futuros y los de otros años', () {
    final viejos = vistos([500, 600, 700], el: hoy.masDias(-181));
    expect(estimarRangoVenta(viejos, hoy: hoy).n, 0);
    final futuros = vistos([500, 600, 700], el: hoy.masDias(1));
    expect(estimarRangoVenta(futuros, hoy: hoy).n, 0);
    expect(estimarRangoVenta(vistos([5, 6, 7]), hoy: hoy, anio: 2025).n, 0);
    expect(estimarRangoVenta(vistos([5, 6, 7]), hoy: hoy, anio: 2024).n, 3);
  });

  group('ajuste por km', () {
    final km = [10000, 12000, 14000, 16000, 18000, 20000, 22000, 24000];
    // $100 menos por cada 1.000 km, en centésimas: 1 por cada 100 m.
    final precios = [for (final k in km) 10000000 - k * 10];
    RangoVenta rango(int kmMoto, [List<int>? p]) => estimarRangoVenta(
      vistos(p ?? precios, km: km),
      hoy: hoy,
      odometroM: kmAMetros(kmMoto),
    ).valor!;

    test('lleva los precios al kilometraje de la moto', () {
      final r = rango(15000);
      expect(r.ajustadoPorKm, isTrue);
      expect(r.bajo, closeTo(10000000 - 150000, 1));
      expect(r.alto, closeTo(r.bajo, 1));
    });

    test('no extrapola ni usa una pendiente positiva', () {
      expect(rango(60000).ajustadoPorKm, isFalse);
      expect(rango(15000, precios.reversed.toList()).ajustadoPorKm, isFalse);
    });
  });

  test('los ajustes declarados quedan en renglones aparte', () {
    final r = estimarRangoVenta(
      vistos([1000, 1500, 2000]),
      hoy: hoy,
      ajustes: const [
        AjusteDeclarado('Llanta trasera por cambiar', -.05),
        AjusteDeclarado('Accesorios', .02),
      ],
    ).valor!;
    expect((r.bajo, r.alto), (1000, 2000));
    expect(r.ajustes['Llanta trasera por cambiar'], (-50, -100));
    expect((r.bajoFinal, r.altoFinal), (970, 1940));
  });
}
