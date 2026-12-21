import 'package:motor/motor.dart';

import 'plan_de_moto.dart';

final class PlanEnAgenda {
  const PlanEnAgenda(this.plan, this.situacion);
  final PlanDeMoto plan;
  final SituacionPlan situacion;
}

/// Cómo está una moto hoy. No se guarda nada: hacer un trabajo, corregirlo o
/// borrarlo reprograma los planes porque siempre se calculan de cero.
final class Agenda {
  const Agenda({required this.planes, this.ultimaLectura});

  /// De lo más urgente a lo menos.
  final List<PlanEnAgenda> planes;
  final Fecha? ultimaLectura;

  List<PlanEnAgenda> en(EstadoPlan estado) => [
    for (final p in planes)
      if (p.situacion.estado == estado) p,
  ];
}

Agenda armarAgenda({
  required Iterable<PlanDeMoto> planes,
  required List<Realizacion> realizaciones,
  required List<PuntoOdometro> lecturas,
  required Fecha hoy,
}) {
  final ultima = lecturas.lastOrNull;
  final ritmo = ritmoDiario(lecturas, hoy).valor;
  final evaluados = [
    for (final p in planes)
      PlanEnAgenda(
        p,
        evaluarPlan(
          p.regla,
          ultima: ultimaRealizacion(p.regla.procedimientoId, [
            ?p.base,
            ...realizaciones,
          ]),
          totalActualM: ultima?.totalM,
          fechaLectura: ultima?.fecha,
          hoy: hoy,
          ritmoMPorDia: ritmo,
        ),
      ),
  ]..sort(_porUrgencia);
  return Agenda(planes: evaluados, ultimaLectura: ultima?.fecha);
}

const _urgencia = {
  EstadoPlan.vencido: 0,
  EstadoPlan.proximo: 1,
  EstadoPlan.pendiente: 2,
  EstadoPlan.sinBase: 3,
};

int _porUrgencia(PlanEnAgenda a, PlanEnAgenda b) {
  final x = a.situacion, y = b.situacion;
  var c = _urgencia[x.estado]!.compareTo(_urgencia[y.estado]!);
  if (c == 0) c = y.exceso.compareTo(x.exceso);
  if (c == 0 && x.fechaPrevista != null && y.fechaPrevista != null) {
    c = x.fechaPrevista!.compareTo(y.fechaPrevista!);
  }
  if (c == 0) c = (x.restanteM ?? 1 << 40).compareTo(y.restanteM ?? 1 << 40);
  return c != 0
      ? c
      : a.plan.procedimiento.nombre.compareTo(b.plan.procedimiento.nombre);
}

/// Por qué se avisa de un plan ese día.
enum MotivoAviso { seAcerca, toca, vencido }

/// Todo lo que hay que recordar de una moto un mismo día.
typedef AvisoDeAgenda = ({Fecha dia, List<(PlanEnAgenda, MotivoAviso)> planes});

/// Días en que avisar, siempre después de [hoy]: al entrar en el margen, al
/// tocar y, si ya se pasó, a la semana.
List<AvisoDeAgenda> avisosDe(Agenda agenda, Fecha hoy) {
  final dias = <Fecha, List<(PlanEnAgenda, MotivoAviso)>>{};
  for (final p in agenda.planes) {
    final s = p.situacion;
    if (s.estado == EstadoPlan.sinBase) continue;
    void avisar(Fecha dia, MotivoAviso m) => (dias[dia] ??= []).add((p, m));
    final aviso = s.fechaAviso, prevista = s.fechaPrevista;
    if (s.estado == EstadoPlan.vencido) {
      var dia = s.fechaLimite != null && s.fechaLimite! < hoy
          ? s.fechaLimite!
          : hoy;
      while (dia <= hoy) {
        dia = dia.masDias(7);
      }
      avisar(dia, MotivoAviso.vencido);
      continue;
    }
    if (aviso != null && aviso > hoy) avisar(aviso, MotivoAviso.seAcerca);
    if (prevista != null && prevista > hoy && prevista != aviso) {
      avisar(prevista, MotivoAviso.toca);
    }
  }
  return [
    for (final dia in dias.keys.toList()..sort())
      (dia: dia, planes: dias[dia]!),
  ];
}

const diasSinLectura = 14;

/// Cuándo pedir el odómetro. Sin él, los planes por kilómetros dejan de saber
/// si algo venció. `null` si ningún plan lo necesita.
Fecha? cuandoPedirLectura(Agenda agenda, Fecha hoy) {
  final ultima = agenda.ultimaLectura;
  final hacenFalta = agenda.planes.any(
    (p) =>
        p.plan.regla.intervaloM != null &&
        p.situacion.estado != EstadoPlan.sinBase,
  );
  if (ultima == null || !hacenFalta) return null;
  var dia = ultima;
  while (dia <= hoy) {
    dia = dia.masDias(diasSinLectura);
  }
  return dia;
}
