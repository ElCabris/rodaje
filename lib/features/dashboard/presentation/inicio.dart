import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../avisos.dart';
import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_documentos.dart';
import '../../../l10n/textos_consumo.dart';
import '../../../l10n/textos_planes.dart';
import '../../../l10n/textos_taller.dart';
import '../../../rutas.dart';
import '../../../l10n/textos_alertas.dart';
import '../../analysis/domain/alertas.dart';
import '../../expenses/domain/resumen_gastos.dart';
import '../../fuel/domain/consumo_de_moto.dart';
import '../../maintenance/domain/falla.dart';
import '../../planner/domain/agenda.dart';

/// Resumen de la moto. Solo compone lo que calculan las demás partes.
class Inicio extends ConsumerWidget {
  const Inicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final linea = ref.watch(lineaProvider).value;
    final consumo = ref.watch(consumoProvider);
    final gastos = ref.watch(resumenDelMesProvider);
    if (linea == null || consumo == null || gastos == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final hoy = ref.watch(hoyProvider)();
    final ultimo = linea.where((r) => r.totalM != null).lastOrNull;
    final sinTanqueadas = ref.watch(tanqueadasProvider).value?.isEmpty ?? true;
    final respaldo = ref.watch(ajustesDeAvisosProvider).value?.respaldo;
    final marcados = linea.where((r) => r.porRevisar.isNotEmpty).length;
    final fallas = pendientesDe(ref.watch(fallasProvider).value ?? const []);
    final documentos = _documentos(context, ref, t);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (ultimo != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.distanciaReal,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Text(
                  Formato.km(ultimo.totalM!),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(switch (ultimo.fecha.diasHasta(hoy)) {
                  <= 0 => t.actualizadoHoy,
                  final dias => t.actualizadoHace(dias),
                }),
              ],
            ),
          ),
        if (respaldo != null && respaldo.atrasado(hoy))
          Card(
            child: ListTile(
              leading: const Icon(Icons.save_outlined),
              title: Text(t.avisoRespaldo),
              subtitle: Text(
                respaldo.ultimo == null
                    ? t.sinRespaldo
                    : t.respaldoHace(respaldo.ultimo!.diasHasta(hoy)),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Rutas.respaldo),
            ),
          ),
        if (marcados > 0)
          Card(
            child: ListTile(
              leading: const Icon(Icons.warning_amber),
              title: Text(t.porRevisarN(marcados)),
              subtitle: Text(t.porRevisarDetalle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(Rutas.historial),
            ),
          ),
        if (fallas.isNotEmpty)
          Card(
            child: ListTile(
              leading: const Icon(Icons.report_outlined),
              title: Text(t.fallasPendientes(fallas.length)),
              subtitle: Text(fallas.first.sintoma),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(Rutas.historial),
            ),
          ),
        ?_alertas(ref, t),
        _mantenimiento(context, ref, t),
        if (documentos?.urgente ?? false) documentos!.tarjeta,
        if (sinTanqueadas)
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_gas_station_outlined),
              title: Text(t.primeraTanqueada),
              subtitle: Text(t.primeraTanqueadaDetalle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Rutas.tanqueada),
            ),
          )
        else
          _consumo(context, t, consumo),
        _Tarjeta(
          icono: Icons.calendar_month_outlined,
          titulo: t.esteMes,
          valor: Formato.dinero(gastos.caja.total),
          detalle: t.loPagado(Formato.mes(gastos.periodo.desde)),
          ruta: Rutas.historial,
        ),
        _costoPorKm(t, gastos),
        if (linea.firstOrNull case final primero?)
          _Tarjeta(
            icono: Icons.savings_outlined,
            titulo: t.acumulado,
            valor: Formato.dinero(gastos.acumulado),
            detalle: t.desdeFecha(Formato.fecha(primero.fecha)),
            ruta: Rutas.historial,
          ),
        if (documentos != null && !documentos.urgente) documentos.tarjeta,
      ],
    );
  }

  /// Las informativas se ven en Análisis, y los mantenimientos vencidos ya
  /// tienen su tarjeta.
  Widget? _alertas(WidgetRef ref, Textos t) {
    final avisar = [
      for (final a in ref.watch(alertasProvider) ?? const <AlertaDeMoto>[])
        if (a.estado == EstadoAlerta.nueva &&
            a.alerta.nivel != Nivel.informativo &&
            a.alerta.regla != const MantenimientoOmitido().codigo)
          a,
    ];
    if (avisar.isEmpty) return null;
    return _Tarjeta(
      icono: Icons.notification_important_outlined,
      titulo: t.alertasPorRevisar(avisar.length),
      valor: null,
      detalle: textoTituloAlerta(
        t,
        avisar.first.alerta,
        ref.watch(procedimientosProvider).value ?? const [],
      ),
      ruta: avisar.length == 1 ? Rutas.alerta(avisar.first.id) : Rutas.alertas,
    );
  }

  Widget _mantenimiento(BuildContext context, WidgetRef ref, Textos t) {
    final planes =
        ref.watch(agendaActivaProvider)?.planes ?? const <PlanEnAgenda>[];
    final primero = planes.firstOrNull;
    final urgentes = planes
        .where(
          (p) =>
              p.situacion.estado == EstadoPlan.vencido ||
              p.situacion.estado == EstadoPlan.proximo,
        )
        .length;
    return Card(
      child: ListTile(
        leading: Icon(switch (primero?.situacion.estado) {
          EstadoPlan.vencido => Icons.error_outline,
          EstadoPlan.proximo => Icons.schedule,
          _ => Icons.build_outlined,
        }),
        title: Text(t.proximoMantenimiento),
        subtitle: primero == null
            ? Text(t.sinPlanes)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    textoProcedimiento(t, primero.plan.procedimiento),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(textoSituacion(t, primero.situacion)),
                  if (urgentes > 1) Text(t.yOtros(urgentes - 1)),
                ],
              ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(Rutas.planes),
      ),
    );
  }

  /// Lo obligatorio siempre; los propios solo si piden atención. Sube junto a
  /// mantenimiento cuando algo vence o hay multas pendientes.
  ({Widget tarjeta, bool urgente})? _documentos(
    BuildContext context,
    WidgetRef ref,
    Textos t,
  ) {
    final s = ref.watch(situacionLegalProvider);
    if (s == null) return null;
    final atencion = {EstadoVigencia.vencido, EstadoVigencia.proximo};
    final lineas = [
      for (final (tipo, v) in s.obligatorios)
        textoLineaDocumento(t, tipo.nombre, v),
      for (final p in s.propios)
        if (atencion.contains(p.vigencia.estado))
          textoLineaDocumento(t, p.nombre, p.vigencia),
      t.docLinea(t.multasTitulo, textoMultas(t, s.multas)),
    ];
    final estados = [
      for (final (_, v) in s.obligatorios) v.estado,
      for (final p in s.propios) p.vigencia.estado,
    ];
    final urgente =
        estados.contains(EstadoVigencia.vencido) ||
        estados.contains(EstadoVigencia.proximo) ||
        s.multas.hayPendientes;
    final tarjeta = Card(
      child: ListTile(
        leading: Icon(
          estados.contains(EstadoVigencia.vencido)
              ? Icons.error_outline
              : estados.contains(EstadoVigencia.proximo) ||
                    s.multas.hayPendientes
              ? Icons.schedule
              : Icons.description_outlined,
        ),
        title: Text(t.documentosYMultas),
        subtitle: Text(lineas.join('\n')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(Rutas.documentos),
      ),
    );
    return (tarjeta: tarjeta, urgente: urgente);
  }

  Widget _consumo(BuildContext context, Textos t, ConsumoDeMoto c) {
    final r = c.promedio.valor;
    return _Tarjeta(
      icono: Icons.insights_outlined,
      titulo: t.navConsumo,
      valor: r == null
          ? null
          : '${Formato.numero(r.kmPorGalon, decimales: 1)} ${t.kmPorGalon}',
      detalle: r == null
          ? textoFalta(t, c.falta!)
          : t.tanquesValidos(c.promedio.n),
      ruta: Rutas.consumo,
    );
  }

  Widget _costoPorKm(Textos t, ResumenGastos g) {
    final mes = Formato.mes(g.periodo.desde);
    final costo = g.costoPorKm.valor;
    return _Tarjeta(
      icono: Icons.route_outlined,
      titulo: t.costoPorKm,
      valor: costo == null ? null : Formato.dinero(costo),
      detalle: costo == null
          ? t.faltanKmDelMes(mes)
          : g.costoPorKm.calidad == Calidad.definitiva
          ? t.costoPorKmDetalle(mes)
          : t.costoPorKmBaja(mes),
      ruta: Rutas.costoKmDelMes,
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({
    required this.icono,
    required this.titulo,
    required this.valor,
    required this.detalle,
    required this.ruta,
  });

  final IconData icono;
  final String titulo;

  /// `null` si todavía no se puede calcular; [detalle] dice qué falta.
  final String? valor;
  final String detalle;
  final String ruta;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(icono),
      title: Text(titulo),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (valor != null)
            Text(valor!, style: Theme.of(context).textTheme.titleLarge),
          Text(detalle),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      // El historial es una pestaña; lo demás se abre encima.
      onTap: () =>
          ruta == Rutas.historial ? context.go(ruta) : context.push(ruta),
    ),
  );
}
