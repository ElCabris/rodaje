import 'package:motor/motor.dart';

import '../../timeline/domain/registro.dart';
import '../../timeline/domain/ubicar.dart';
import 'intervencion.dart';

RevisionIntervencion revisarIntervencion(
  BorradorIntervencion b, {
  required Fecha hoy,
  required List<Registro> linea,
  required List<Tablero> tableros,
  ({Registro registro, BorradorIntervencion datos})? actual,
}) {
  final conservaMarca = actual != null && b.mismosDatos(actual.datos);
  final ubicacion = ubicar(
    fecha: b.fecha,
    lecturaM: b.lecturaM,
    linea: linea,
    tableros: tableros,
    actual: actual?.registro,
  );
  Huella huella(TipoRegistro t, Fecha f, int? total) =>
      (tipo: t.codigo, fecha: f, total: total, lecturaM: null);
  final hallazgos = [
    ?validarFecha(b.fecha, hoy: hoy),
    ...ubicacion.hallazgos,
    ?b.importes.map(validarImporte).nonNulls.firstOrNull,
    ?validarDuplicado(
      huella(TipoRegistro.mantenimiento, b.fecha, b.total),
      linea
          .where((r) => r.id != actual?.registro.id)
          .map((r) => huella(r.tipo, r.fecha, r.importe)),
    ),
  ];
  return RevisionIntervencion(
    faltan: {
      if (b.trabajos.isEmpty &&
          b.repuestos.isEmpty &&
          (b.descripcion ?? '').trim().isEmpty)
        FaltaEnIntervencion.queSeHizo,
      if (b.repuestos.any((r) => r.clave.isEmpty))
        FaltaEnIntervencion.nombreDeRepuesto,
    },
    ubicacion: ubicacion,
    hallazgos: [
      for (final h in hallazgos)
        if (h.bloquea || !conservaMarca) h,
    ],
    conservaMarca: conservaMarca,
  );
}
