import 'package:motor/motor.dart';

import '../core/formato.dart';
import '../features/analysis/domain/propiedad.dart';
import 'textos.g.dart';

String textoGrupo(Textos t, GrupoCosto g) => switch (g) {
  GrupoCosto.combustible => t.grupoCombustible,
  GrupoCosto.mantenimiento => t.grupoMantenimiento,
  GrupoCosto.operacion => t.grupoOperacion,
  GrupoCosto.propiedad => t.grupoPropiedad,
};

String textoRango(Textos t, Rango? r) => switch (r) {
  Rango.mes => t.rangoMes,
  Rango.trimestre => t.rangoTrimestre,
  Rango.anio => t.rangoAnio,
  null => t.rangoTodo,
};

/// Los dos extremos, incluidos.
String textoFechas(Textos t, Periodo p) =>
    t.entreFechas(Formato.fecha(p.desde), Formato.fecha(p.hasta.masDias(-1)));

/// Por qué no hay costo por km.
String textoSinCosto(Textos t, Motivo m) => switch (m) {
  Motivo.distanciaInsuficiente => t.rodastePoco,
  _ => t.faltanLecturas,
};

/// «33 % más por km». Redondeado a cero, «casi igual».
String textoDelta(Textos t, double delta) {
  final pct = (delta * 100).round();
  if (pct == 0) return t.casiIgual;
  return pct > 0 ? t.masPorKm('$pct %') : t.menosPorKm('${-pct} %');
}

String textoFaltaPropiedad(Textos t, FaltaEnPropiedad f) => switch (f) {
  FaltaEnPropiedad.precio => t.faltaPrecioDeCompra,
  FaltaEnPropiedad.valorActual => t.faltaValorActual,
  FaltaEnPropiedad.odometroDeCompra => t.faltaOdometroDeCompra,
  FaltaEnPropiedad.distancia => t.rodastePoco,
};
