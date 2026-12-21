import 'dart:math' as math;

double mediana(Iterable<num> valores) => percentil(valores, 50);

/// Percentil con interpolación lineal entre rangos (el de NumPy por defecto).
double percentil(Iterable<num> valores, num p) {
  final v = [for (final x in valores) x.toDouble()]..sort();
  if (v.isEmpty) throw ArgumentError('Muestra vacía');
  final r = (v.length - 1) * p / 100;
  final i = r.floor();
  return i + 1 >= v.length ? v.last : v[i] + (v[i + 1] - v[i]) * (r - i);
}

/// Desviación absoluta mediana: una dispersión que los atípicos no inflan.
double mad(Iterable<num> valores) {
  final m = mediana(valores);
  return mediana(valores.map((x) => (x - m).abs()));
}

/// Desvío de un valor frente a su base.
typedef Desvio = ({double mediana, double z, double delta});

/// Desvío robusto. El [piso] evita que una base muy uniforme (MAD cercana a
/// cero) convierta una diferencia trivial en alerta.
Desvio desvioRobusto(Iterable<num> base, num valor, {double piso = 0.04}) {
  final m = mediana(base);
  if (m <= 0) throw ArgumentError('La mediana debe ser positiva');
  final escala = math.max(1.4826 * mad(base), piso * m);
  return (mediana: m, z: (valor - m) / escala, delta: valor / m - 1);
}

/// Pendiente de Theil-Sen: mediana de las pendientes de todos los pares.
/// `null` si no hay dos abscisas distintas.
double? pendienteTheilSen(List<num> x, List<num> y) {
  final pendientes = <double>[
    for (var i = 0; i < x.length; i++)
      for (var j = i + 1; j < x.length; j++)
        if (x[i] != x[j]) (y[j] - y[i]) / (x[j] - x[i]),
  ];
  return pendientes.isEmpty ? null : mediana(pendientes);
}

/// Estadístico S de Mann-Kendall: pares que suben menos pares que bajan.
int mannKendallS(List<num> y) {
  var s = 0;
  for (var i = 0; i < y.length; i++) {
    for (var j = i + 1; j < y.length; j++) {
      s += (y[j] - y[i]).sign.toInt();
    }
  }
  return s;
}

/// Probabilidad exacta de `S ≥ s` si no hubiera tendencia (una cola).
double mannKendallP(int n, int s) {
  // Permutaciones de n elementos con cada número de inversiones.
  var conteo = <double>[1];
  for (var k = 2; k <= n; k++) {
    final sig = List<double>.filled(conteo.length + k - 1, 0);
    for (var i = 0; i < conteo.length; i++) {
      for (var j = 0; j < k; j++) {
        sig[i + j] += conteo[i];
      }
    }
    conteo = sig;
  }
  final total = conteo.fold(0.0, (a, b) => a + b);
  final pares = n * (n - 1) ~/ 2;
  var favorables = 0.0;
  for (var inv = 0; inv < conteo.length; inv++) {
    if (pares - 2 * inv >= s) favorables += conteo[inv];
  }
  return favorables / total;
}

/// Probabilidad de ver al menos [recientes] eventos en [exposicionReciente] si
/// la tasa fuera la misma que dio [previos] en [exposicionPrevia].
double colaBinomial({
  required int previos,
  required num exposicionPrevia,
  required int recientes,
  required num exposicionReciente,
}) {
  final n = previos + recientes;
  final q = exposicionReciente / (exposicionPrevia + exposicionReciente);
  var suma = 0.0;
  var combinaciones = 1.0; // C(n, i)
  for (var i = 0; i <= n; i++) {
    if (i >= recientes) {
      suma += combinaciones * math.pow(q, i) * math.pow(1 - q, n - i);
    }
    combinaciones = combinaciones * (n - i) / (i + 1);
  }
  return suma;
}
