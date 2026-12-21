import 'dart:math' as math;

import 'fecha.dart';

enum UnidadTiempo { dia, semana, mes, anio }

/// Cada cuánto se repite un procedimiento en el tiempo.
final class Lapso {
  const Lapso(this.cantidad, this.unidad);
  final int cantidad;
  final UnidadTiempo unidad;

  Fecha desde(Fecha f) => switch (unidad) {
    UnidadTiempo.dia => f.masDias(cantidad),
    UnidadTiempo.semana => f.masDias(cantidad * 7),
    UnidadTiempo.mes => f.masMeses(cantidad),
    UnidadTiempo.anio => f.masMeses(cantidad * 12),
  };
}

/// `primero`: vence con el primer criterio que se cumpla.
/// `todos`: solo cuando se cumplan los dos.
enum Combinacion { primero, todos }

enum EstadoPlan { sinBase, pendiente, proximo, vencido }

final class Plan {
  Plan({
    required this.procedimientoId,
    this.intervaloM,
    this.lapso,
    this.combinacion = Combinacion.primero,
    this.avisoM = 200000,
    this.avisoDias = 15,
  }) {
    if (intervaloM == null && lapso == null) {
      throw ArgumentError('El plan necesita distancia, tiempo o ambos');
    }
    if ((intervaloM ?? 1) <= 0 || (lapso?.cantidad ?? 1) <= 0) {
      throw ArgumentError('Los intervalos deben ser positivos');
    }
  }

  /// Distingue *inspeccionar* de *reemplazar*: son procedimientos distintos.
  final String procedimientoId;
  final int? intervaloM;
  final Lapso? lapso;
  final Combinacion combinacion;
  final int avisoM;
  final int avisoDias;
}

/// Una vez que se hizo el procedimiento, registrada o declarada por el usuario.
final class Realizacion {
  const Realizacion({
    required this.procedimientoId,
    this.fecha,
    this.totalM,
    this.registroId,
  });
  final String procedimientoId;
  final Fecha? fecha;
  final int? totalM;

  /// `null` si es la base declarada antes de usar la app.
  final String? registroId;
}

final class SituacionPlan {
  const SituacionPlan({
    required this.estado,
    this.restanteM,
    this.restanteDias,
    this.fechaLimite,
    this.fechaPrevista,
    this.exceso = 0,
    this.ultima,
  });

  final EstadoPlan estado;

  /// Negativos cuando ya se pasó.
  final int? restanteM;
  final int? restanteDias;
  final Fecha? fechaLimite;

  /// Cuándo avisar. Convierte los km restantes en días según el ritmo de uso.
  final Fecha? fechaPrevista;

  /// Cuánto se excedió, como fracción del intervalo. 0 si no ha vencido.
  final double exceso;
  final Realizacion? ultima;
}

/// La realización más reciente de [procedimientoId]. A igual fecha, la de mayor
/// distancia.
Realizacion? ultimaRealizacion(
  String procedimientoId,
  Iterable<Realizacion> historial,
) {
  Realizacion? mejor;
  for (final r in historial) {
    if (r.procedimientoId != procedimientoId) continue;
    if (mejor == null || _comparar(r, mejor) > 0) mejor = r;
  }
  return mejor;
}

int _comparar(Realizacion a, Realizacion b) {
  if (a.fecha != null && b.fecha != null) {
    final c = a.fecha!.compareTo(b.fecha!);
    if (c != 0) return c;
  }
  return (a.totalM ?? -1).compareTo(b.totalM ?? -1);
}

/// Situación de [plan] hoy. Un intervalo cuenta desde lo que se hizo, no desde
/// lo que estaba planeado.
SituacionPlan evaluarPlan(
  Plan plan, {
  required Realizacion? ultima,
  required int? totalActualM,
  required Fecha hoy,
  double? ritmoMPorDia,
}) {
  final porDistancia =
      plan.intervaloM != null && ultima?.totalM != null && totalActualM != null;
  final porTiempo = plan.lapso != null && ultima?.fecha != null;
  final faltaUno =
      (plan.intervaloM != null && !porDistancia) ||
      (plan.lapso != null && !porTiempo);
  // Con `todos`, un criterio desconocido impide afirmar que se cumplen todos.
  if ((!porDistancia && !porTiempo) ||
      (faltaUno && plan.combinacion == Combinacion.todos)) {
    return SituacionPlan(estado: EstadoPlan.sinBase, ultima: ultima);
  }

  final restanteM = porDistancia
      ? ultima!.totalM! + plan.intervaloM! - totalActualM
      : null;
  final limite = porTiempo ? plan.lapso!.desde(ultima!.fecha!) : null;
  final restanteDias = limite == null ? null : hoy.diasHasta(limite);

  final vencidos = [
    if (restanteM != null) restanteM < 0,
    if (restanteDias != null) restanteDias < 0,
  ];
  final proximos = [
    if (restanteM != null) restanteM <= plan.avisoM,
    if (restanteDias != null) restanteDias <= plan.avisoDias,
  ];
  final todos = plan.combinacion == Combinacion.todos;
  bool cumple(List<bool> c) => todos ? c.every((x) => x) : c.any((x) => x);

  final excesos = [
    if (restanteM != null) -restanteM / plan.intervaloM!,
    if (restanteDias != null) -restanteDias / ultima!.fecha!.diasHasta(limite!),
  ];
  final vencido = cumple(vencidos);

  return SituacionPlan(
    estado: vencido
        ? EstadoPlan.vencido
        : cumple(proximos)
        ? EstadoPlan.proximo
        : EstadoPlan.pendiente,
    restanteM: restanteM,
    restanteDias: restanteDias,
    fechaLimite: limite,
    fechaPrevista: _prevista(hoy, restanteM, limite, ritmoMPorDia, todos),
    exceso: vencido ? excesos.reduce(todos ? math.min : math.max) : 0,
    ultima: ultima,
  );
}

Fecha? _prevista(
  Fecha hoy,
  int? restanteM,
  Fecha? limite,
  double? ritmo,
  bool todos,
) {
  final porDistancia = restanteM == null || ritmo == null || ritmo <= 0
      ? null
      : hoy.masDias(math.max(0, (restanteM / ritmo).floor()));
  // Con `todos` y un ritmo desconocido no se sabe cuándo se cumplirá la
  // distancia; anunciar solo la fecha límite sería engañoso.
  if (todos && restanteM != null && porDistancia == null) return null;
  final fechas = [?limite, ?porDistancia];
  if (fechas.isEmpty) return null;
  return fechas.reduce((a, b) => (todos ? a > b : a < b) ? a : b);
}
