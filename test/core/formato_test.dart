import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/core/formato.dart';

void main() {
  test('escribe miles con punto y decimales con coma', () {
    expect(Formato.numero(0), '0');
    expect(Formato.numero(999), '999');
    expect(Formato.numero(1000), '1.000');
    expect(Formato.numero(1234567.891, decimales: 2), '1.234.567,89');
    expect(Formato.numero(-1500), '−1.500');
    expect(Formato.numero(-0.2), '0', reason: 'sin un «−0»');
  });

  test('dinero, distancia, volumen y fecha', () {
    expect(Formato.dinero(aCentesimas(28000)), r'$ 28.000');
    expect(Formato.dinero(aCentesimas(-5000)), r'−$ 5.000');
    expect(Formato.km(10990000), '10.990 km');
    expect(Formato.galones(galonesAMl(1.75)), '1,750 gal');
    expect(Formato.galones(galonesAMl(1.755), decimales: 2), '1,75 gal');
    expect(Formato.fecha(Fecha(2026, 12, 21)), '21 dic 2026');
  });

  void lee(NumeroLeido? Function(String) f, Map<String, double?> casos) {
    casos.forEach((texto, valor) {
      expect(f(texto)?.valor, valor, reason: '«$texto»');
    });
  }

  test('lee cantidades con coma o punto decimal', () {
    lee(leerCantidad, {
      '1,75': 1.75,
      '1.75': 1.75,
      '1,750': 1.75,
      '1.750': 1.75,
      '0.500': 0.5,
      '2': 2,
      '2,': 2,
      '': null,
      'abc': null,
      '-1': null,
      '1,2,3': null,
    });
  });

  test('lee importes y kilómetros con separador de miles', () {
    lee(leerGrande, {
      '28000': 28000,
      '28.000': 28000,
      r'$ 28.000': 28000,
      '1.948.000': 1948000,
      '1.948.000,50': 1948000.5,
      '1,948,000.50': 1948000.5,
      '10560,5': 10560.5,
      '10560.5': 10560.5,
      '12.34.567': null,
      '1.234,567,8': null,
    });
  });

  test('avisa cuando el número se presta a confusión', () {
    expect(leerCantidad('1.750')!.ambiguo, isTrue);
    expect(leerCantidad('1,750')!.ambiguo, isFalse);
    expect(leerCantidad('1.75')!.ambiguo, isFalse);
    expect(leerCantidad('0.500')!.ambiguo, isFalse);
    expect(leerGrande('28.000')!.ambiguo, isFalse);
    expect(leerGrande('28,000')!.ambiguo, isTrue, reason: '¿28 o 28.000?');
  });

  test('lo que se escribe se vuelve a leer igual', () {
    for (final n in [0, 7, 999, 1000, 28000, 1948000]) {
      expect(leerGrande(Formato.numero(n))!.valor, n);
    }
  });

  test('lo exacto se vuelve a leer igual', () {
    for (final (valor, texto) in [
      (0, '0'),
      (10000, '10.000'),
      (10000.5, '10.000,5'),
      (100, '100'),
      (16123.45, '16.123,45'),
      (12.345, '12,345'),
    ]) {
      expect(Formato.exacto(valor), texto);
      expect(leerGrande(texto)!.valor, valor);
    }
    expect(leerCantidad(Formato.exacto(2.1))!.valor, 2.1);
  });
}
