import 'package:motor/motor.dart';

import '../../../core/fotos.dart';
import '../../timeline/domain/registro.dart';

final class CategoriaGasto {
  const CategoriaGasto(this.codigo, this.nombre, this.grupo);
  final String codigo;
  final String nombre;
  final GrupoCosto grupo;
}

/// Qué se está anotando. Cada tipo tiene su propio detalle, pero el dinero va
/// siempre al mismo sitio.
sealed class DetalleGasto {
  const DetalleGasto();
  TipoRegistro get tipo;
}

final class GastoGeneral extends DetalleGasto {
  const GastoGeneral(this.categoria);

  /// Código de la categoría. No puede ser una de [categoriasReservadas].
  final String categoria;
  @override
  TipoRegistro get tipo => TipoRegistro.gasto;
}

final class Lavada extends DetalleGasto {
  const Lavada(this.tipoLavado);
  final String tipoLavado;
  @override
  TipoRegistro get tipo => TipoRegistro.lavada;
}

enum AplicadoA {
  combustible('fuel'),
  aceite('oil'),
  refrigerante('coolant'),
  otro('other');

  const AplicadoA(this.codigo);
  final String codigo;
}

final class Aditivo extends DetalleGasto {
  const Aditivo(this.producto, this.aplicadoA, {this.cantidadMl});
  final String producto;
  final AplicadoA aplicadoA;
  final int? cantidadMl;
  @override
  TipoRegistro get tipo => TipoRegistro.aditivo;
}

/// Tienen su propio formulario. Ofrecerlas como gasto suelto invitaría a
/// anotar dos veces la misma tanqueada.
const categoriasReservadas = {'fuel', 'wash', 'additive'};

final class BorradorGasto {
  const BorradorGasto({
    required this.fecha,
    required this.detalle,
    this.importe,
    this.lecturaM,
    this.esReembolso = false,
    this.recurrente = true,
    this.cubre,
    this.descripcion,
    this.nota,
    this.fotos = const [],
  });

  final Fecha fecha;
  final DetalleGasto detalle;

  /// Centésimas, siempre positivo; [esReembolso] decide el signo.
  final int? importe;
  final int? lecturaM;
  final bool esReembolso;
  final bool recurrente;

  /// Periodo que cubre el pago, como el año de un SOAT.
  final Periodo? cubre;
  final String? descripcion;
  final String? nota;
  final List<Foto> fotos;

  int? get importeConSigno =>
      esReembolso && importe != null ? -importe! : importe;

  /// Si los datos que se validan son los mismos. La nota y las fotos no
  /// cuentan.
  bool mismosDatos(BorradorGasto o) =>
      fecha == o.fecha &&
      lecturaM == o.lecturaM &&
      importeConSigno == o.importeConSigno;
}

enum FaltaEnGasto { importe, tipoDeLavado, producto, categoria }

final class RevisionGasto {
  const RevisionGasto({
    required this.faltan,
    required this.ubicacion,
    required this.hallazgos,
    this.conservaMarca = false,
  });
  final Set<FaltaEnGasto> faltan;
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

abstract interface class RepositorioGastos {
  /// Todas, también las [categoriasReservadas].
  Stream<List<CategoriaGasto>> observarCategorias();

  /// Todo el dinero de la moto, incluidas las tanqueadas.
  Stream<List<LineaCosto>> observarLineas(String motoId);

  /// Con [id] se usa ese y no uno nuevo: la importación los elige antes, para
  /// validar cada fila contra las anteriores tal como quedarán.
  Future<String> guardar(
    String motoId,
    BorradorGasto borrador,
    RevisionGasto revision, {
    String? id,
  });

  /// Lo que se escribió en un gasto guardado, para corregirlo.
  Future<BorradorGasto> leer(String id);

  /// Corrige un gasto sin cambiar su tipo.
  Future<Deshacer> editar(
    String id,
    BorradorGasto borrador,
    RevisionGasto revision,
  );
}
