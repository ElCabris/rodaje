import 'package:motor/motor.dart';

import '../../../core/fotos.dart';

enum TipoRegistro {
  tanqueada('fuel'),
  mantenimiento('maintenance'),
  aditivo('additive'),
  lavada('wash'),
  gasto('expense'),
  falla('incident'),
  lectura('reading');

  const TipoRegistro(this.codigo);

  /// Valor de `entries.kind`.
  final String codigo;

  static TipoRegistro deCodigo(String codigo) =>
      values.firstWhere((t) => t.codigo == codigo);
}

/// Un renglón de la bitácora, común a todos los tipos.
final class Registro {
  const Registro({
    required this.id,
    required this.tipo,
    required this.fecha,
    required this.orden,
    this.tableroId,
    this.lecturaM,
    this.totalM,
    this.titulo,
    this.detalle,
    this.nota,
    this.importe,
    this.porRevisar = const [],
  });

  final String id;
  final TipoRegistro tipo;
  final Fecha fecha;

  /// Posición dentro del día.
  final int orden;
  final String? tableroId;

  /// Lo que marcaba el tablero.
  final int? lecturaM;

  /// Distancia real acumulada; se deriva de la lectura y sus tableros.
  final int? totalM;

  /// Lo que escribió el usuario.
  final String? titulo;

  /// Categoría, tipo de lavado, producto, trabajos o síntoma.
  final String? detalle;
  final String? nota;

  /// Centésimas; `null` si el registro no lleva dinero.
  final int? importe;

  /// Advertencias que se confirmaron al guardar y siguen sin revisar.
  final List<Codigo> porRevisar;
}

extension Lecturas on Iterable<Registro> {
  /// La distancia real en cada fecha con odómetro.
  List<PuntoOdometro> get puntos => [
    for (final r in this)
      if (r.totalM case final total?) PuntoOdometro(r.fecha, total),
  ];
}

/// Deshace un cambio recién hecho.
typedef Deshacer = Future<void> Function();

/// Un tablero y la fecha en que se instaló.
final class Tablero {
  const Tablero(this.tramo, this.desde);
  final TramoOdometro tramo;
  final Fecha desde;
}

abstract interface class RepositorioBitacora {
  /// Registros vigentes en el orden de la línea de tiempo.
  Stream<List<Registro>> observar(String motoId);

  /// Las de cualquier registro, sin importar su tipo.
  Future<List<Foto>> fotos(String registroId);

  /// Borrado lógico: [restaurar] lo deshace.
  Future<void> borrar(String registroId, {String? motivo});
  Future<void> restaurar(String registroId);

  /// Anota solo el odómetro.
  /// Con [id] se usa ese y no uno nuevo: la importación los elige antes, para
  /// validar cada fila contra las anteriores tal como quedarán.
  Future<String> guardarLectura({
    required String motoId,
    required Fecha fecha,
    required Ubicacion ubicacion,
    String? id,
  });

  /// Corrige una lectura. Todo lo que depende de ella se recalcula al leer.
  Future<Deshacer> editarLectura(
    String registroId, {
    required Fecha fecha,
    required Ubicacion ubicacion,
  });

  /// Quita la marca «por revisar» sin cambiar el dato.
  Future<Deshacer> marcarRevisado(String registroId);
}

/// Dónde queda un registro nuevo y qué se encontró al ponerlo ahí.
final class Ubicacion {
  const Ubicacion({
    required this.orden,
    this.tableroId,
    this.lecturaM,
    this.totalM,
    this.anteriorTotalM,
    this.renumerar = const {},
    this.hallazgos = const [],
  });

  final int orden;
  final String? tableroId;
  final int? lecturaM;
  final int? totalM;

  /// Total del registro anterior con odómetro, para mostrar «+195 km».
  final int? anteriorTotalM;

  /// Registros del mismo día cuyo orden cambia para hacer sitio.
  final Map<String, int> renumerar;
  final List<Hallazgo> hallazgos;

  bool get bloqueada => hallazgos.any((h) => h.bloquea);
}
