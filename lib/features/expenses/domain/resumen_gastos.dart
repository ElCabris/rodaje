import 'package:motor/motor.dart';

import '../../timeline/domain/registro.dart';

/// Dinero de una moto en un periodo, con las dos miradas separadas.
final class ResumenGastos {
  const ResumenGastos({
    required this.periodo,
    required this.caja,
    required this.causado,
    required this.costoPorKm,
    required this.acumulado,
  });

  final Periodo periodo;

  /// Lo pagado en el periodo.
  final ResumenCostos caja;

  /// Lo que le corresponde, repartidos los pagos que cubren más tiempo.
  final ResumenCostos causado;

  /// Costo operativo causado, en centésimas por km.
  final Resultado<double> costoPorKm;

  /// Todo lo pagado desde el primer registro.
  final int acumulado;
}

ResumenGastos resumirGastos({
  required List<LineaCosto> lineas,
  required List<Registro> linea,
  required Periodo periodo,
}) {
  final puntos = [
    for (final r in linea)
      if (r.totalM != null) PuntoOdometro(r.fecha, r.totalM!),
  ];
  return ResumenGastos(
    periodo: periodo,
    caja: resumirCostos(lineas, periodo, puntos: puntos),
    causado: resumirCostos(
      lineas,
      periodo,
      base: BaseCosto.causado,
      puntos: puntos,
    ),
    costoPorKm: costoPorKm(lineas, puntos, periodo),
    acumulado: lineas.fold(0, (s, l) => s + l.importe),
  );
}
