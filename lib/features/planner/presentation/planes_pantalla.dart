import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_planes.dart';
import '../../../l10n/textos_taller.dart';
import '../../../rutas.dart';
import '../domain/agenda.dart';

IconData iconoEstado(EstadoPlan e) => switch (e) {
  EstadoPlan.vencido => Icons.error_outline,
  EstadoPlan.proximo => Icons.schedule,
  EstadoPlan.pendiente => Icons.check_circle_outline,
  EstadoPlan.sinBase => Icons.help_outline,
};

/// Lo que le toca a la moto, de lo más urgente a lo menos.
class PlanesPantalla extends ConsumerWidget {
  const PlanesPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final agenda = ref.watch(agendaActivaProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.planes)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Rutas.plan),
        icon: const Icon(Icons.add),
        label: Text(t.nuevoPlan),
      ),
      body: agenda == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              // Que el botón flotante no tape el último.
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                if (agenda.planes.isEmpty) Text(t.planesVacio),
                for (final (estado, titulo) in [
                  (EstadoPlan.vencido, t.estadoVencido),
                  (EstadoPlan.proximo, t.estadoProximo),
                  (EstadoPlan.pendiente, t.estadoPendiente),
                  (EstadoPlan.sinBase, t.estadoSinBase),
                ])
                  if (agenda.en(estado) case final planes
                      when planes.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 4),
                      child: Semantics(
                        header: true,
                        child: Text(
                          titulo,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                    for (final p in planes) _Tarjeta(p),
                  ],
              ],
            ),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta(this.e);
  final PlanEnAgenda e;

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final colores = Theme.of(context).colorScheme;
    final estado = e.situacion.estado;
    final editar = Rutas.corregirPlan(e.plan.id);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: Icon(
              iconoEstado(estado),
              color: estado == EstadoPlan.vencido ? colores.error : null,
            ),
            title: Text(textoProcedimiento(t, e.plan.procedimiento)),
            subtitle: Text(
              '${textoSituacion(t, e.situacion)}\n'
              '${textoIntervalo(t, e.plan.regla)}',
            ),
            onTap: () => context.push(editar),
          ),
          if (estado != EstadoPlan.pendiente)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: estado == EstadoPlan.sinBase
                  ? TextButton(
                      onPressed: () => context.push(editar),
                      child: Text(t.cuandoFueLaUltima),
                    )
                  : TextButton.icon(
                      onPressed: () => context.push(
                        Rutas.tallerCon(e.plan.procedimiento.id),
                      ),
                      icon: const Icon(Icons.check),
                      label: Text(t.yaLoHice),
                    ),
            ),
        ],
      ),
    );
  }
}
