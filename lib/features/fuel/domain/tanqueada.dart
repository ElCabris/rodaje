import 'package:motor/motor.dart';

import '../../../core/fotos.dart';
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
    this.calculado,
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

  /// El valor que no escribió el usuario, sino la app.
  final CampoTanqueada? calculado;
}

/// Lo que se escribió para guardar [t], sin el valor que calculó la app.
BorradorTanqueada borradorDe(
  RegistroTanqueada t, {
  String? nota,
  List<Foto> fotos = const [],
}) {
  final calculado = t.calculado ?? CampoTanqueada.precio;
  return BorradorTanqueada(
    fecha: t.fecha,
    completa: t.completa,
    lecturaM: t.lecturaM,
    ml: calculado == CampoTanqueada.cantidad ? null : t.ml,
    precioUnitario: calculado == CampoTanqueada.precio
        ? null
        : t.precioUnitario,
    total: calculado == CampoTanqueada.total ? null : t.total,
    unidad: t.unidad,
    faltaAnterior: t.faltaAnterior,
    nivelDespuesPct: t.nivelDespuesPct,
    estacion: t.estacion,
    nota: nota,
    fotos: fotos,
  );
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
    this.fotos = const [],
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
  final List<Foto> fotos;

  /// Si los datos que se validan son los mismos. La nota, la estación o las
  /// fotos no cuentan.
  bool mismosDatos(BorradorTanqueada o) =>
      fecha == o.fecha &&
      completa == o.completa &&
      lecturaM == o.lecturaM &&
      ml == o.ml &&
      precioUnitario == o.precioUnitario &&
      total == o.total &&
      unidad == o.unidad;
}

/// Resultado de revisar un borrador, antes de guardarlo.
final class RevisionTanqueada {
  const RevisionTanqueada({
    required this.valores,
    required this.ubicacion,
    required this.hallazgos,
    this.conservaMarca = false,
  });

  /// `null` mientras falten dos de los tres valores.
  final ValoresTanqueada? valores;
  final Ubicacion ubicacion;
  final List<Hallazgo> hallazgos;

  /// Al corregir solo la nota o la estación, lo ya confirmado no se pregunta
  /// otra vez y la marca «por revisar» queda como estaba.
  final bool conservaMarca;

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
  /// Con [id] se usa ese y no uno nuevo: la importación los elige antes, para
  /// validar cada fila contra las anteriores tal como quedarán.
  Future<String> guardar(
    String motoId,
    BorradorTanqueada borrador,
    RevisionTanqueada revision, {
    String? id,
  });

  /// Corrige una tanqueada guardada. Los tanques vecinos se recalculan al leer.
  Future<Deshacer> editar(
    String id,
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
