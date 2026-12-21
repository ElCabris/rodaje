import '../features/fuel/domain/consumo_de_moto.dart';
import 'textos.g.dart';

/// Lo usan Inicio y Consumo, que no se importan entre sí.
String textoFalta(Textos t, FaltaParaConsumo falta) => switch (falta) {
  FaltaParaConsumo.primerTanqueLleno => t.faltaPrimerLleno,
  FaltaParaConsumo.otroTanqueLleno => t.faltaOtroLleno,
  FaltaParaConsumo.capacidadDelTanque => t.faltaCapacidad,
  FaltaParaConsumo.ventanaConfiable => t.faltaVentanaConfiable,
};
