import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/avisos.dart';
import '../../../core/widgets/titulo_de_lista.dart';
import '../../../l10n/textos.g.dart';
import '../../../rutas.dart';
import '../../timeline/domain/registro.dart';

/// Con qué se arregló una falla: algo ya anotado o una reparación nueva.
class ReparacionPantalla extends ConsumerWidget {
  const ReparacionPantalla(this.fallaId, {super.key});
  final String fallaId;

  Future<void> _enlazar(
    BuildContext context,
    WidgetRef ref,
    String mantenimientoId,
  ) async {
    final entorno = await ref.read(entornoProvider.future);
    final deshacer = await entorno.fallas.resolver(
      fallaId,
      reparacionId: mantenimientoId,
    );
    if (!context.mounted) return;
    avisarConDeshacer(context, Textos.of(context).fallaResuelta, deshacer);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final falla = ref
        .watch(fallasProvider)
        .value
        ?.where((f) => f.id == fallaId)
        .firstOrNull;
    final posibles = [
      for (final r in ref.watch(lineaProvider).value ?? const <Registro>[])
        if (falla != null &&
            r.tipo == TipoRegistro.mantenimiento &&
            r.fecha >= falla.fecha)
          r,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(t.comoSeArreglo)),
      body: falla == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    falla.sintoma,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.add),
                  title: Text(t.registrarReparacion),
                  subtitle: Text(t.registrarReparacionDetalle),
                  onTap: () =>
                      context.pushReplacement(Rutas.repararFalla(fallaId)),
                ),
                if (posibles.isNotEmpty) TituloDeLista(t.yaAnotado),
                for (final r in posibles.reversed)
                  ListTile(
                    leading: const Icon(Icons.build_outlined),
                    title: Text(r.titulo ?? r.detalle ?? t.tipoMantenimiento),
                    subtitle: Text(Formato.fecha(r.fecha)),
                    onTap: () => _enlazar(context, ref, r.id),
                  ),
              ],
            ),
    );
  }
}
