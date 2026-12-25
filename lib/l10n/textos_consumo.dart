import 'package:motor/motor.dart';

import '../core/formato.dart';
import '../features/fuel/domain/consumo_de_moto.dart';
import 'textos.g.dart';

/// Lo usan Inicio y Consumo, que no se importan entre sí.
String textoFalta(Textos t, FaltaParaConsumo falta) => switch (falta) {
  FaltaParaConsumo.primerTanqueLleno => t.faltaPrimerLleno,
  FaltaParaConsumo.otroTanqueLleno => t.faltaOtroLleno,
  FaltaParaConsumo.capacidadDelTanque => t.faltaCapacidad,
  FaltaParaConsumo.ventanaConfiable => t.faltaVentanaConfiable,
};

String textoCalidad(Textos t, Calidad c) => switch (c) {
  Calidad.definitiva => t.calidadDefinitiva,
  Calidad.baja => t.calidadBaja,
  Calidad.estimada => t.calidadEstimada,
  Calidad.invalida => t.calidadInvalida,
};

/// `98,4 km/gal`
String textoRendimiento(Textos t, Rendimiento r) =>
    '${Formato.numero(r.kmPorGalon, decimales: 1)} ${t.kmPorGalon}';

String textoAutonomia(Textos t, Autonomia a) {
  final lleno = '${Formato.numero(a.llenoKm)} km';
  final reserva = a.hastaReservaKm;
  return reserva == null
      ? t.autonomiaValor(lleno)
      : t.autonomiaReserva(lleno, '${Formato.numero(reserva)} km');
}
