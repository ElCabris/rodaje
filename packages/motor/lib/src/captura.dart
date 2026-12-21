import 'unidades.dart';

/// Los tres valores de una tanqueada: con dos se calcula el que falta.
enum CampoTanqueada { cantidad, precio, total }

final class ValoresTanqueada {
  const ValoresTanqueada({
    required this.ml,
    required this.precioUnitario,
    required this.total,
    required this.calculado,
  });

  final int ml;

  /// Centésimas por galón o por litro.
  final int precioUnitario;

  /// Centésimas.
  final int total;

  /// `null` si el usuario escribió los tres. Entonces no se corrige ninguno: si
  /// no cuadran, lo señala `validarTanqueada` (V7).
  final CampoTanqueada? calculado;
}

/// Completa una tanqueada. `null` si faltan datos o alguno no es positivo.
///
/// Los importes calculados se redondean a la unidad de moneda, porque en
/// Colombia no se cobran centavos.
ValoresTanqueada? completarTanqueada({
  int? ml,
  int? precioUnitario,
  int? total,
  UnidadVolumen unidad = UnidadVolumen.galon,
}) {
  if ([ml, precioUnitario, total].any((x) => x != null && x <= 0)) return null;
  switch ((ml, precioUnitario, total)) {
    case (final int m, final int p, final int t):
      return ValoresTanqueada(
        ml: m,
        precioUnitario: p,
        total: t,
        calculado: null,
      );
    case (null, final int p, final int t):
      final m = (t / p * unidad.ml).round();
      return m == 0
          ? null
          : ValoresTanqueada(
              ml: m,
              precioUnitario: p,
              total: t,
              calculado: CampoTanqueada.cantidad,
            );
    case (final int m, null, final int t):
      return ValoresTanqueada(
        ml: m,
        precioUnitario: _aUnidad(t / _cantidad(m, unidad)),
        total: t,
        calculado: CampoTanqueada.precio,
      );
    case (final int m, final int p, null):
      return ValoresTanqueada(
        ml: m,
        precioUnitario: p,
        total: _aUnidad(_cantidad(m, unidad) * p),
        calculado: CampoTanqueada.total,
      );
    default:
      return null;
  }
}

/// Cantidad con los tres decimales que muestra el surtidor. Sin este redondeo,
/// 1,750 gal guardados como 6.624 ml costarían $2 menos de lo pagado.
double _cantidad(int ml, UnidadVolumen unidad) =>
    (ml / unidad.ml * 1000).round() / 1000;

int _aUnidad(double centesimas) => (centesimas / 100).round() * 100;
