import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/titulo_de_lista.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_alertas.dart';
import '../../../rutas.dart';
import '../../maintenance/domain/intervencion.dart';
import '../domain/alertas.dart';

/// Las alertas de la moto activa: primero lo que hay que mirar.
class AlertasPantalla extends ConsumerWidget {
  const AlertasPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final alertas = ref.watch(alertasProvider);
    final procedimientos =
        ref.watch(procedimientosProvider).value ?? const <Procedimiento>[];
    Widget fila(AlertaDeMoto a) => FilaAlerta(a, procedimientos);
    final nuevas = [
      for (final a in alertas ?? const <AlertaDeMoto>[])
        if (a.estado == EstadoAlerta.nueva) a,
    ];
    final confirmadas = [
      for (final a in alertas ?? const <AlertaDeMoto>[])
        if (a.abierta && a.estado != EstadoAlerta.nueva) a,
    ];
    final anteriores = [
      for (final a in alertas ?? const <AlertaDeMoto>[])
        if (!a.abierta) a,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(t.alertas)),
      body: alertas == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                if (nuevas.isEmpty && confirmadas.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(t.nadaFueraDeLoHabitual),
                  ),
                if (nuevas.isNotEmpty) ...[
                  TituloDeLista(t.alertasNuevas),
                  ...nuevas.map(fila),
                ],
                if (confirmadas.isNotEmpty) ...[
                  TituloDeLista(t.alertasConfirmadas),
                  ...confirmadas.map(fila),
                ],
                if (anteriores.isNotEmpty)
                  ExpansionTile(
                    title: Text(t.alertasAnteriores(anteriores.length)),
                    children: anteriores.map(fila).toList(),
                  ),
                const Divider(height: 32),
                TituloDeLista(t.queSeRevisa),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      for (final x in [
                        t.revisaConsumo(PicoConsumo.baseMinima + 1),
                        t.revisaTendencia(AumentoProgresivo.ventanas),
                        t.revisaPiezas,
                        t.revisaReparaciones(
                          Formato.km(CorrectivosFrecuentes.recienteM),
                          Formato.km(CorrectivosFrecuentes.previoM),
                        ),
                        t.revisaMantenimiento,
                        t.revisaGasto(GastoMensualAlto.baseMinima),
                      ])
                        Text('• $x'),
                      const SizedBox(height: 8),
                      Text(t.noEsDiagnostico),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class FilaAlerta extends StatelessWidget {
  const FilaAlerta(this.a, this.procedimientos, {super.key});
  final AlertaDeMoto a;
  final List<Procedimiento> procedimientos;

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    return ListTile(
      leading: IconoNivel(a.alerta.nivel),
      title: Text(textoTituloAlerta(t, a.alerta, procedimientos)),
      subtitle: Text(
        [
          textoNivel(t, a.alerta.nivel),
          textoEstado(t, a),
          t.detectadaEl(Formato.fecha(a.guardada.detectadaEl)),
        ].join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(Rutas.alerta(a.id)),
    );
  }
}

/// El nivel va siempre también en texto: el icono solo lo refuerza.
class IconoNivel extends StatelessWidget {
  const IconoNivel(this.nivel, {super.key});
  final Nivel nivel;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: switch (nivel) {
        Nivel.informativo => Icon(
          Icons.info_outline,
          color: colores.onSurfaceVariant,
        ),
        Nivel.advertencia => Icon(Icons.warning_amber, color: colores.tertiary),
        Nivel.prioritaria => Icon(Icons.error_outline, color: colores.error),
      },
    );
  }
}
