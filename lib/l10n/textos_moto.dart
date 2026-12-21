import '../features/garage/domain/moto.dart';
import 'textos.g.dart';

String textoTransmision(Textos t, Transmision x) => switch (x) {
  Transmision.cadena => t.transmisionCadena,
  Transmision.correa => t.transmisionCorrea,
  Transmision.cardan => t.transmisionCardan,
  Transmision.automatica => t.transmisionAutomatica,
  Transmision.otra => t.transmisionOtra,
};

String textoAlimentacion(Textos t, Alimentacion x) => switch (x) {
  Alimentacion.carburador => t.alimentacionCarburador,
  Alimentacion.inyeccion => t.alimentacionInyeccion,
  Alimentacion.electrica => t.alimentacionElectrica,
  Alimentacion.otra => t.alimentacionOtra,
};
