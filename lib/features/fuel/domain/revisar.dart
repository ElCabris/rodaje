import 'package:motor/motor.dart';

import '../../timeline/domain/registro.dart';
import '../../timeline/domain/ubicar.dart';
import 'tanqueada.dart';

/// Completa el valor que falta y valida contra el tanque, los precios propios y
/// la línea de tiempo.
RevisionTanqueada revisarTanqueada(
  BorradorTanqueada b, {
  required Fecha hoy,
  required List<Registro> linea,
  required List<Tablero> tableros,
  required List<RegistroTanqueada> previas,
  int? capacidadMl,
}) {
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
  return RevisionTanqueada(
    valores: valores,
    ubicacion: ubicacion,
    hallazgos: [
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
    ],
  );
}
