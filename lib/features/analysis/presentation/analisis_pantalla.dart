import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_analisis.dart';
import '../../../l10n/textos_consumo.dart';
import '../../../rutas.dart';
import '../domain/alertas.dart';
import '../domain/costos.dart';

/// Resumen de lo que dicen los datos de la moto activa.
class AnalisisPantalla extends ConsumerWidget {
  const AnalisisPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lineas = ref.watch(lineasCostoProvider).value;
    final linea = ref.watch(lineaProvider).value;
    final consumo = ref.watch(consumoProvider);
    if (lineas == null || linea == null || consumo == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final t = Textos.of(context);
    final costos = analizarCostos(
      const ConsultaCostos(),
      lineas: lineas,
      linea: linea,
      hoy: ref.watch(hoyProvider)(),
    );
    final porKm = costos?.operativo.porKm;
    final propiedad = ref.watch(propiedadProvider);
    final rendimiento = consumo.promedio.valor;
    final nuevas = (ref.watch(alertasProvider) ?? const <AlertaDeMoto>[])
        .where((a) => a.estado == EstadoAlerta.nueva)
        .length;
    final validos = consumo.ventanas.where((w) => w.esDefinitiva).length;
    final desde = PicoConsumo.baseMinima + 1;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Tarjeta(
          icono: nuevas == 0
              ? Icons.notifications_none
              : Icons.notification_important_outlined,
          titulo: t.alertas,
          valor: nuevas == 0 ? null : t.alertasPorRevisar(nuevas),
          detalle: [
            if (nuevas == 0) t.nadaFueraDeLoHabitual,
            if (validos < desde) t.consumoSeRevisaDesde(desde, validos),
          ],
          ruta: Rutas.alertas,
        ),
        _Tarjeta(
          icono: Icons.route_outlined,
          titulo: t.costoPorKm,
          valor: switch (porKm?.valor) {
            null => null,
            final x => Formato.dinero(x),
          },
          detalle: [
            if (costos != null) textoFechas(t, costos.periodo),
            if (porKm?.motivo case final m?) textoSinCosto(t, m),
            if (costos?.comparacion?.delta case final d?)
              t.queElAnterior(textoDelta(t, d)),
          ],
          ruta: Rutas.costoKm,
        ),
        _Tarjeta(
          icono: Icons.local_gas_station_outlined,
          titulo: t.navConsumo,
          valor: rendimiento == null
              ? null
              : '${Formato.numero(rendimiento.kmPorGalon, decimales: 1)} '
                    '${t.kmPorGalon}',
          detalle: [
            rendimiento == null
                ? textoFalta(t, consumo.falta!)
                : t.tanquesValidos(consumo.promedio.n),
          ],
          ruta: Rutas.consumo,
        ),
        if (propiedad != null)
          _Tarjeta(
            icono: Icons.account_balance_wallet_outlined,
            titulo: t.costoTotal,
            valor: switch (propiedad.costo.porKm) {
              null => null,
              final x => t.porKm(Formato.dinero(x)),
            },
            detalle: [
              if (propiedad.falta case final f?) textoFaltaPropiedad(t, f),
              if (propiedad.falta == null) t.costoTotalDetalle,
            ],
            ruta: Rutas.propiedad,
          ),
      ],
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

  /// `null` si no se puede calcular; [detalle] dice qué falta.
  final String? valor;
  final List<String> detalle;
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
          for (final d in detalle) Text(d),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(ruta),
    ),
  );
}
