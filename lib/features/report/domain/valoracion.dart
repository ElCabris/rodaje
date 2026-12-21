import 'dart:math' as math;

import 'package:motor/motor.dart';

import 'anuncios.dart';

/// Por qué un anuncio no entra en el rango. Se dice en la lista para que no
/// parezca que la app lo ignoró.
enum FueraDeRango { futuro, vencido, otroAnio }

final class Valoracion {
  const Valoracion({required this.rango, required this.fuera, this.odometroM});

  /// Sin cifra con menos de [minimoComparables] anuncios vigentes.
  final Resultado<RangoVenta> rango;
  final Map<String, FueraDeRango> fuera;

  /// Los km de la moto con que se compararon los anuncios.
  final int? odometroM;

  int get vigentes => rango.n;
  int get faltan => math.max(0, minimoComparables - vigentes);
}

/// Rango de precio pedido por motos como esta. Lo invertido en ella no entra:
/// se muestra aparte.
Valoracion valorar({
  required List<Anuncio> anuncios,
  required List<Ajuste> ajustes,
  required Fecha hoy,
  int? anio,
  int? odometroM,
}) => Valoracion(
  rango: estimarRangoVenta(
    [for (final a in anuncios) a.precioVisto],
    hoy: hoy,
    anio: anio,
    odometroM: odometroM,
    ajustes: [for (final a in ajustes) a.declarado],
  ),
  odometroM: odometroM,
  fuera: {for (final a in anuncios) a.id: ?_porQueNo(a, hoy, anio)},
);

FueraDeRango? _porQueNo(Anuncio a, Fecha hoy, int? anio) {
  if (a.vistoEl > hoy) return FueraDeRango.futuro;
  if (a.vistoEl.diasHasta(hoy) > vigenciaAnunciosDias) {
    return FueraDeRango.vencido;
  }
  if (anio != null &&
      a.anio != null &&
      (a.anio! - anio).abs() > toleranciaAniosAnuncios) {
    return FueraDeRango.otroAnio;
  }
  return null;
}
