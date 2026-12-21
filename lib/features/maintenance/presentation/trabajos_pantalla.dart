import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../composicion.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_taller.dart';
import '../domain/trabajos_de_moto.dart';

/// Qué mantenimientos se ofrecen para la moto activa. Ocultar uno no toca lo que
/// ya se registró ni sus planes.
class TrabajosPantalla extends ConsumerWidget {
  const TrabajosPantalla({super.key});

  Future<void> _decidir(WidgetRef ref, String id, bool mostrar) async {
    final entorno = await ref.read(entornoProvider.future);
    await entorno.taller.decidir(
      ref.read(motoActivaProvider).value!.id,
      id,
      mostrar: mostrar,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final trabajos = ref.watch(trabajosProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.trabajosDeLaMoto)),
      body: trabajos == null
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: trabajos.todos.length + 1,
              itemBuilder: (_, n) {
                if (n == 0) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(t.trabajosDeLaMotoAyuda),
                  );
                }
                final p = trabajos.todos[n - 1];
                final motivo = trabajos.motivo(p.id);
                return SwitchListTile(
                  value: motivo == null,
                  onChanged: (si) => _decidir(ref, p.id, si),
                  title: Text(textoProcedimiento(t, p)),
                  subtitle: switch (motivo) {
                    null => null,
                    MotivoOculto.noLoLleva => Text(t.ocultoPorFicha),
                    MotivoOculto.elegido => Text(t.ocultoPorTi),
                  },
                );
              },
            ),
    );
  }
}
