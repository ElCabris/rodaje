import 'estadistica.dart';
import 'fecha.dart';
import 'resultado.dart';

/// Un anuncio más antiguo ya no dice cuánto vale la moto hoy.
const vigenciaAnunciosDias = 180;

/// Años de diferencia con la moto que todavía se comparan.
const toleranciaAniosAnuncios = 2;

/// Con menos no se da precio.
const minimoComparables = 3;

/// Un precio de venta visto por el usuario, del mismo modelo de moto. Suele ser
/// un precio **pedido**, no pagado.
final class PrecioVisto {
  const PrecioVisto({
    required this.id,
    required this.fecha,
    required this.precio,
    this.anio,
    this.odometroM,
  });
  final String id;
  final Fecha fecha;

  /// Centésimas de moneda.
  final int precio;
  final int? anio;
  final int? odometroM;
}

/// Porcentaje que declara el usuario: estado, accesorios, reparación pendiente.
final class AjusteDeclarado {
  const AjusteDeclarado(this.etiqueta, this.fraccion);
  final String etiqueta;

  /// -0,05 resta el 5 %.
  final double fraccion;
}

final class RangoVenta {
  const RangoVenta({
    required this.bajo,
    required this.alto,
    required this.ajustes,
    required this.ajustadoPorKm,
  });

  /// Rango del mercado, antes de los ajustes declarados.
  final int bajo;
  final int alto;

  /// Cada ajuste en centésimas (extremo bajo, extremo alto), para mostrarlo en
  /// su propio renglón y no esconderlo dentro del rango.
  final Map<String, (int, int)> ajustes;
  final bool ajustadoPorKm;

  int get bajoFinal => ajustes.values.fold(bajo, (s, a) => s + a.$1);
  int get altoFinal => ajustes.values.fold(alto, (s, a) => s + a.$2);
}

/// Rango de precio de venta. Con menos de tres comparables no hay cifra.
///
/// Lo invertido en la moto no participa: no eleva el valor por sí solo.
Resultado<RangoVenta> estimarRangoVenta(
  Iterable<PrecioVisto> vistos, {
  required Fecha hoy,
  int? anio,
  int? odometroM,
  List<AjusteDeclarado> ajustes = const [],
  int vigenciaDias = vigenciaAnunciosDias,
  int toleranciaAnios = toleranciaAniosAnuncios,
}) {
  final v = [
    for (final c in vistos)
      if (c.fecha <= hoy &&
          c.fecha.diasHasta(hoy) <= vigenciaDias &&
          (anio == null ||
              c.anio == null ||
              (c.anio! - anio).abs() <= toleranciaAnios))
        c,
  ];
  if (v.length < minimoComparables) {
    return Resultado.sinCifra(Motivo.muestraInsuficiente, n: v.length);
  }
  final porKm = _ajustarPorKm(v, odometroM);
  final precios = porKm ?? [for (final c in v) c.precio.toDouble()];
  final pocos = precios.length < 5;
  final bajo = percentil(precios, pocos ? 0 : 25).round();
  final alto = percentil(precios, pocos ? 100 : 75).round();
  return Resultado(
    RangoVenta(
      bajo: bajo,
      alto: alto,
      ajustadoPorKm: porKm != null,
      ajustes: {
        for (final a in ajustes)
          a.etiqueta: (
            (bajo * a.fraccion).round(),
            (alto * a.fraccion).round(),
          ),
      },
    ),
    calidad: pocos ? Calidad.baja : Calidad.estimada,
    n: v.length,
    registros: [for (final c in v) c.id],
  );
}

/// Lleva cada precio al kilometraje de la moto. `null` si no se puede hacer con
/// honestidad: pocos datos, moto fuera del rango visto o pendiente absurda.
List<double>? _ajustarPorKm(List<PrecioVisto> v, int? odometroM) {
  if (odometroM == null || v.length < 8) return null;
  if (v.any((c) => c.odometroM == null)) return null;
  final km = [for (final c in v) c.odometroM!];
  final ordenados = [...km]..sort();
  if (odometroM < ordenados.first || odometroM > ordenados.last) return null;
  final pendiente = pendienteTheilSen(km, [for (final c in v) c.precio]);
  if (pendiente == null || pendiente >= 0) return null;
  return [for (final c in v) c.precio + pendiente * (odometroM - c.odometroM!)];
}
