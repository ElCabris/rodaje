import 'dart:math' as math;

import 'estadistica.dart';
import 'fecha.dart';
import 'odometro.dart';
import 'resultado.dart';
import 'unidades.dart';

enum GrupoCosto { combustible, mantenimiento, operacion, propiedad }

/// Grupos que forman el costo operativo. Los de propiedad van al TCO.
const Set<GrupoCosto> gruposOperativos = {
  GrupoCosto.combustible,
  GrupoCosto.mantenimiento,
  GrupoCosto.operacion,
};

/// Cómo se reparte un pago que cubre más que el día en que se hizo.
sealed class Reparto {
  const Reparto({this.cerradoEl});

  /// Si lo pagado dejó de servir antes de tiempo (una llanta que se reemplaza),
  /// el saldo se causa ese día.
  final Fecha? cerradoEl;
}

final class RepartoTiempo extends Reparto {
  RepartoTiempo(this.desde, this.hasta, {super.cerradoEl}) {
    if (hasta <= desde) throw ArgumentError('El reparto termina sin empezar');
  }
  final Fecha desde;
  final Fecha hasta;
}

final class RepartoDistancia extends Reparto {
  RepartoDistancia(this.totalInicialM, this.vidaM, {super.cerradoEl}) {
    if (vidaM <= 0) throw ArgumentError('La vida útil debe ser positiva');
  }
  final int totalInicialM;
  final int vidaM;
}

/// Un renglón de dinero. Los reembolsos llevan [importe] negativo.
final class LineaCosto {
  const LineaCosto({
    required this.id,
    required this.fecha,
    required this.categoria,
    required this.grupo,
    required this.importe,
    this.recurrente = true,
    this.reparto,
  });

  final String id;
  final Fecha fecha;
  final String categoria;
  final GrupoCosto grupo;

  /// Centésimas de moneda.
  final int importe;
  final bool recurrente;
  final Reparto? reparto;
}

/// `caja`: lo pagado en la fecha de pago.
/// `causado`: lo que corresponde al periodo según el reparto.
enum BaseCosto { caja, causado }

final class FiltroCostos {
  const FiltroCostos({
    this.grupos = const {...GrupoCosto.values},
    this.categoriasExcluidas = const {},
    this.recurrentes = true,
    this.extraordinarios = true,
  });

  final Set<GrupoCosto> grupos;
  final Set<String> categoriasExcluidas;
  final bool recurrentes;
  final bool extraordinarios;

  bool admite(LineaCosto l) =>
      grupos.contains(l.grupo) &&
      !categoriasExcluidas.contains(l.categoria) &&
      (l.recurrente ? recurrentes : extraordinarios);
}

/// Parte de [importe] que corresponde a `[periodo)`. Se restan acumulados para
/// que las partes sumen el importe exacto, sin perder centésimas.
int repartirPorTiempo(
  int importe,
  Fecha desde,
  Fecha hasta,
  Periodo periodo, {
  Fecha? cerradoEl,
}) {
  final dias = desde.diasHasta(hasta);
  int acumulado(Fecha f) {
    if (cerradoEl != null && f > cerradoEl) return importe;
    final corridos = math.min(math.max(desde.diasHasta(f), 0), dias);
    return divisionPiso(importe * corridos, dias);
  }

  return acumulado(periodo.hasta) - acumulado(periodo.desde);
}

int _repartirPorDistancia(
  int importe,
  RepartoDistancia r,
  Periodo periodo,
  List<PuntoOdometro> puntos,
) {
  int acumulado(Fecha f) {
    if (r.cerradoEl != null && f > r.cerradoEl!) return importe;
    final total = _totalAcotado(puntos, f);
    if (total == null) return 0;
    final rodado = math.min(math.max(total - r.totalInicialM, 0), r.vidaM);
    return divisionPiso(importe * rodado, r.vidaM);
  }

  return acumulado(periodo.hasta) - acumulado(periodo.desde);
}

/// Total al empezar [f]; fuera de las lecturas, el extremo conocido. Así solo
/// se causa distancia que de verdad se midió.
int? _totalAcotado(List<PuntoOdometro> puntos, Fecha f) {
  if (puntos.isEmpty) return null;
  if (f <= puntos.first.fecha) return puntos.first.totalM;
  if (f > puntos.last.fecha) return puntos.last.totalM;
  return interpolarTotal(puntos, f)!.round();
}

/// Importe de una línea que corresponde a [periodo].
int importeEnPeriodo(
  LineaCosto l,
  Periodo periodo,
  BaseCosto base, {
  List<PuntoOdometro> puntos = const [],
}) {
  final reparto = l.reparto;
  if (base == BaseCosto.caja || reparto == null) {
    return periodo.contiene(l.fecha) ? l.importe : 0;
  }
  return switch (reparto) {
    RepartoTiempo(:final desde, :final hasta, :final cerradoEl) =>
      repartirPorTiempo(l.importe, desde, hasta, periodo, cerradoEl: cerradoEl),
    RepartoDistancia() => _repartirPorDistancia(
      l.importe,
      reparto,
      periodo,
      puntos,
    ),
  };
}

final class ResumenCostos {
  const ResumenCostos(this.porCategoria, this.porGrupo, this.lineas);
  final Map<String, int> porCategoria;
  final Map<GrupoCosto, int> porGrupo;

  /// Líneas que aportaron algo al periodo.
  final List<String> lineas;

  int get total => porGrupo.values.fold(0, (a, b) => a + b);
}

ResumenCostos resumirCostos(
  Iterable<LineaCosto> lineas,
  Periodo periodo, {
  BaseCosto base = BaseCosto.caja,
  FiltroCostos filtro = const FiltroCostos(),
  List<PuntoOdometro> puntos = const [],
}) {
  final porCategoria = <String, int>{};
  final porGrupo = <GrupoCosto, int>{};
  final ids = <String>[];
  for (final l in lineas.where(filtro.admite)) {
    final x = importeEnPeriodo(l, periodo, base, puntos: puntos);
    if (x == 0) continue;
    porCategoria.update(l.categoria, (v) => v + x, ifAbsent: () => x);
    porGrupo.update(l.grupo, (v) => v + x, ifAbsent: () => x);
    ids.add(l.id);
  }
  return ResumenCostos(porCategoria, porGrupo, ids);
}

/// Con menos distancia, un costo por km no dice nada útil.
const int distanciaMinimaCostoM = 100000;

/// Centésimas por kilómetro en [periodo].
///
/// Si las lecturas no cubren el periodo, costos y distancia se recortan igual;
/// de lo contrario se dividirían gastos de un mes entre km de una semana.
Resultado<double> costoPorKm(
  Iterable<LineaCosto> lineas,
  List<PuntoOdometro> puntos,
  Periodo periodo, {
  BaseCosto base = BaseCosto.causado,
  FiltroCostos filtro = const FiltroCostos(grupos: gruposOperativos),
}) {
  final distancia = distanciaEnPeriodo(puntos, periodo);
  final metros = distancia.valor;
  if (metros == null) return Resultado.sinCifra(distancia.motivo!);
  final medido = distancia.periodo!;
  final r = resumirCostos(
    lineas,
    medido,
    base: base,
    filtro: filtro,
    puntos: puntos,
  );
  if (metros < distanciaMinimaCostoM) {
    return Resultado.sinCifra(
      Motivo.distanciaInsuficiente,
      n: r.lineas.length,
      periodo: medido,
    );
  }
  return Resultado(
    r.total / metrosAKm(metros),
    calidad: distancia.calidad,
    n: r.lineas.length,
    periodo: medido,
    registros: r.lineas,
  );
}

final class CostoPropiedad {
  const CostoPropiedad({
    required this.gastos,
    required this.depreciacion,
    required this.porKm,
  });

  final int gastos;

  /// Compra menos valor actual o de venta. `null` si falta alguno de los dos;
  /// entonces el total se rotula «sin depreciación».
  final int? depreciacion;

  /// Centésimas por km; `null` si se rodó muy poco.
  final double? porKm;

  int get total => gastos + (depreciacion ?? 0);
}

/// Costo total de propiedad. La compra **no** se suma aparte: la depreciación
/// ya es la parte de la compra que se perdió.
CostoPropiedad costoTotalPropiedad({
  required int gastos,
  required num distanciaM,
  int? compra,
  int? valorActual,
}) {
  final depreciacion = compra == null || valorActual == null
      ? null
      : compra - valorActual;
  final total = gastos + (depreciacion ?? 0);
  return CostoPropiedad(
    gastos: gastos,
    depreciacion: depreciacion,
    porKm: distanciaM < distanciaMinimaCostoM
        ? null
        : total / metrosAKm(distanciaM),
  );
}

typedef Proyeccion = ({int bajo, int esperado, int alto});

/// Gasto previsto para un mes: lo recurrente de los últimos seis meses completos
/// más [programado] (mantenimientos y vencimientos ya conocidos para ese mes).
Resultado<Proyeccion> proyectarMes(
  List<int> recurrentePorMes, {
  int programado = 0,
}) {
  final n = recurrentePorMes.length;
  if (n < 3) return Resultado.sinCifra(Motivo.muestraInsuficiente, n: n);
  final base = recurrentePorMes.sublist(math.max(0, n - 6));
  int p(num q) => percentil(base, q).round() + programado;
  return Resultado(
    (bajo: p(25), esperado: p(50), alto: p(75)),
    calidad: base.length < 6 ? Calidad.baja : Calidad.estimada,
    n: base.length,
  );
}
