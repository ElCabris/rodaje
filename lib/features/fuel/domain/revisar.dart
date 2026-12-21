import 'package:motor/motor.dart';

import '../../timeline/domain/registro.dart';
import '../../timeline/domain/ubicar.dart';
import 'tanqueada.dart';

/// Completa el valor que falta y valida contra el tanque, los precios propios y
/// la línea de tiempo. Para corregir una ya guardada se pasa en [actual] con los
/// datos que tenía.
RevisionTanqueada revisarTanqueada(
  BorradorTanqueada b, {
  required Fecha hoy,
  required List<Registro> linea,
  required List<Tablero> tableros,
  required List<RegistroTanqueada> previas,
  int? capacidadMl,
  ({Registro registro, BorradorTanqueada datos})? actual,
}) {
  final conservaMarca = actual != null && b.mismosDatos(actual.datos);
  if (actual != null) {
    previas = [...previas.where((t) => t.id != actual.registro.id)];
  }
  final valores = completarTanqueada(
    ml: b.ml,
    precioUnitario: b.precioUnitario,
    total: b.total,
    unidad: b.unidad,
  );
  final ubicacion = ubicar(
    fecha: b.fecha,
    lecturaM: b.lecturaM,
    linea: linea,
    tableros: tableros,
    esTanqueadaCompleta: b.completa,
    actual: actual?.registro,
  );
  final repetida = validarDuplicado(
    (
      tipo: TipoRegistro.tanqueada.codigo,
      fecha: b.fecha,
      total: valores?.total,
      lecturaM: b.lecturaM,
    ),
    previas.map(
      (t) => (
        tipo: TipoRegistro.tanqueada.codigo,
        fecha: t.fecha,
        total: t.total,
        lecturaM: t.lecturaM,
      ),
    ),
  );
  final hallazgos = [
    ?validarFecha(b.fecha, hoy: hoy),
    ...ubicacion.hallazgos,
    if (valores != null)
      ...validarTanqueada(
        ml: valores.ml,
        total: valores.total,
        precioUnitario: valores.precioUnitario,
        unidad: b.unidad,
        capacidadMl: capacidadMl,
        preciosPrevios: [
          for (final t in previas)
            if (t.unidad == b.unidad) ?t.precioUnitario,
        ],
      ),
    ?repetida,
  ];
  return RevisionTanqueada(
    valores: valores,
    ubicacion: ubicacion,
    hallazgos: [
      for (final h in hallazgos)
        if (h.bloquea || !conservaMarca) h,
    ],
    conservaMarca: conservaMarca,
  );
}
