import 'dart:math' as math;

import 'consumo.dart';
import 'estadistica.dart';
import 'intervalos.dart';

enum Nivel { informativo, advertencia, prioritaria }

/// Lo que el usuario dijo de una alerta anterior sobre este registro.
enum Veredicto { confirmada, descartada }

/// Diferencia estadística con su sustento. **No es un diagnóstico.**
///
/// Causas, componentes y acciones son códigos: la interfaz los traduce. Van sin
/// orden de probabilidad, porque no hay datos para estimarla.
final class Alerta {
  const Alerta({
    required this.regla,
    required this.version,
    required this.nivel,
    required this.huella,
    required this.observados,
    required this.calculo,
    this.base = const [],
    this.causas = const [],
    this.componentes = const [],
    this.acciones = const [],
  });

  final String regla;
  final int version;
  final Nivel nivel;

  /// Identidad estable: si la situación empeora, la alerta sube de nivel en
  /// vez de duplicarse.
  final String huella;

  /// Registros en los que se vio el comportamiento.
  final List<String> observados;

  /// Registros contra los que se comparó.
  final List<String> base;

  /// Valores, umbrales y tamaños de muestra usados.
  final Map<String, num> calculo;
  final List<String> causas;
  final List<String> componentes;
  final List<String> acciones;
}

/// Una pieza reemplazada, en orden de bitácora.
final class Reemplazo {
  const Reemplazo({
    required this.registroId,
    required this.pieza,
    required this.totalM,
    this.posicion,
    this.intervaloM,
    this.esDeSeguridad = false,
  });
  final String registroId;
  final String pieza;
  final String? posicion;
  final int totalM;

  /// Duración prevista por el plan, si existe.
  final int? intervaloM;
  final bool esDeSeguridad;
}

final class Correctivo {
  const Correctivo(this.registroId, this.totalM);
  final String registroId;
  final int totalM;
}

final class PlanEvaluado {
  const PlanEvaluado(this.plan, this.situacion, {this.esDeSeguridad = false});
  final Plan plan;
  final SituacionPlan situacion;
  final bool esDeSeguridad;
}

/// Todo lo que una regla puede mirar. Las listas van en orden de bitácora.
final class Contexto {
  const Contexto({
    this.ventanas = const [],
    this.veredictos = const {},
    this.reemplazos = const [],
    this.correctivos = const [],
    this.planes = const [],
    this.gastoRecurrentePorMes = const [],
    this.primerTotalM = 0,
    this.totalActualM = 0,
  });

  final List<Ventana> ventanas;

  /// Por identificador de la ventana (la tanqueada que la cierra).
  final Map<String, Veredicto> veredictos;
  final List<Reemplazo> reemplazos;
  final List<Correctivo> correctivos;
  final List<PlanEvaluado> planes;

  /// Meses completos: etiqueta `AAAA-MM` y centésimas.
  final List<({String mes, int importe})> gastoRecurrentePorMes;

  /// Desde dónde hay historial. Limita la exposición de los correctivos.
  final int primerTotalM;
  final int totalActualM;
}

/// Una regla explicable. Se añade otra sin tocar las existentes.
abstract interface class Regla {
  String get codigo;

  /// Sube cuando cambia la fórmula, para distinguir alertas antiguas.
  int get version;
  List<Alerta> evaluar(Contexto c);
}

const List<Regla> reglasIncluidas = [
  PicoConsumo(),
  AumentoProgresivo(),
  PiezaReincidente(),
  CorrectivosFrecuentes(),
  MantenimientoOmitido(),
  GastoMensualAlto(),
];

/// Evalúa las reglas y ordena de mayor a menor nivel.
List<Alerta> detectarAnomalias(
  Contexto c, {
  List<Regla> reglas = reglasIncluidas,
}) {
  final alertas = [for (final r in reglas) ...r.evaluar(c)];
  final orden = [for (final (i, a) in alertas.indexed) (i, a)];
  orden.sort((x, y) {
    final n = y.$2.nivel.index.compareTo(x.$2.nivel.index);
    return n != 0 ? n : x.$1.compareTo(y.$1);
  });
  return [for (final (_, a) in orden) a];
}

const _causasConsumo = [
  'presion_llantas_baja',
  'filtro_aire_sucio',
  'freno_rozando',
  'cadena_seca_o_tensa',
  'bujia_desgastada',
  'mezcla_o_inyeccion',
  'trafico_clima_o_carga',
];
const _componentesConsumo = [
  'llantas',
  'filtro_aire',
  'frenos',
  'cadena',
  'bujia',
];
const _accionesConsumo = [
  'medir_presion_en_frio',
  'revisar_filtro_aire',
  'girar_rueda_libre',
  'verificar_registros',
];

/// Consumo por encima de lo habitual en la propia moto.
final class PicoConsumo implements Regla {
  const PicoConsumo();

  static const baseMinima = 5;
  static const baseCompleta = 8;
  static const zMinimo = 2.5;
  static const deltaMinimo = 0.10;
  static const deltaPrioritario = 0.20;

  @override
  String get codigo => 'consumo.pico';
  @override
  int get version => 1;

  @override
  List<Alerta> evaluar(Contexto c) {
    final base = <Ventana>[];
    var racha = <(Ventana, Desvio)>[];

    // La base se congela mientras dure la racha: si las ventanas sospechosas
    // entraran en ella, el problema acabaría pareciendo normal.
    for (final w in c.ventanas.where((w) => w.esDefinitiva)) {
      final veredicto = c.veredictos[w.id];
      if (veredicto != Veredicto.descartada && base.length >= baseMinima) {
        final d = desvioRobusto(
          _ultimas(base).map((b) => b.rendimiento!.litrosPor100Km),
          w.rendimiento!.litrosPor100Km,
        );
        if (d.z >= zMinimo && d.delta >= deltaMinimo) {
          racha.add((w, d));
          continue;
        }
      }
      base.addAll([
        for (final (v, _) in racha)
          if (c.veredictos[v.id] != Veredicto.confirmada) v,
        if (veredicto != Veredicto.confirmada) w,
      ]);
      racha = [];
    }
    if (racha.isEmpty) return const [];

    final usada = _ultimas(base);
    final ultimas = racha.sublist(math.max(0, racha.length - 3));
    final deltaMedio =
        ultimas.fold(0.0, (s, r) => s + r.$2.delta) / ultimas.length;
    final Nivel nivel;
    if (usada.length < baseCompleta || racha.length < 2) {
      nivel = Nivel.informativo;
    } else if (racha.length >= 3 && deltaMedio >= deltaPrioritario) {
      nivel = Nivel.prioritaria;
    } else {
      nivel = Nivel.advertencia;
    }
    final (ultima, desvio) = racha.last;
    return [
      Alerta(
        regla: codigo,
        version: version,
        nivel: nivel,
        huella: '$codigo:${racha.first.$1.id}',
        observados: [for (final (w, _) in racha) w.id],
        base: [for (final w in usada) w.id],
        calculo: {
          'observado_l100': ultima.rendimiento!.litrosPor100Km,
          'mediana_l100': desvio.mediana,
          'z': desvio.z,
          'delta': desvio.delta,
          'delta_medio': deltaMedio,
          'seguidas': racha.length,
          'n_base': usada.length,
        },
        causas: _causasConsumo,
        componentes: _componentesConsumo,
        acciones: _accionesConsumo,
      ),
    ];
  }

  static List<Ventana> _ultimas(List<Ventana> base) =>
      base.sublist(math.max(0, base.length - baseCompleta));
}

/// Deterioro lento, que ninguna ventana aislada delata.
final class AumentoProgresivo implements Regla {
  const AumentoProgresivo();

  static const ventanas = 8;
  static const sMinimo = 18; // p = 0,016 con n = 8
  static const subidaMinima = 0.08;
  static const subidaAdvertencia = 0.15;

  @override
  String get codigo => 'consumo.tendencia';
  @override
  int get version => 1;

  @override
  List<Alerta> evaluar(Contexto c) {
    final todas = [
      for (final w in c.ventanas)
        if (w.esDefinitiva && c.veredictos[w.id] != Veredicto.confirmada) w,
    ];
    final actual = _tendencia(todas, todas.length);
    if (actual == null) return const [];

    // Se retrocede hasta la primera ventana en que ya se cumplía, para que la
    // misma tendencia conserve su huella al llegar tanqueadas nuevas.
    var fin = todas.length;
    while (_tendencia(todas, fin - 1) != null) {
      fin--;
    }
    final v = todas.sublist(todas.length - ventanas);
    return [
      Alerta(
        regla: codigo,
        version: version,
        nivel: actual.subida >= subidaAdvertencia
            ? Nivel.advertencia
            : Nivel.informativo,
        huella: '$codigo:${todas[fin - 1].id}',
        observados: [for (final w in v) w.id],
        calculo: {
          's': actual.s,
          'p': mannKendallP(ventanas, actual.s),
          'subida': actual.subida,
          'n': ventanas,
        },
        causas: _causasConsumo,
        componentes: _componentesConsumo,
        acciones: _accionesConsumo,
      ),
    ];
  }

  /// Tendencia de las ocho ventanas que terminan en [fin] (sin incluirlo).
  static ({int s, double subida})? _tendencia(List<Ventana> todas, int fin) {
    if (fin < ventanas) return null;
    final y = [
      for (final w in todas.sublist(fin - ventanas, fin))
        w.rendimiento!.litrosPor100Km,
    ];
    final s = mannKendallS(y);
    if (s < sMinimo) return null;
    final x = [for (var i = 0; i < ventanas; i++) i];
    final pendiente = pendienteTheilSen(x, y)!;
    final inicio = mediana([for (final i in x) y[i] - pendiente * i]);
    final subida = pendiente * (ventanas - 1) / inicio;
    return subida < subidaMinima ? null : (s: s, subida: subida);
  }
}

/// La misma pieza, en la misma posición, dura mucho menos de lo previsto.
final class PiezaReincidente implements Regla {
  const PiezaReincidente();

  static const fraccionCorta = 0.5;

  @override
  String get codigo => 'pieza.reincidente';
  @override
  int get version => 1;

  @override
  List<Alerta> evaluar(Contexto c) {
    final grupos = <(String, String?), List<Reemplazo>>{};
    for (final r in c.reemplazos) {
      grupos.putIfAbsent((r.pieza, r.posicion), () => []).add(r);
    }
    return [for (final g in grupos.values) ?_evaluarPieza(g)];
  }

  Alerta? _evaluarPieza(List<Reemplazo> g) {
    if (g.length < 2) return null;
    final duraciones = [
      for (var i = 1; i < g.length; i++) g[i].totalM - g[i - 1].totalM,
    ];
    // Cuántas duraciones cortas seguidas hay, contando desde la última.
    var seguidas = 0;
    num? referencia;
    for (var i = duraciones.length - 1; i >= 0; i--) {
      final previas = duraciones.sublist(0, i);
      final esperada =
          g[i + 1].intervaloM ??
          (previas.length >= 2 ? mediana(previas) : null);
      if (esperada == null || duraciones[i] >= fraccionCorta * esperada) break;
      referencia ??= esperada;
      seguidas++;
    }
    if (seguidas == 0) return null;
    final ultimo = g.last;
    final Nivel nivel;
    if (seguidas == 1) {
      nivel = Nivel.informativo;
    } else {
      nivel = ultimo.esDeSeguridad ? Nivel.prioritaria : Nivel.advertencia;
    }
    final observados = g.sublist(g.length - seguidas - 1);
    return Alerta(
      regla: codigo,
      version: version,
      nivel: nivel,
      huella:
          '$codigo:${ultimo.pieza}:${ultimo.posicion ?? '-'}:'
          '${observados.first.registroId}',
      observados: [for (final r in observados) r.registroId],
      calculo: {
        'duracion_m': duraciones.last,
        'esperada_m': referencia!,
        'seguidas': seguidas,
        'n': duraciones.length,
      },
      causas: const [
        'causa_de_fondo_sin_resolver',
        'calidad_del_repuesto',
        'instalacion_o_ajuste',
        'condiciones_de_uso',
      ],
      componentes: [ultimo.pieza],
      acciones: const ['revisar_sistema_completo', 'comparar_marca_referencia'],
    );
  }
}

/// Más reparaciones por kilómetro que antes.
final class CorrectivosFrecuentes implements Regla {
  const CorrectivosFrecuentes();

  static const recienteM = 3000000;
  static const previoM = 10000000;
  static const previoMinimoM = 3000000;
  static const minimos = 3;

  @override
  String get codigo => 'correctivos.frecuencia';
  @override
  int get version => 1;

  @override
  List<Alerta> evaluar(Contexto c) {
    final corte = c.totalActualM - recienteM;
    final inicio = math.max(c.primerTotalM, corte - previoM);
    final exposicion = corte - inicio;
    if (exposicion < previoMinimoM) return const [];
    final recientes = [
      for (final r in c.correctivos)
        if (r.totalM > corte) r.registroId,
    ];
    final previos = [
      for (final r in c.correctivos)
        if (r.totalM > inicio && r.totalM <= corte) r.registroId,
    ];
    if (recientes.length < minimos) return const [];
    final p = colaBinomial(
      previos: previos.length,
      exposicionPrevia: exposicion,
      recientes: recientes.length,
      exposicionReciente: recienteM,
    );
    if (p > 0.05) return const [];
    return [
      Alerta(
        regla: codigo,
        version: version,
        nivel: p <= 0.01 ? Nivel.advertencia : Nivel.informativo,
        huella: '$codigo:${recientes.first}',
        observados: recientes,
        base: previos,
        calculo: {
          'p': p,
          'recientes': recientes.length,
          'previos': previos.length,
          'exposicion_reciente_m': recienteM,
          'exposicion_previa_m': exposicion,
        },
        causas: const [
          'desgaste_general',
          'mantenimiento_preventivo_insuficiente',
          'uso_mas_exigente',
        ],
        acciones: const ['revision_general', 'revisar_planes'],
      ),
    ];
  }
}

/// Mantenimiento vencido, según cuánto se pasó de su intervalo.
final class MantenimientoOmitido implements Regla {
  const MantenimientoOmitido();

  @override
  String get codigo => 'mantenimiento.omitido';
  @override
  int get version => 1;

  @override
  List<Alerta> evaluar(Contexto c) => [
    for (final p in c.planes)
      if (p.situacion.estado == EstadoPlan.vencido)
        Alerta(
          regla: codigo,
          version: version,
          nivel: switch (p.situacion.exceso) {
            > 0.25 when p.esDeSeguridad => Nivel.prioritaria,
            > 0.10 => Nivel.advertencia,
            _ => Nivel.informativo,
          },
          huella:
              '$codigo:${p.plan.procedimientoId}:'
              '${p.situacion.ultima?.registroId ?? 'base'}',
          observados: [?p.situacion.ultima?.registroId],
          calculo: {
            'exceso': p.situacion.exceso,
            'restante_m': ?p.situacion.restanteM,
            'restante_dias': ?p.situacion.restanteDias,
          },
          componentes: [p.plan.procedimientoId],
          acciones: const [
            'programar_mantenimiento',
            'registrar_si_ya_se_hizo',
          ],
        ),
  ];
}

/// El último mes completo costó bastante más que los anteriores.
final class GastoMensualAlto implements Regla {
  const GastoMensualAlto();

  static const baseMinima = 6;
  static const baseMaxima = 12;
  static const deltaMinimo = 0.25;

  @override
  String get codigo => 'gasto.mensual';
  @override
  int get version => 1;

  @override
  List<Alerta> evaluar(Contexto c) {
    final meses = c.gastoRecurrentePorMes;
    if (meses.length <= baseMinima) return const [];
    final previos = meses.sublist(
      math.max(0, meses.length - 1 - baseMaxima),
      meses.length - 1,
    );
    final base = previos.map((m) => m.importe);
    if (mediana(base) <= 0) return const [];
    final d = desvioRobusto(base, meses.last.importe);
    if (d.z < PicoConsumo.zMinimo || d.delta < deltaMinimo) return const [];
    return [
      Alerta(
        regla: codigo,
        version: version,
        nivel: Nivel.informativo,
        huella: '$codigo:${meses.last.mes}',
        observados: const [],
        calculo: {
          'importe': meses.last.importe,
          'mediana': d.mediana,
          'z': d.z,
          'delta': d.delta,
          'n_base': previos.length,
        },
        acciones: const ['revisar_gastos_del_mes'],
      ),
    ];
  }
}
