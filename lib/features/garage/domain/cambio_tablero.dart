import 'package:motor/motor.dart';

import '../../timeline/domain/registro.dart';

enum MotivoTablero {
  reemplazo('cluster_replaced'),
  vueltaDelContador('rollover');

  const MotivoTablero(this.codigo);
  final String codigo;
}

/// Lo que el usuario declara al cambiar el tablero.
final class CambioTablero {
  const CambioTablero({
    required this.fecha,
    required this.lecturaFinalM,
    required this.lecturaInicialM,
    this.salto = EstadoSalto.ninguno,
    this.saltoM = 0,
    this.motivo = MotivoTablero.reemplazo,
  });

  final Fecha fecha;

  /// Última lectura del tablero que se retira.
  final int lecturaFinalM;

  /// Primera lectura del nuevo: puede no ser cero si es usado.
  final int lecturaInicialM;

  /// Distancia rodada sin tablero.
  final EstadoSalto salto;
  final int saltoM;
  final MotivoTablero motivo;
}

enum ConflictoTablero {
  /// Ya hay un cambio posterior a esa fecha.
  fechaAnteriorAlTableroActual,

  /// La lectura final es menor que la inicial del mismo tablero.
  finalMenorQueInicial,

  /// Hay registros previos con más kilómetros que la lectura final.
  registrosSuperanLaFinal,

  /// Hay registros posteriores con menos km que la lectura inicial del nuevo.
  registrosMenoresQueLaInicial,

  /// La línea de tiempo resultante retrocede.
  lineaRetrocede,
}

/// Un registro cuya distancia real cambia.
final class RegistroAfectado {
  const RegistroAfectado(this.registro, this.totalDespuesM);
  final Registro registro;
  final int totalDespuesM;
}

/// Efecto de un cambio de tablero, para mostrarlo antes de aplicarlo.
final class PlanCambioTablero {
  const PlanCambioTablero({
    required this.cambio,
    required this.tableroActualId,
    required this.secuencia,
    required this.totalAlInstalarM,
    required this.pasanAlNuevo,
    required this.afectados,
    required this.conflictos,
  });

  final CambioTablero cambio;
  final String tableroActualId;
  final int secuencia;

  /// Distancia real de la moto al montar el tablero nuevo.
  final int totalAlInstalarM;

  /// Registros ya guardados que en realidad se leyeron en el tablero nuevo.
  final List<Registro> pasanAlNuevo;
  final List<RegistroAfectado> afectados;

  /// Con los registros que chocan. Vacío si se puede aplicar.
  final Map<ConflictoTablero, List<Registro>> conflictos;

  bool get aplicable => conflictos.isEmpty;
}

/// Calcula el efecto de [cambio] sin modificar nada.
///
/// Sirve también si el cambio se anota meses después: los registros posteriores
/// pasan al tablero nuevo.
PlanCambioTablero planearCambioDeTablero({
  required CambioTablero cambio,
  required List<Registro> linea,
  required List<Tablero> tableros,
}) {
  final actual = tableros.last;
  final tramo = actual.tramo;
  final conflictos = <ConflictoTablero, List<Registro>>{};
  if (cambio.fecha < actual.desde) {
    conflictos[ConflictoTablero.fechaAnteriorAlTableroActual] = const [];
  }
  if (cambio.lecturaFinalM < tramo.lecturaInicialM) {
    conflictos[ConflictoTablero.finalMenorQueInicial] = const [];
  }

  final delActual = linea.where((r) => r.tableroId == tramo.id).toList();
  bool pasa(Registro r) =>
      r.fecha > cambio.fecha ||
      (r.fecha == cambio.fecha && r.lecturaM! > cambio.lecturaFinalM);
  final pasan = delActual.where(pasa).toList();

  void anotar(ConflictoTablero c, Iterable<Registro> r) {
    if (r.isNotEmpty) conflictos[c] = r.toList();
  }

  anotar(
    ConflictoTablero.registrosSuperanLaFinal,
    delActual.where((r) => !pasa(r) && r.lecturaM! > cambio.lecturaFinalM),
  );
  anotar(
    ConflictoTablero.registrosMenoresQueLaInicial,
    pasan.where((r) => r.lecturaM! < cambio.lecturaInicialM),
  );

  const nuevoId = '(nuevo)';
  final finSeguro = cambio.lecturaFinalM < tramo.lecturaInicialM
      ? tramo.lecturaInicialM
      : cambio.lecturaFinalM;
  final odometro = Odometro([
    for (final t in tableros.take(tableros.length - 1)) t.tramo,
    TramoOdometro(
      id: tramo.id,
      seq: tramo.seq,
      lecturaInicialM: tramo.lecturaInicialM,
      lecturaFinalM: finSeguro,
      aperturaM: tramo.aperturaM,
      saltoM: tramo.saltoM,
      estadoSalto: tramo.estadoSalto,
    ),
    TramoOdometro(
      id: nuevoId,
      seq: tramo.seq + 1,
      lecturaInicialM: cambio.lecturaInicialM,
      saltoM: cambio.saltoM,
      estadoSalto: cambio.salto,
    ),
  ]);

  final idsQuePasan = {for (final r in pasan) r.id};
  final afectados = <RegistroAfectado>[];
  final retroceden = <Registro>[];
  int? previo;
  for (final r in linea.where((r) => r.lecturaM != null)) {
    final total = odometro.total(
      idsQuePasan.contains(r.id) ? nuevoId : r.tableroId!,
      r.lecturaM!,
    );
    if (total != r.totalM) afectados.add(RegistroAfectado(r, total));
    if (previo != null && total < previo) retroceden.add(r);
    previo = total;
  }
  if (conflictos.isEmpty) anotar(ConflictoTablero.lineaRetrocede, retroceden);

  return PlanCambioTablero(
    cambio: cambio,
    tableroActualId: tramo.id,
    secuencia: tramo.seq + 1,
    totalAlInstalarM: odometro.total(nuevoId, cambio.lecturaInicialM),
    pasanAlNuevo: pasan,
    afectados: afectados,
    conflictos: conflictos,
  );
}
