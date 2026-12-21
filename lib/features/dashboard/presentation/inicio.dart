import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../l10n/textos.g.dart';

class Inicio extends ConsumerWidget {
  const Inicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final linea = ref.watch(lineaProvider).value ?? const [];
    final ultimo = linea.where((r) => r.totalM != null).lastOrNull;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (ultimo != null) ...[
          Text(t.distanciaReal, style: Theme.of(context).textTheme.labelLarge),
          Text(
            Formato.km(ultimo.totalM!),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text(switch (ultimo.fecha.diasHasta(ref.watch(hoyProvider)())) {
            <= 0 => t.actualizadoHoy,
            final dias => t.actualizadoHace(dias),
          }),
        ],
      ],
    );
  }
}
