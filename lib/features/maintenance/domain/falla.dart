import 'package:motor/motor.dart';

import '../../../core/fotos.dart';
import '../../timeline/domain/registro.dart';
import '../../timeline/domain/ubicar.dart';

enum GravedadFalla {
  leve('minor'),
  moderada('moderate'),
  detiene('stops_bike');

  const GravedadFalla(this.codigo);

  /// Valor de `incident_details.severity`.
  final String codigo;
}

/// Parte de la moto donde se nota la falla. No es un diagnóstico.
enum ParteDeMoto {
  motor('engine'),
  combustible('fuel'),
  transmision('drivetrain'),
  frenos('brakes'),
  ruedas('wheels'),
  direccion('steering'),
  electrico('electrical'),
  carroceria('body');

  const ParteDeMoto(this.codigo);

  /// Valor de `incident_details.component_key`.
  final String codigo;
}

final class Falla {
  const Falla({
    required this.id,
    required this.fecha,
    required this.sintoma,
    required this.gravedad,
    this.parte,
    this.reparacionId,
  });

  final String id;
  final Fecha fecha;
  final String sintoma;
  final GravedadFalla gravedad;
  final ParteDeMoto? parte;

  /// El mantenimiento que la arregló. Si se borra, la falla vuelve a quedar
  /// pendiente.
  final String? reparacionId;

  bool get pendiente => reparacionId == null;
}

/// Las que faltan por arreglar, la más grave primero. Entre iguales, la más
/// reciente.
List<Falla> pendientesDe(Iterable<Falla> fallas) =>
    fallas.where((f) => f.pendiente).toList()..sort((a, b) {
      final c = b.gravedad.index.compareTo(a.gravedad.index);
      return c != 0 ? c : b.fecha.compareTo(a.fecha);
    });

final class BorradorFalla {
  const BorradorFalla({
    required this.fecha,
    required this.sintoma,
    this.gravedad = GravedadFalla.moderada,
    this.parte,
    this.lecturaM,
    this.nota,
    this.fotos = const [],
  });

  final Fecha fecha;
  final String sintoma;
  final GravedadFalla gravedad;
  final ParteDeMoto? parte;
  final int? lecturaM;
  final String? nota;
  final List<Foto> fotos;
}

final class RevisionFalla {
  const RevisionFalla({
    required this.faltaSintoma,
    required this.ubicacion,
    required this.hallazgos,
    this.conservaMarca = false,
  });

  final bool faltaSintoma;
  final Ubicacion ubicacion;
  final List<Hallazgo> hallazgos;

  /// Al corregir solo el detalle, la marca «por revisar» queda como estaba.
  final bool conservaMarca;

  bool get sePuedeGuardar => !faltaSintoma && !hallazgos.any((h) => h.bloquea);
  List<Hallazgo> get advertencias => [
    for (final h in hallazgos)
      if (!h.bloquea) h,
  ];
}

RevisionFalla revisarFalla(
  BorradorFalla b, {
  required Fecha hoy,
  required List<Registro> linea,
  required List<Tablero> tableros,
  ({Registro registro, BorradorFalla datos})? actual,
}) {
  final conservaMarca =
      actual != null &&
      b.fecha == actual.datos.fecha &&
      b.lecturaM == actual.datos.lecturaM;
  final ubicacion = ubicar(
    fecha: b.fecha,
    lecturaM: b.lecturaM,
    linea: linea,
    tableros: tableros,
    actual: actual?.registro,
  );
  return RevisionFalla(
    faltaSintoma: b.sintoma.trim().isEmpty,
    ubicacion: ubicacion,
    hallazgos: [
      for (final h in [
        ?validarFecha(b.fecha, hoy: hoy),
        ...ubicacion.hallazgos,
      ])
        if (h.bloquea || !conservaMarca) h,
    ],
    conservaMarca: conservaMarca,
  );
}

abstract interface class RepositorioFallas {
  /// En el orden de la línea de tiempo.
  Stream<List<Falla>> observar(String motoId);

  Future<String> guardar(
    String motoId,
    BorradorFalla borrador,
    RevisionFalla revision,
  );

  Future<BorradorFalla> leer(String id);

  Future<Deshacer> editar(
    String id,
    BorradorFalla borrador,
    RevisionFalla revision,
  );

  /// Enlaza la falla con el mantenimiento que la arregló. Con `null` vuelve a
  /// quedar pendiente.
  Future<Deshacer> resolver(String id, {required String? reparacionId});
}
