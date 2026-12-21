import 'package:motor/motor.dart';

import '../../timeline/domain/registro.dart';
import 'tanqueada.dart';

/// Consumo de una moto con su muestra y su calidad.
final class ConsumoDeMoto {
  const ConsumoDeMoto({
    required this.ventanas,
    required this.abierta,
    required this.promedio,
    required this.costoPorKm,
    required this.estimada,
    required this.capacidadConocida,
    this.autonomia,
  });

  /// En orden cronológico, incluidas las inválidas: se muestran con su motivo.
  final List<Ventana> ventanas;
  final VentanaAbierta abierta;
  final Resultado<Rendimiento> promedio;
  final Resultado<double> costoPorKm;

  /// Aproximación de la ventana abierta, si se declaró el nivel del tanque.
  final Resultado<Rendimiento> estimada;

  /// `null` si no se conoce la capacidad del tanque.
  final Resultado<Autonomia>? autonomia;

  /// Sin la capacidad no se sabe si una carga alcanza para medir, y ninguna
  /// ventana llega a definitiva.
  final bool capacidadConocida;

  /// Qué falta para tener la primera cifra.
  FaltaParaConsumo? get falta {
    if (promedio.hayCifra) return null;
    if (abierta.desdeId == null) return FaltaParaConsumo.primerTanqueLleno;
    if (ventanas.isEmpty) return FaltaParaConsumo.otroTanqueLleno;
    if (!capacidadConocida && ventanas.any((v) => v.calidad == Calidad.baja)) {
      return FaltaParaConsumo.capacidadDelTanque;
    }
    return FaltaParaConsumo.ventanaConfiable;
  }
}

enum FaltaParaConsumo {
  primerTanqueLleno,
  otroTanqueLleno,
  capacidadDelTanque,
  ventanaConfiable,
}

ConsumoDeMoto analizarConsumo({
  required List<RegistroTanqueada> tanqueadas,
  required List<Tablero> tableros,
  int? capacidadMl,
  int? reservaMl,
}) {
  final entradas = _conSaltos(tanqueadas, tableros);
  final v = calcularVentanas(entradas, capacidadMl: capacidadMl);
  return ConsumoDeMoto(
    ventanas: v.cerradas,
    abierta: v.abierta,
    promedio: rendimientoPromedio(v.cerradas),
    costoPorKm: combustiblePorKm(v.cerradas),
    capacidadConocida: capacidadMl != null,
    estimada: capacidadMl == null
        ? const Resultado.sinCifra(Motivo.ventanaAbierta)
        : estimarVentanaAbierta(entradas, capacidadMl: capacidadMl),
    autonomia: capacidadMl == null
        ? null
        : autonomia(v.cerradas, capacidadMl: capacidadMl, reservaMl: reservaMl),
  );
}

/// Marca en cada tanqueada el salto de odómetro cruzado desde la última cuyo
/// tablero se conoce.
List<Tanqueada> _conSaltos(
  List<RegistroTanqueada> tanqueadas,
  List<Tablero> tableros,
) {
  if (tanqueadas.isEmpty) return const [];
  final odometro = Odometro(tableros.map((t) => t.tramo));
  String? ultimo;
  return [
    for (final t in tanqueadas)
      () {
        final salto = ultimo == null || t.tableroId == null
            ? EstadoSalto.ninguno
            : odometro.saltoEntre(ultimo!, t.tableroId!);
        ultimo = t.tableroId ?? ultimo;
        return Tanqueada(
          id: t.id,
          ml: t.ml,
          completa: t.completa,
          totalM: t.totalM,
          faltaAnterior: t.faltaAnterior,
          salto: salto,
          nivelDespuesPct: t.nivelDespuesPct,
          costo: t.total,
        );
      }(),
  ];
}
