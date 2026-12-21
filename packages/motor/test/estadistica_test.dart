import 'package:motor/motor.dart';
import 'package:test/test.dart';

import 'vectores.dart';

void main() {
  final v = mapa(vectores['estadistica']);

  test('reproduce la P exacta de Mann-Kendall', () {
    for (final f in filas(v['mann_kendall_p'])) {
      expect(
        mannKendallP(f[0]! as int, f[1]! as int),
        closeTo(f[2]! as double, 1e-9),
      );
    }
  });

  test('reproduce la cola binomial', () {
    for (final f in filas(v['binomial'])) {
      final p = colaBinomial(
        previos: f[0]! as int,
        exposicionPrevia: f[1]! as int,
        recientes: f[2]! as int,
        exposicionReciente: f[3]! as int,
      );
      expect(p, closeTo(f[4]! as double, 1e-9));
    }
  });

  test('reproduce el desvío robusto', () {
    final a = mapa(vectores['anomalia']);
    final base = (a['base_l100']! as List<Object?>).cast<num>();
    final d = desvioRobusto(base, a['observado']! as num);
    expect(d.z, closeTo(a['z']! as double, 5e-5));
    expect(d.delta, closeTo(a['delta']! as double, 5e-5));
  });

  test('una base idéntica no divide por cero', () {
    final d = desvioRobusto(List.filled(8, 3.2), 3.3);
    expect(d.z.isFinite, isTrue);
    expect(d.z, lessThan(2.5));
  });

  test('percentiles y mediana', () {
    expect(mediana([3, 1, 2]), 2);
    expect(mediana([4, 1, 3, 2]), 2.5);
    expect(percentil([1, 2, 3, 4, 5], 25), 2);
    expect(percentil([7], 80), 7);
    expect(() => mediana([]), throwsArgumentError);
  });

  test('Theil-Sen ignora un atípico y admite abscisas repetidas', () {
    expect(pendienteTheilSen([0, 1, 2, 3, 4], [0, 2, 4, 6, 100]), 2);
    expect(pendienteTheilSen([1, 1], [2, 3]), isNull);
  });

  test('S cuenta pares que suben menos pares que bajan', () {
    expect(mannKendallS([1, 2, 3, 4]), 6);
    expect(mannKendallS([4, 3, 2, 1]), -6);
    expect(mannKendallS([1, 1, 1]), 0);
  });
}
