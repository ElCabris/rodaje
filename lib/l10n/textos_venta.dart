import 'package:motor/motor.dart';

import '../features/report/domain/csv.dart';
import '../features/report/domain/importar.dart';
import '../features/report/domain/valoracion.dart';
import '../features/timeline/domain/registro.dart';
import 'textos.g.dart';
import 'textos_analisis.dart';
import 'textos_documentos.dart';
import 'textos_registro.dart';

String textoFuera(Textos t, FueraDeRango f) => switch (f) {
  FueraDeRango.futuro => t.noCuentaFuturo,
  FueraDeRango.vencido => t.noCuentaVencido,
  FueraDeRango.otroAnio => t.noCuentaOtroAnio,
};

/// `−5 %`, `+3 %`, con el signo menos tipográfico.
String textoPorcentaje(int pct) => pct < 0 ? '−${-pct} %' : '+$pct %';

String textoColumnaCsv(Textos t, ColumnaCsv c) => switch (c) {
  ColumnaCsv.fecha => t.colFecha,
  ColumnaCsv.tipo => t.colTipo,
  ColumnaCsv.odometro => t.colOdometro,
  ColumnaCsv.distanciaTotal => t.colDistanciaTotal,
  ColumnaCsv.titulo => t.colTitulo,
  ColumnaCsv.detalle => t.colDetalle,
  ColumnaCsv.importe => t.colImporte,
  ColumnaCsv.categoria => t.colCategoria,
  ColumnaCsv.grupo => t.colGrupo,
  ColumnaCsv.recurrente => t.colRecurrente,
  ColumnaCsv.llena => t.colLlena,
  ColumnaCsv.litros => t.colLitros,
  ColumnaCsv.galones => t.colGalones,
  ColumnaCsv.precioUnitario => t.colPrecioUnitario,
  ColumnaCsv.unidadPrecio => t.colUnidadPrecio,
  ColumnaCsv.total => t.colTotal,
  ColumnaCsv.nivelDespues => t.colNivelDespues,
  ColumnaCsv.faltoAnterior => t.colFaltoAnterior,
  ColumnaCsv.nota => t.colNota,
  ColumnaCsv.estacion => t.colEstacion,
  ColumnaCsv.documento => t.colDocumento,
  ColumnaCsv.desde => t.colDesde,
  ColumnaCsv.vence => t.colVence,
  ColumnaCsv.entidad => t.colEntidad,
  ColumnaCsv.motivo => t.colMotivo,
  ColumnaCsv.valor => t.colValor,
  ColumnaCsv.estadoMulta => t.colEstado,
  ColumnaCsv.fechaPago => t.colFechaPago,
  ColumnaCsv.numero => t.colNumero,
};

/// Lo que escribe la exportación, para reconocerlo al importar.
TextosCsv textosCsv(Textos t) => TextosCsv(
  encabezados: {for (final c in ColumnaCsv.values) c: textoColumnaCsv(t, c)},
  tipos: {for (final x in TipoRegistro.values) textoTipoRegistro(t, x): x},
  estadosMulta: {for (final e in EstadoMulta.values) textoEstadoMulta(t, e): e},
  multa: t.multa,
  si: t.si,
  no: t.no,
);

/// Pasa a texto lo que la tabla dejó para traducir. Lo demás queda igual.
Object? celdaCsv(Textos t, Object? c) => switch (c) {
  final bool b => b ? t.si : t.no,
  final TipoRegistro x => textoTipoRegistro(t, x),
  final GrupoCosto g => textoGrupo(t, g),
  UnidadVolumen.galon => 'gal',
  UnidadVolumen.litro => 'L',
  final EstadoMulta e => textoEstadoMulta(t, e),
  _ => c,
};
