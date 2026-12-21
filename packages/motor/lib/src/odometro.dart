import 'dart:math' as math;

import 'fecha.dart';
import 'resultado.dart';

/// Distancia rodada sin tablero entre un tramo y el anterior.
enum EstadoSalto { ninguno, estimado, desconocido }

/// Un tablero físico, o una vuelta del contador.
final class TramoOdometro {
  const TramoOdometro({
    required this.id,
    required this.seq,
    required this.lecturaInicialM,
    this.lecturaFinalM,
    this.aperturaM,
    this.saltoM = 0,
    this.estadoSalto = EstadoSalto.ninguno,
  });

  final String id;
  final int seq;
  final int lecturaInicialM;

  /// `null` mientras el tablero siga instalado.
  final int? lecturaFinalM;

  /// Distancia real al empezar. Solo en el primer tramo.
  final int? aperturaM;

  /// Distancia rodada sin tablero **antes** de este tramo.
  final int saltoM;
  final EstadoSalto estadoSalto;
}

/// Convierte lecturas del tablero en distancia real acumulada.
final class Odometro {
  Odometro(Iterable<TramoOdometro> tramos)
    : _tramos = [...tramos]..sort((a, b) => a.seq.compareTo(b.seq)) {
    if (_tramos.isEmpty) throw ArgumentError('Se necesita al menos un tramo');
    var base = 0;
    TramoOdometro? previo;
    for (final t in _tramos) {
      if (previo == null) {
        if (t.aperturaM == null) {
          throw ArgumentError('El primer tramo necesita su apertura');
        }
        base = t.aperturaM!;
      } else {
        final fin = previo.lecturaFinalM;
        if (fin == null) {
          throw ArgumentError('El tramo ${previo.id} sigue abierto');
        }
        if (previo.seq == t.seq) {
          throw ArgumentError('Tramo repetido: ${t.seq}');
        }
        base += fin - previo.lecturaInicialM;
      }
      base += t.saltoM;
      _base[t.id] = base;
      _porId[t.id] = t;
      previo = t;
    }
  }

  final List<TramoOdometro> _tramos;
  final _base = <String, int>{};
  final _porId = <String, TramoOdometro>{};

  /// Distancia real que corresponde a una lectura del tablero [tramoId].
  int total(String tramoId, int lecturaM) {
    final tramo = _porId[tramoId];
    if (tramo == null) throw ArgumentError('Tramo desconocido: $tramoId');
    return _base[tramoId]! + lecturaM - tramo.lecturaInicialM;
  }

  /// Peor salto que se cruza al pasar de un tramo a otro posterior.
  EstadoSalto saltoEntre(String desdeId, String hastaId) {
    final desde = _porId[desdeId]!.seq, hasta = _porId[hastaId]!.seq;
    return _tramos
        .where((t) => t.seq > desde && t.seq <= hasta)
        .map((t) => t.estadoSalto)
        .fold(
          EstadoSalto.ninguno,
          (peor, s) => s.index > peor.index ? s : peor,
        );
  }
}

/// Distancia real conocida en una fecha.
final class PuntoOdometro {
  const PuntoOdometro(this.fecha, this.totalM);
  final Fecha fecha;
  final int totalM;
}

/// Total al comenzar [fecha], por interpolación lineal. `null` si queda fuera
/// de las lecturas: no se extrapola. [puntos] debe venir en orden de bitácora.
double? interpolarTotal(List<PuntoOdometro> puntos, Fecha fecha) {
  if (puntos.length == 1 && puntos.single.fecha == fecha) {
    return puntos.single.totalM.toDouble();
  }
  for (var i = 0; i + 1 < puntos.length; i++) {
    final a = puntos[i], b = puntos[i + 1];
    if (a.fecha <= fecha && fecha <= b.fecha) {
      final dias = a.fecha.diasHasta(b.fecha);
      if (dias == 0) return a.totalM.toDouble();
      return a.totalM + (b.totalM - a.totalM) * a.fecha.diasHasta(fecha) / dias;
    }
  }
  return null;
}

/// Metros recorridos en [periodo]. Si las lecturas no lo cubren entero, se
/// recorta y [Resultado.periodo] indica lo que de verdad se midió.
Resultado<double> distanciaEnPeriodo(
  List<PuntoOdometro> puntos,
  Periodo periodo,
) {
  if (puntos.length < 2) {
    return Resultado.sinCifra(Motivo.sinLecturas, n: puntos.length);
  }
  final primero = puntos.first, ultimo = puntos.last;
  // El recorrido del último día leído pertenece a ese día, así que la cobertura
  // termina al empezar el siguiente.
  final finCobertura = ultimo.fecha.masDias(1);
  final desde = periodo.desde > primero.fecha ? periodo.desde : primero.fecha;
  final hasta = periodo.hasta < finCobertura ? periodo.hasta : finCobertura;
  if (desde >= hasta) return const Resultado.sinCifra(Motivo.sinLecturas);

  final inicio = desde == primero.fecha
      ? primero.totalM.toDouble()
      : interpolarTotal(puntos, desde)!;
  final fin = hasta > ultimo.fecha
      ? ultimo.totalM.toDouble()
      : interpolarTotal(puntos, hasta)!;

  final completo = desde == periodo.desde && hasta == periodo.hasta;
  final exacto =
      puntos.any((p) => p.fecha == desde) &&
      (hasta > ultimo.fecha || puntos.any((p) => p.fecha == hasta));
  return Resultado(
    math.max(0, fin - inicio),
    calidad: completo && exacto ? Calidad.definitiva : Calidad.estimada,
    n: puntos.where((p) => p.fecha >= desde && p.fecha <= hasta).length,
    periodo: Periodo(desde, hasta),
  );
}

/// Metros por día en los últimos 60 días, con al menos 14 días cubiertos.
Resultado<double> ritmoDiario(
  List<PuntoOdometro> puntos,
  Fecha hoy, {
  int ventanaDias = 60,
  int minimoDias = 14,
}) {
  final inicio = hoy.masDias(-ventanaDias);
  final recientes = [
    for (final p in puntos)
      if (p.fecha >= inicio && p.fecha <= hoy) p,
  ];
  if (recientes.length < 2) {
    return Resultado.sinCifra(Motivo.sinLecturas, n: recientes.length);
  }
  final dias = recientes.first.fecha.diasHasta(recientes.last.fecha);
  if (dias < minimoDias) {
    return Resultado.sinCifra(Motivo.muestraInsuficiente, n: recientes.length);
  }
  return Resultado(
    (recientes.last.totalM - recientes.first.totalM) / dias,
    calidad: Calidad.estimada,
    n: recientes.length,
    periodo: Periodo(recientes.first.fecha, recientes.last.fecha),
  );
}
