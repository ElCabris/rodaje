import 'package:motor/motor.dart';

import '../../../core/fotos.dart';
import '../../timeline/domain/registro.dart';

enum TipoIntervencion {
  preventivo('preventive'),
  correctivo('corrective'),
  revisionGeneral('general_check');

  const TipoIntervencion(this.codigo);

  /// Valor de `maintenance_details.kind`.
  final String codigo;
}

/// Inspeccionar no es reemplazar: cada acción es un procedimiento distinto y
/// lleva su propia cuenta.
enum Accion {
  inspeccionar('inspect'),
  limpiar('clean'),
  ajustar('adjust'),
  lubricar('lubricate'),
  reemplazar('replace');

  const Accion(this.codigo);
  final String codigo;
}

final class Procedimiento {
  const Procedimiento({
    required this.id,
    required this.nombre,
    required this.accion,
    this.esDeSeguridad = false,
    this.codigo,
    this.aplicaSi,
  });

  final String id;
  final String nombre;
  final Accion accion;

  /// Frenos, llantas, dirección, cadena.
  final bool esDeSeguridad;

  /// La pieza, igual en todas sus acciones: `chain`, `clutch`…
  final String? codigo;

  /// Dato de la ficha que debe cumplirse, como `final_drive=chain`.
  final String? aplicaSi;
}

/// Un procedimiento hecho en una intervención.
final class Trabajo {
  const Trabajo(this.procedimientoId, {this.id, this.hallazgo});
  final String? id;
  final String procedimientoId;

  /// Lo que se encontró, como «pastillas al 30 %».
  final String? hallazgo;
}

/// En qué categoría de gasto cae un repuesto.
enum ClaseRepuesto {
  repuesto('part'),
  lubricante('lubricant'),
  llanta('tire');

  const ClaseRepuesto(this.codigo);
  final String codigo;
}

enum Lado {
  delantero('front'),
  trasero('rear'),
  izquierdo('left'),
  derecho('right');

  const Lado(this.codigo);
  final String codigo;
}

enum UnidadRepuesto {
  unidad('unit'),
  mililitro('ml'),
  gramo('g');

  const UnidadRepuesto(this.codigo);
  final String codigo;
}

final class Repuesto {
  const Repuesto(
    this.nombre, {
    this.id,
    this.clase = ClaseRepuesto.repuesto,
    this.lado,
    this.marca,
    this.referencia,
    this.cantidad = 1,
    this.unidad = UnidadRepuesto.unidad,
    this.importe,
  });

  final String? id;
  final String nombre;
  final ClaseRepuesto clase;
  final Lado? lado;
  final String? marca;
  final String? referencia;
  final double cantidad;
  final UnidadRepuesto unidad;

  /// Lo que costó en total, en centésimas. `null` si no se sabe.
  final int? importe;

  /// Igual para «Bujía», «bujia» y «BUJÍA »: sirve para notar que un repuesto
  /// se cambia demasiado seguido.
  String get clave => nombre
      .toLowerCase()
      .replaceAllMapped(RegExp('[áéíóúüñ]'), (m) => _sinTilde[m[0]]!)
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

const _sinTilde = {
  'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n', //
};

final class BorradorIntervencion {
  const BorradorIntervencion({
    required this.fecha,
    this.tipo = TipoIntervencion.preventivo,
    this.trabajos = const [],
    this.repuestos = const [],
    this.fotos = const [],
    this.manoDeObra,
    this.lecturaM,
    this.taller,
    this.mecanico,
    this.descripcion,
    this.nota,
  });

  final Fecha fecha;
  final TipoIntervencion tipo;
  final List<Trabajo> trabajos;
  final List<Repuesto> repuestos;
  final List<Foto> fotos;

  /// Centésimas.
  final int? manoDeObra;
  final int? lecturaM;
  final String? taller;

  /// Dato personal: no sale en ninguna exportación sin que se pida.
  final String? mecanico;
  final String? descripcion;
  final String? nota;

  List<int> get importes => [
    ?manoDeObra,
    for (final r in repuestos) ?r.importe,
  ];

  /// `null` si no se anotó ningún importe.
  int? get total =>
      importes.isEmpty ? null : importes.fold<int>(0, (s, x) => s + x);

  /// Si los datos que se validan son los mismos.
  bool mismosDatos(BorradorIntervencion o) =>
      fecha == o.fecha && lecturaM == o.lecturaM && total == o.total;
}

enum FaltaEnIntervencion { queSeHizo, nombreDeRepuesto }

final class RevisionIntervencion {
  const RevisionIntervencion({
    required this.faltan,
    required this.ubicacion,
    required this.hallazgos,
    this.conservaMarca = false,
  });

  final Set<FaltaEnIntervencion> faltan;
  final Ubicacion ubicacion;
  final List<Hallazgo> hallazgos;

  /// Al corregir solo el detalle, la marca «por revisar» queda como estaba.
  final bool conservaMarca;

  bool get sePuedeGuardar => faltan.isEmpty && !hallazgos.any((h) => h.bloquea);
  List<Hallazgo> get advertencias => [
    for (final h in hallazgos)
      if (!h.bloquea) h,
  ];
}

abstract interface class RepositorioTaller {
  Stream<List<Procedimiento>> observarProcedimientos();

  /// Añade uno propio. Si ya existe igual, devuelve ese.
  Future<Procedimiento> crearProcedimiento(String nombre, Accion accion);

  /// Trabajos que el usuario pidió mostrar u ocultar en una moto.
  Stream<Map<String, bool>> observarDecisiones(String motoId);

  /// Con [mostrar] nulo vuelve a decidir la ficha.
  Future<void> decidir(
    String motoId,
    String procedimientoId, {
    required bool? mostrar,
  });

  /// Talleres ya usados, para no volver a escribirlos.
  Stream<List<String>> observarTalleres();

  /// Con [arregla], además deja esa falla resuelta por esta intervención.
  Future<String> guardar(
    String motoId,
    BorradorIntervencion borrador,
    RevisionIntervencion revision, {
    String? arregla,
  });

  /// Lo que se anotó en una intervención, para verla o corregirla.
  Future<BorradorIntervencion> leer(String id);

  Future<Deshacer> editar(
    String id,
    BorradorIntervencion borrador,
    RevisionIntervencion revision,
  );
}
