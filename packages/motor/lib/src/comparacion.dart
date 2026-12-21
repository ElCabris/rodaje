import 'costos.dart';
import 'fecha.dart';
import 'odometro.dart';
import 'resultado.dart';
import 'unidades.dart';

/// Tramo de calendario que se analiza.
enum Rango {
  mes(1),
  trimestre(3),
  anio(12);

  const Rango(this.meses);
  final int meses;

  /// El que contiene [f]. El trimestre es el del año: enero a marzo, etc.
  Periodo que(Fecha f) {
    final inicio = Fecha(f.anio, (f.mes - 1) ~/ meses * meses + 1, 1);
    return Periodo(inicio, inicio.masMeses(meses));
  }
}

/// [periodo] recortado a [hoy] y el que le corresponde [mesesAtras].
///
/// Si está en curso se comparan los mismos días: contra el anterior completo,
/// un trimestre a medias siempre parecería haber gastado menos.
({Periodo actual, Periodo anterior}) periodosComparables(
  Periodo periodo, {
  required int mesesAtras,
  required Fecha hoy,
}) {
  final desde = periodo.desde.masMeses(-mesesAtras);
  final hasta = periodo.hasta.masMeses(-mesesAtras);
  final fin = hoy.masDias(1);
  if (hoy < periodo.desde || fin >= periodo.hasta) {
    return (actual: periodo, anterior: Periodo(desde, hasta));
  }
  final corte = desde.masDias(periodo.desde.diasHasta(fin));
  return (
    actual: Periodo(periodo.desde, fin),
    anterior: Periodo(desde, corte < hasta ? corte : hasta),
  );
}

/// Un periodo por kilómetro, repartido entre sus grupos.
final class CostoDePeriodo {
  const CostoDePeriodo({
    required this.porKm,
    required this.resumen,
    required this.distanciaM,
  });

  /// Total en centésimas por km. Sin cifra, dice por qué.
  final Resultado<double> porKm;

  /// Lo que se sumó, en el periodo que de verdad cubren las lecturas. Si no hay
  /// cifra por km, en el periodo pedido.
  final ResumenCostos resumen;

  /// `null` si no se pudo medir.
  final double? distanciaM;

  /// Centésimas por km de un grupo. `null` si no hay cifra por km.
  double? porKmDe(GrupoCosto g) => porKm.hayCifra
      ? (resumen.porGrupo[g] ?? 0) / metrosAKm(distanciaM!)
      : null;
}

CostoDePeriodo costoDePeriodo(
  Iterable<LineaCosto> lineas,
  List<PuntoOdometro> puntos,
  Periodo periodo, {
  BaseCosto base = BaseCosto.causado,
  FiltroCostos filtro = const FiltroCostos(grupos: gruposOperativos),
}) {
  final porKm = costoPorKm(lineas, puntos, periodo, base: base, filtro: filtro);
  return CostoDePeriodo(
    porKm: porKm,
    distanciaM: distanciaEnPeriodo(puntos, periodo).valor,
    resumen: resumirCostos(
      lineas,
      porKm.hayCifra ? porKm.periodo! : periodo,
      base: base,
      filtro: filtro,
      puntos: puntos,
    ),
  );
}

/// Diferencia de costo por km entre dos periodos. Dice cuánto cambió y en qué
/// grupos, no por qué.
final class ComparacionCostos {
  const ComparacionCostos(this.actual, this.anterior);
  final CostoDePeriodo actual;
  final CostoDePeriodo anterior;

  bool get hayCifra => actual.porKm.hayCifra && anterior.porKm.hayCifra;

  /// Centésimas por km de más. `null` si falta algún lado.
  double? get diferencia =>
      hayCifra ? actual.porKm.valor! - anterior.porKm.valor! : null;

  /// Fracción: 0,33 es un 33 % más. `null` también si antes no costó nada.
  double? get delta => hayCifra && anterior.porKm.valor! > 0
      ? diferencia! / anterior.porKm.valor!
      : null;

  /// Suman [diferencia]. Vacío si no hay cifra.
  Map<GrupoCosto, double> get porGrupo => {
    if (hayCifra)
      for (final g in {
        ...anterior.resumen.porGrupo.keys,
        ...actual.resumen.porGrupo.keys,
      })
        g: actual.porKmDe(g)! - anterior.porKmDe(g)!,
  };
}
