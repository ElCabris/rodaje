import 'package:motor/motor.dart';
import 'package:test/test.dart';

void main() {
  final total = aCentesimas(28000), precio = aCentesimas(16000);
  final ml = galonesAMl(1.75);

  test('con dos valores se calcula el tercero', () {
    final cantidad = completarTanqueada(total: total, precioUnitario: precio)!;
    expect(mlAGalones(cantidad.ml), closeTo(1.75, 5e-4));
    expect(cantidad.calculado, CampoTanqueada.cantidad);

    final t = completarTanqueada(ml: ml, precioUnitario: precio)!;
    expect((t.total, t.calculado), (total, CampoTanqueada.total));

    final p = completarTanqueada(ml: ml, total: total)!;
    expect((p.precioUnitario, p.calculado), (precio, CampoTanqueada.precio));
  });

  test('el total coincide con lo que marca el surtidor', () {
    for (var milesimas = 100; milesimas <= 4000; milesimas += 7) {
      final v = completarTanqueada(
        ml: galonesAMl(milesimas / 1000),
        precioUnitario: precio,
      )!;
      expect(v.total, aCentesimas(milesimas * 16), reason: '$milesimas');
    }
  });

  test('también en litros', () {
    final v = completarTanqueada(
      total: aCentesimas(30000),
      precioUnitario: aCentesimas(4000),
      unidad: UnidadVolumen.litro,
    )!;
    expect(v.ml, 7500);
  });

  test('lo calculado siempre pasa la validación de coherencia', () {
    for (var pesos = 5000; pesos < 90000; pesos += 777) {
      final v = completarTanqueada(
        total: aCentesimas(pesos),
        precioUnitario: aCentesimas(15827),
      )!;
      expect(
        validarTanqueada(
          ml: v.ml,
          total: v.total,
          precioUnitario: v.precioUnitario,
        ),
        isEmpty,
      );
    }
  });

  test('con los tres no corrige ninguno', () {
    final v = completarTanqueada(ml: ml, precioUnitario: precio, total: 1)!;
    expect((v.ml, v.precioUnitario, v.total), (ml, precio, 1));
    expect(v.calculado, isNull);
  });

  test('sin datos suficientes o no positivos no inventa nada', () {
    expect(completarTanqueada(total: total), isNull);
    expect(completarTanqueada(total: 0, precioUnitario: precio), isNull);
    expect(completarTanqueada(total: total, precioUnitario: -1), isNull);
    expect(completarTanqueada(total: 1, precioUnitario: precio), isNull);
  });
}
