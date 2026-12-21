import 'package:motor/motor.dart';

import '../../timeline/domain/registro.dart';
import '../../timeline/domain/ubicar.dart';
import 'gasto.dart';

RevisionGasto revisarGasto(
  BorradorGasto b, {
  required Fecha hoy,
  required List<Registro> linea,
  required List<Tablero> tableros,
}) {
  final ubicacion = ubicar(
    fecha: b.fecha,
    lecturaM: b.lecturaM,
    linea: linea,
    tableros: tableros,
  );
  final importe = b.importeConSigno;
  Huella huella(TipoRegistro t, Fecha f, int? total) =>
      // El odómetro no delata un duplicado: en una parada se pagan varias cosas.
      (tipo: t.codigo, fecha: f, total: total, lecturaM: null);
  return RevisionGasto(
    faltan: {
      if (importe == null) FaltaEnGasto.importe,
      ...switch (b.detalle) {
        GastoGeneral(:final categoria)
            when categoria.isEmpty ||
                categoriasReservadas.contains(categoria) =>
          {FaltaEnGasto.categoria},
        Lavada(:final tipoLavado) when tipoLavado.trim().isEmpty => {
          FaltaEnGasto.tipoDeLavado,
        },
        Aditivo(:final producto) when producto.trim().isEmpty => {
          FaltaEnGasto.producto,
        },
        _ => const {},
      },
    },
    ubicacion: ubicacion,
    hallazgos: [
      ?validarFecha(b.fecha, hoy: hoy),
      ...ubicacion.hallazgos,
      if (importe != null) ?validarImporte(importe, esReembolso: b.esReembolso),
      ?validarDuplicado(
        huella(b.detalle.tipo, b.fecha, importe),
        linea.map((r) => huella(r.tipo, r.fecha, r.importe)),
      ),
    ],
  );
}
