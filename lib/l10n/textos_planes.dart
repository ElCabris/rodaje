import 'package:motor/motor.dart';

import '../core/formato.dart';
import 'textos.g.dart';

String textoUnidadTiempo(Textos t, UnidadTiempo u) => switch (u) {
  UnidadTiempo.dia => t.unidadDias,
  UnidadTiempo.semana => t.unidadSemanas,
  UnidadTiempo.mes => t.unidadMeses,
  UnidadTiempo.anio => t.unidadAnios,
};

String _lapso(Textos t, Lapso l) => switch (l.unidad) {
  UnidadTiempo.dia => t.nDias(l.cantidad),
  UnidadTiempo.semana => t.nSemanas(l.cantidad),
  UnidadTiempo.mes => t.nMeses(l.cantidad),
  UnidadTiempo.anio => t.nAnios(l.cantidad),
};

/// «cada 3.000 km o 6 meses, lo primero que ocurra».
String textoIntervalo(Textos t, Plan p) {
  final partes = [
    if (p.intervaloM != null) Formato.km(p.intervaloM!),
    if (p.lapso != null) _lapso(t, p.lapso!),
  ];
  if (partes.length == 1) return t.cada(partes.single);
  return p.combinacion == Combinacion.primero
      ? t.cadaLoPrimero(partes.first, partes.last)
      : t.cadaAmbos(partes.first, partes.last);
}

/// Cuánto falta o cuánto se pasó.
String textoSituacion(Textos t, SituacionPlan s) {
  final km = s.restanteM, dias = s.restanteDias;
  switch (s.estado) {
    case EstadoPlan.sinBase:
      return t.sinBaseDetalle;
    case EstadoPlan.vencido:
      return t.vencidoHace(
        [
          if (km != null && km < 0) Formato.km(-km),
          if (dias != null && dias < 0) t.nDias(-dias),
        ].join(t.yTambien),
      );
    case EstadoPlan.proximo || EstadoPlan.pendiente:
      final prevista = s.fechaPrevista;
      return [
        if (km != null) t.faltan(Formato.km(km < 0 ? 0 : km)),
        if (prevista != null)
          // La fecha límite es exacta; la que sale de los km, una estimación.
          prevista == s.fechaLimite
              ? t.venceEl(Formato.fecha(prevista))
              : t.haciaEl(Formato.fecha(prevista)),
      ].join(' · ');
  }
}
