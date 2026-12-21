import 'package:motor/motor.dart';

import '../../planner/domain/agenda.dart';
import '../../timeline/domain/registro.dart';

/// Valor de `anomalies.status`.
enum EstadoAlerta {
  nueva('new'),
  confirmada('confirmed'),
  descartada('dismissed'),
  resuelta('resolved'),

  /// Ya no se cumple y nadie la había revisado, o cambió un registro que cita.
  obsoleta('obsolete');

  const EstadoAlerta(this.codigo);
  final String codigo;
}

/// Valor de `anomalies.dismiss_reason`.
enum RazonDescarte {
  trafico('traffic'),
  terreno('terrain'),
  clima('weather'),
  carga('load'),
  registroErrado('wrong_record'),
  otra('other');

  const RazonDescarte(this.codigo);
  final String codigo;

  /// Tráfico, terreno, clima y carga solo explican un consumo.
  static List<RazonDescarte> para(String regla) =>
      esDeConsumo(regla) ? values : const [registroErrado, otra];
}

bool esDeConsumo(String regla) => regla.startsWith('consumo.');

/// Una alerta tal como quedó guardada la última vez que se detectó.
final class AlertaGuardada {
  const AlertaGuardada({
    required this.id,
    required this.alerta,
    required this.estado,
    required this.detectadaEl,
    this.razon,
    this.firmas = const {},
  });

  final String id;
  final Alerta alerta;
  final EstadoAlerta estado;
  final Fecha detectadaEl;
  final RazonDescarte? razon;

  /// Cómo estaban los registros que cita.
  final Map<String, String> firmas;
}

/// Lo que dicen hoy las reglas.
final class Deteccion {
  const Deteccion(this.alertas, this.firmas);
  final List<Alerta> alertas;

  /// Cómo está hoy cada registro. Si se corrige uno, cambia su firma.
  final Map<String, String> firmas;
}

/// Reemplazos y reparaciones de una moto, en orden de bitácora.
final class HistorialTaller {
  const HistorialTaller({
    this.reemplazos = const [],
    this.correctivos = const [],
  });
  final List<Reemplazo> reemplazos;
  final List<Correctivo> correctivos;
}

/// Lo que se cambia por calendario, no porque se dañe: que dure poco no dice
/// nada de la moto.
const fluidos = {
  'engine_oil',
  'gear_oil',
  'fork_oil',
  'coolant',
  'brake_fluid',
};

Deteccion detectar({
  required List<Ventana> ventanas,
  required List<AlertaGuardada> guardadas,
  required HistorialTaller taller,
  required Agenda? agenda,
  required List<LineaCosto> lineas,
  required List<Registro> linea,
  required Fecha hoy,
}) {
  final puntos = linea.puntos;
  final alertas = detectarAnomalias(
    Contexto(
      ventanas: ventanas,
      veredictos: veredictos(guardadas),
      reemplazos: _sinRepetir(taller.reemplazos),
      correctivos: taller.correctivos,
      planes: [
        for (final p in agenda?.planes ?? const <PlanEnAgenda>[])
          PlanEvaluado(
            p.plan.regla,
            p.situacion,
            esDeSeguridad: p.plan.procedimiento.esDeSeguridad,
          ),
      ],
      gastoRecurrentePorMes: gastoPorMes(lineas, linea, hoy),
      primerTotalM: puntos.firstOrNull?.totalM ?? 0,
      totalActualM: puntos.lastOrNull?.totalM ?? 0,
    ),
  );
  // Un repuesto anotado como trabajo y como pieza daría la misma alerta dos
  // veces; sin el intervalo del plan, la del repuesto cita menos registros.
  // Queda la primera, que es la de mayor nivel.
  final piezas = <Set<String>>[];
  bool repetida(Alerta a) {
    if (a.regla != const PiezaReincidente().codigo) return false;
    if (piezas.any((p) => p.containsAll(a.observados))) return true;
    piezas.add(a.observados.toSet());
    return false;
  }

  return Deteccion(
    [
      for (final a in alertas)
        if (!repetida(a)) a,
    ],
    {
      for (final r in linea) r.id: '${r.fecha}|${r.totalM}',
      // De una tanqueada importa lo que mide su ventana.
      for (final w in ventanas) w.id: '${w.distanciaM}|${w.ml}',
    },
  );
}

/// Lo que dijo el usuario de las alertas de consumo. Las de tendencia no
/// cuentan: confirmar una no hace anómalos sus ocho tanques.
Map<String, Veredicto> veredictos(List<AlertaGuardada> guardadas) {
  final r = <String, Veredicto>{};
  for (final g in guardadas) {
    if (g.alerta.regla != const PicoConsumo().codigo) continue;
    final v = switch (g.estado) {
      EstadoAlerta.confirmada || EstadoAlerta.resuelta => Veredicto.confirmada,
      EstadoAlerta.descartada => Veredicto.descartada,
      _ => null,
    };
    if (v == null) continue;
    for (final id in g.alerta.observados) {
      if (r[id] != Veredicto.confirmada) r[id] = v;
    }
  }
  return r;
}

/// La misma pieza dos veces en un registro, como dos bombillos iguales, no es
/// una pieza que duró 0 km. Una llanta sin posición no se sabe cuál es.
List<Reemplazo> _sinRepetir(List<Reemplazo> reemplazos) {
  final vistos = <(String, String, String?)>{};
  return [
    for (final r in reemplazos)
      if (vistos.add((r.registroId, r.pieza, r.posicion)) &&
          !(r.esDeSeguridad &&
              r.posicion == null &&
              r.pieza.contains('llanta')))
        r,
  ];
}

/// Meses completos desde que hay registros, hasta el anterior al de [hoy]:
/// lo recurrente, en costo causado. Solo los últimos que usa la regla.
List<({String mes, int importe})> gastoPorMes(
  List<LineaCosto> lineas,
  List<Registro> linea,
  Fecha hoy,
) {
  final primero = linea.firstOrNull?.fecha;
  if (primero == null) return const [];
  var mes = Fecha(primero.anio, primero.mes, 1);
  if (mes != primero) mes = mes.masMeses(1);
  final fin = Fecha(hoy.anio, hoy.mes, 1);
  const cuantos = GastoMensualAlto.baseMaxima + 1;
  final desde = fin.masMeses(-cuantos);
  if (mes < desde) mes = desde;
  final puntos = linea.puntos;
  return [
    for (; mes < fin; mes = mes.masMeses(1))
      (
        mes: '${mes.anio}-${'${mes.mes}'.padLeft(2, '0')}',
        importe: resumirCostos(
          lineas,
          Periodo(mes, mes.masMeses(1)),
          base: BaseCosto.causado,
          filtro: FiltroCostos(
            grupos: GrupoCosto.values.toSet(),
            extraordinarios: false,
          ),
          puntos: puntos,
        ).total,
      ),
  ];
}

/// Qué hay que escribir para que lo guardado diga lo mismo que [Deteccion].
final class CambioDeAlerta {
  const CambioDeAlerta({
    required this.estado,
    this.id,
    this.alerta,
    this.firmas = const {},
  });

  /// `null` si es nueva.
  final String? id;

  /// Lo que hay que guardar de ella. `null` si solo cambia el estado.
  final Alerta? alerta;
  final EstadoAlerta estado;

  /// Las de los registros que cita [alerta].
  final Map<String, String> firmas;
}

/// Une lo guardado con lo detectado. Ver `docs/04-matematica.md`, 4.5.
List<CambioDeAlerta> conciliarAlertas(
  List<AlertaGuardada> guardadas,
  Deteccion d,
) {
  final porHuella = {for (final g in guardadas) g.alerta.huella: g};
  final detectadas = <String>{};
  final cambios = <CambioDeAlerta>[];
  for (final a in d.alertas) {
    detectadas.add(a.huella);
    final firmas = {
      for (final id in [...a.observados, ...a.base]) id: ?d.firmas[id],
    };
    final g = porHuella[a.huella];
    if (g == null) {
      cambios.add(
        CambioDeAlerta(estado: EstadoAlerta.nueva, alerta: a, firmas: firmas),
      );
      continue;
    }
    final estado = _alVolverAVerla(g, a);
    if (estado != g.estado || !_igual(g, a, firmas)) {
      cambios.add(
        CambioDeAlerta(id: g.id, estado: estado, alerta: a, firmas: firmas),
      );
    }
  }
  for (final g in guardadas) {
    if (detectadas.contains(g.alerta.huella) ||
        g.estado == EstadoAlerta.obsoleta) {
      continue;
    }
    // Lo que el usuario ya revisó se queda como lo dejó, salvo que cambien los
    // datos en que se basó.
    final cambio = g.firmas.entries.any((f) => d.firmas[f.key] != f.value);
    if (g.estado == EstadoAlerta.nueva || cambio) {
      cambios.add(CambioDeAlerta(id: g.id, estado: EstadoAlerta.obsoleta));
    }
  }
  return cambios;
}

EstadoAlerta _alVolverAVerla(AlertaGuardada g, Alerta a) {
  final sube = a.nivel.index > g.alerta.nivel.index;
  return switch (g.estado) {
    EstadoAlerta.obsoleta => EstadoAlerta.nueva,
    EstadoAlerta.descartada when sube => EstadoAlerta.nueva,
    // Se dijo que estaba arreglado, pero hay registros nuevos que lo repiten.
    EstadoAlerta.resuelta
        when sube ||
            a.observados.any((id) => !g.alerta.observados.contains(id)) =>
      EstadoAlerta.nueva,
    _ => g.estado,
  };
}

/// Los valores del cálculo no cuentan: un mantenimiento vencido cambia cada
/// día, y la pantalla muestra los de ahora.
bool _igual(AlertaGuardada g, Alerta a, Map<String, String> firmas) =>
    g.alerta.nivel == a.nivel &&
    g.alerta.version == a.version &&
    _mismos(g.alerta.observados, a.observados) &&
    _mismos(g.alerta.base, a.base) &&
    _mismosMapas(g.firmas, firmas);

bool _mismos(List<String> a, List<String> b) =>
    a.length == b.length && a.toSet().containsAll(b);

bool _mismosMapas(Map<String, String> a, Map<String, String> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

/// Una alerta con lo último que se sabe de ella.
final class AlertaDeMoto {
  const AlertaDeMoto(this.guardada, {this.actual});
  final AlertaGuardada guardada;

  /// Como la detectan hoy las reglas. `null` si ya no se cumple.
  final Alerta? actual;

  String get id => guardada.id;
  EstadoAlerta get estado => guardada.estado;
  bool get vigente => actual != null;

  /// Los valores de hoy si sigue vigente; si no, los últimos guardados.
  Alerta get alerta => actual ?? guardada.alerta;

  /// Lo que hay que mirar: las nuevas y las confirmadas que siguen vigentes.
  bool get abierta =>
      estado == EstadoAlerta.nueva ||
      (estado == EstadoAlerta.confirmada && vigente);
}

/// De la más urgente a la más vieja.
List<AlertaDeMoto> unirAlertas(List<AlertaGuardada> guardadas, Deteccion d) {
  final actuales = {for (final a in d.alertas) a.huella: a};
  int orden(AlertaDeMoto a) => switch (a.estado) {
    EstadoAlerta.nueva => 0,
    _ when a.abierta => 1,
    _ => 2,
  };
  return [
    for (final g in guardadas)
      AlertaDeMoto(
        g,
        actual: g.estado == EstadoAlerta.obsoleta
            ? null
            : actuales[g.alerta.huella],
      ),
  ]..sort((a, b) {
    var c = orden(a).compareTo(orden(b));
    if (c == 0) c = b.alerta.nivel.index.compareTo(a.alerta.nivel.index);
    if (c == 0) c = b.guardada.detectadaEl.compareTo(a.guardada.detectadaEl);
    return c;
  });
}

abstract interface class RepositorioAlertas {
  Stream<List<AlertaGuardada>> observar(String motoId);
  Stream<HistorialTaller> observarTaller(String motoId);

  /// Guarda lo que cambió según [conciliarAlertas].
  Future<void> conciliar(String motoId, Deteccion d);

  /// Lo que el usuario dice de una alerta. [razon] solo vale al descartarla.
  Future<Deshacer> marcar(
    String id,
    EstadoAlerta estado, {
    RazonDescarte? razon,
  });
}
