import '../features/maintenance/domain/falla.dart';
import '../features/maintenance/domain/intervencion.dart';
import 'textos.g.dart';

String textoAccion(Textos t, Accion a) => switch (a) {
  Accion.inspeccionar => t.accionRevisar,
  Accion.limpiar => t.accionLimpiar,
  Accion.ajustar => t.accionAjustar,
  Accion.lubricar => t.accionLubricar,
  Accion.reemplazar => t.accionCambiar,
};

/// «Cambiar aceite de motor».
String textoProcedimiento(Textos t, Procedimiento p) {
  final n = p.nombre;
  // Una sigla, como ABS, se deja como está.
  final esSigla = n.length > 1 && n[1] == n[1].toUpperCase();
  return '${textoAccion(t, p.accion)} '
      '${esSigla ? n : n[0].toLowerCase() + n.substring(1)}';
}

String textoTipo(Textos t, TipoIntervencion tipo) => switch (tipo) {
  TipoIntervencion.preventivo => t.tipoPreventivo,
  TipoIntervencion.correctivo => t.tipoCorrectivo,
  TipoIntervencion.revisionGeneral => t.tipoRevisionGeneral,
};

/// Sin la explicación del formulario: «Preventivo».
String textoTipoCorto(Textos t, TipoIntervencion tipo) => switch (tipo) {
  TipoIntervencion.preventivo => t.informePreventivo,
  TipoIntervencion.correctivo => t.informeCorrectivo,
  TipoIntervencion.revisionGeneral => t.tipoRevisionGeneral,
};

String textoLado(Textos t, Lado l) => switch (l) {
  Lado.delantero => t.ladoDelantero,
  Lado.trasero => t.ladoTrasero,
  Lado.izquierdo => t.ladoIzquierdo,
  Lado.derecho => t.ladoDerecho,
};

String textoClase(Textos t, ClaseRepuesto c) => switch (c) {
  ClaseRepuesto.repuesto => t.claseRepuesto,
  ClaseRepuesto.lubricante => t.claseLubricante,
  ClaseRepuesto.llanta => t.claseLlanta,
};

String textoUnidad(Textos t, UnidadRepuesto u) => switch (u) {
  UnidadRepuesto.unidad => t.unidadUnidades,
  UnidadRepuesto.mililitro => 'ml',
  UnidadRepuesto.gramo => 'g',
};

String textoGravedad(Textos t, GravedadFalla g) => switch (g) {
  GravedadFalla.leve => t.gravedadLeve,
  GravedadFalla.moderada => t.gravedadModerada,
  GravedadFalla.detiene => t.gravedadDetiene,
};

String textoParte(Textos t, ParteDeMoto p) => switch (p) {
  ParteDeMoto.motor => t.parteMotor,
  ParteDeMoto.combustible => t.parteCombustible,
  ParteDeMoto.transmision => t.parteTransmision,
  ParteDeMoto.frenos => t.parteFrenos,
  ParteDeMoto.ruedas => t.parteRuedas,
  ParteDeMoto.direccion => t.parteDireccion,
  ParteDeMoto.electrico => t.parteElectrico,
  ParteDeMoto.carroceria => t.parteCarroceria,
};
