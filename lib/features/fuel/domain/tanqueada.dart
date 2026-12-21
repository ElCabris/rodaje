import 'package:motor/motor.dart';

import '../../timeline/domain/registro.dart';

/// Una tanqueada guardada, en el orden de la línea de tiempo.
final class RegistroTanqueada {
  const RegistroTanqueada({
    required this.id,
    required this.fecha,
    required this.ml,
    required this.completa,
    required this.total,
    this.faltaAnterior = false,
    this.unidad = UnidadVolumen.galon,
    this.precioUnitario,
    this.tableroId,
    this.lecturaM,
    this.totalM,
    this.nivelDespuesPct,
    this.estacion,
  });

  final String id;
  final Fecha fecha;
  final int ml;
  final bool completa;

  /// Lo pagado, en centésimas.
  final int total;
  final bool faltaAnterior;

  /// Unidad en que se escribió; el volumen siempre se guarda en ml.
  final UnidadVolumen unidad;
  final int? precioUnitario;
  final String? tableroId;
  final int? lecturaM;
  final int? totalM;
  final int? nivelDespuesPct;
  final String? estacion;
}

/// Lo que el usuario lleva escrito en el formulario.
final class BorradorTanqueada {
  const BorradorTanqueada({
    required this.fecha,
    required this.completa,
    this.lecturaM,
    this.ml,
    this.precioUnitario,
    this.total,
    this.unidad = UnidadVolumen.galon,
    this.faltaAnterior = false,
    this.nivelDespuesPct,
    this.estacion,
    this.nota,
  });

  final Fecha fecha;
  final bool completa;
  final int? lecturaM;
  final int? ml;
  final int? precioUnitario;
  final int? total;
  final UnidadVolumen unidad;
  final bool faltaAnterior;
  final int? nivelDespuesPct;
  final String? estacion;
  final String? nota;
}

/// Resultado de revisar un borrador, antes de guardarlo.
final class RevisionTanqueada {
  const RevisionTanqueada({
    required this.valores,
    required this.ubicacion,
    required this.hallazgos,
  });

  /// `null` mientras falten dos de los tres valores.
  final ValoresTanqueada? valores;
  final Ubicacion ubicacion;
  final List<Hallazgo> hallazgos;

  bool get sePuedeGuardar =>
      valores != null && !hallazgos.any((h) => h.bloquea);
  List<Hallazgo> get advertencias => [
    for (final h in hallazgos)
      if (!h.bloquea) h,
  ];
}

abstract interface class RepositorioCombustible {
  Stream<List<RegistroTanqueada>> observar(String motoId);

  /// Guarda registro, tanqueada y costo en una sola transacción.
  Future<String> guardar(
    String motoId,
    BorradorTanqueada borrador,
    RevisionTanqueada revision,
  );

  /// Borra una tanqueada. Con [seOlvidoElDato], la tanqueada existió pero ya no
  /// se conoce: la siguiente queda marcada y su ventana no dará un consumo
  /// falsamente bueno. Devuelve la que se marcó, para poder deshacerlo.
  Future<String?> borrar(String id, {required bool seOlvidoElDato});

  /// Deshace un borrado y, si la hubo, la marca en la siguiente.
  Future<void> restaurar(String id, {String? desmarcar});
}
