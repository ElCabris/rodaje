import 'package:motor/motor.dart';

import '../core/formato.dart';
import 'textos.g.dart';

String textoEstadoVigencia(Textos t, EstadoVigencia e) => switch (e) {
  EstadoVigencia.vigente => t.docVigente,
  EstadoVigencia.proximo => t.docPorVencer,
  EstadoVigencia.vencido => t.docVencido,
  EstadoVigencia.sinBase => t.docSinRegistrar,
};

/// «Vence en 30 días», «Venció hace 3 días · el nuevo empieza el…».
String textoVigencia(Textos t, Vigencia v) {
  final dias = v.diasRestantes;
  return switch (v.estado) {
    EstadoVigencia.sinBase => t.docSinRegistrar,
    EstadoVigencia.vencido => [
      if (dias != null) t.docVencioHace(-dias) else t.docSinCobertura,
      if (v.empieza case final f?) t.docEmpieza(Formato.fecha(f)),
    ].join(' · '),
    _ =>
      '${t.docVenceEnDias(dias!)} · ${t.docCubreHasta(Formato.fecha(v.vence!))}',
  };
}

/// «SOAT: vigente · vence en 227 días», en una línea.
String textoLineaDocumento(Textos t, String nombre, Vigencia v) =>
    t.docLinea(nombre, switch (v.estado) {
      EstadoVigencia.sinBase => t.docSinRegistrar.toLowerCase(),
      EstadoVigencia.vencido => textoVigencia(t, v),
      _ => t.docVenceEnDias(v.diasRestantes!),
    });

/// «Sin multas registradas» o «2 pendientes por $ 815.775».
String textoMultas(Textos t, ResumenMultas r) {
  if (r.sinMultas) return t.multaSinRegistradas;
  if (!r.hayPendientes) {
    return [
      t.multaSinPendientes,
      if (r.impugnadas > 0) t.multaImpugnadas(r.impugnadas),
    ].join(' · ');
  }
  return [
    t.multaPendientes(r.pendientes, Formato.dinero(r.totalPendiente)),
    if (r.pendientesSinValor > 0) t.multaSinValor(r.pendientesSinValor),
    if (r.impugnadas > 0) t.multaImpugnadas(r.impugnadas),
  ].join(' · ');
}

String textoEstadoMulta(Textos t, EstadoMulta e) => switch (e) {
  EstadoMulta.pendiente => t.multaPendiente,
  EstadoMulta.pagada => t.multaPagada,
  EstadoMulta.impugnada => t.multaImpugnada,
  EstadoMulta.anulada => t.multaAnulada,
};
