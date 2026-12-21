import 'package:motor/motor.dart';

import '../../maintenance/domain/intervencion.dart';
import '../../timeline/domain/registro.dart';
import '../../timeline/domain/ubicar.dart';

/// Margen de aviso cuando el intervalo es largo.
const avisoHabitualM = 200000, avisoHabitualDias = 15;

/// El margen para un intervalo. Con uno corto se queda en su cuarta parte: si
/// no, algo semanal estaría siempre «próximo».
int avisoPara(int intervalo, int habitual) =>
    intervalo ~/ 4 < habitual ? intervalo ~/ 4 : habitual;

int diasDe(Lapso l) =>
    l.cantidad *
    switch (l.unidad) {
      UnidadTiempo.dia => 1,
      UnidadTiempo.semana => 7,
      UnidadTiempo.mes => 30,
      UnidadTiempo.anio => 365,
    };

final class PlanDeMoto {
  const PlanDeMoto({
    required this.id,
    required this.motoId,
    required this.procedimiento,
    required this.regla,
    this.referencia,
    this.base,
  });

  final String id;
  final String motoId;
  final Procedimiento procedimiento;
  final Plan regla;

  /// Página o sección del manual. `null` si el intervalo lo puso el usuario.
  final String? referencia;

  /// La última vez que se hizo antes de usar la app.
  final Realizacion? base;
}

final class BorradorPlan {
  const BorradorPlan({
    this.procedimientoId,
    this.intervaloM,
    this.lapso,
    this.combinacion = Combinacion.primero,
    this.delManual = false,
    this.referencia,
    this.baseFecha,
    this.baseLecturaM,
  });

  final String? procedimientoId;
  final int? intervaloM;
  final Lapso? lapso;
  final Combinacion combinacion;
  final bool delManual;
  final String? referencia;
  final Fecha? baseFecha;

  /// Lo que marcaba el tablero.
  final int? baseLecturaM;
}

enum FaltaEnPlan {
  procedimiento,

  /// Ya hay un plan para lo mismo.
  repetido,
  intervalo,
  referencia,
  baseFutura,
  baseNoCuadra,
}

final class RevisionPlan {
  const RevisionPlan({required this.faltan, this.baseTotalM});
  final Set<FaltaEnPlan> faltan;

  /// [BorradorPlan.baseLecturaM] en distancia real.
  final int? baseTotalM;

  bool get sePuedeGuardar => faltan.isEmpty;
}

RevisionPlan revisarPlan(
  BorradorPlan b, {
  required Fecha hoy,
  required List<Registro> linea,
  required List<Tablero> tableros,

  /// Procedimientos que ya tienen plan en esta moto, sin contar este.
  required Set<String> ocupados,
}) {
  final (total, cuadra) = _baseTotal(b, linea, tableros);
  return RevisionPlan(
    baseTotalM: total,
    faltan: {
      if (b.procedimientoId == null) FaltaEnPlan.procedimiento,
      if (ocupados.contains(b.procedimientoId)) FaltaEnPlan.repetido,
      if ((b.intervaloM ?? 0) <= 0 && (b.lapso?.cantidad ?? 0) <= 0)
        FaltaEnPlan.intervalo,
      if (b.delManual && (b.referencia ?? '').trim().isEmpty)
        FaltaEnPlan.referencia,
      if (b.baseFecha != null && b.baseFecha! > hoy) FaltaEnPlan.baseFutura,
      if (!cuadra) FaltaEnPlan.baseNoCuadra,
    },
  );
}

(int?, bool) _baseTotal(
  BorradorPlan b,
  List<Registro> linea,
  List<Tablero> tableros,
) {
  final lectura = b.baseLecturaM;
  if (lectura == null) return (null, true);
  final int total;
  var cuadra = true;
  if (b.baseFecha case final fecha?) {
    final u = ubicar(
      fecha: fecha,
      lecturaM: lectura,
      linea: linea,
      tableros: tableros,
    );
    total = u.totalM!;
    cuadra = !u.bloqueada;
  } else {
    // Sin fecha se entiende que lo marcaba el tablero de ahora.
    total = Odometro(
      tableros.map((t) => t.tramo),
    ).total(tableros.last.tramo.id, lectura);
    final actual = linea.map((r) => r.totalM).nonNulls.lastOrNull;
    cuadra = actual == null || total <= actual;
  }
  return total < 0 ? (null, false) : (total, cuadra);
}

/// Lo que marcaba el tablero en la base de un plan, para volver a mostrarlo.
int? lecturaDeBase(Realizacion? base, List<Tablero> tableros) {
  final total = base?.totalM;
  if (total == null) return null;
  final odometro = Odometro(tableros.map((t) => t.tramo));
  int lectura(TramoOdometro t) =>
      total - odometro.total(t.id, t.lecturaInicialM) + t.lecturaInicialM;
  if (base!.fecha == null) return lectura(tableros.last.tramo);
  // La que vuelve a dar el mismo total en esa fecha.
  for (final t in tableros.reversed) {
    final u = ubicar(
      fecha: base.fecha!,
      lecturaM: lectura(t.tramo),
      linea: const [],
      tableros: tableros,
    );
    if (u.totalM == total) return u.lecturaM;
  }
  return lectura(tableros.first.tramo);
}

abstract interface class RepositorioPlanes {
  /// Los de todas las motos en uso: los avisos no dependen de cuál esté activa.
  Stream<List<PlanDeMoto>> observar();

  /// Cada vez que se hizo algo, por moto.
  Stream<Map<String, List<Realizacion>>> observarRealizaciones();

  /// Lecturas de cada moto, en orden.
  Stream<Map<String, List<PuntoOdometro>>> observarLecturas();

  Future<String> crear(
    String motoId,
    BorradorPlan borrador,
    RevisionPlan revision,
  );
  Future<Deshacer> editar(
    String id,
    BorradorPlan borrador,
    RevisionPlan revision,
  );
  Future<Deshacer> quitar(String id);
}
