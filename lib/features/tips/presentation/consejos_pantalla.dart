import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../composicion.dart';
import '../../../core/widgets/titulo_de_lista.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_consejos.dart';
import '../../../rutas.dart';
import '../../garage/domain/moto.dart';
import '../domain/consejos.dart';

/// Consejos para la moto activa, según su ficha y cómo se usa.
class ConsejosPantalla extends ConsumerWidget {
  const ConsejosPantalla({super.key});

  Future<void> _cambiarUso(WidgetRef ref, Moto moto, Uso uso, bool si) async {
    final entorno = await ref.read(entornoProvider.future);
    await entorno.motos.guardarUsos(moto.id, {
      for (final u in moto.usos)
        if (u != uso) u,
      if (si) uso,
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final moto = ref.watch(motoActivaProvider).value;
    if (moto == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final r = consejosPara(moto);
    final faltaFicha =
        r.falta.contains(FaltaParaConsejos.transmision) ||
        r.falta.contains(FaltaParaConsejos.alimentacion);
    return Scaffold(
      appBar: AppBar(title: Text(t.consejos)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          TituloDeLista(t.comoLaUsas),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [
                for (final u in Uso.values)
                  FilterChip(
                    label: Text(textoUso(t, u)),
                    selected: moto.usos.contains(u),
                    onSelected: (si) => _cambiarUso(ref, moto, u, si),
                  ),
              ],
            ),
          ),
          if (faltaFicha)
            ListTile(
              leading: const Icon(Icons.edit_note),
              title: Text(t.faltaFichaConsejos),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Rutas.editarMoto),
            ),
          const Divider(height: 24),
          for (final c in r.consejos) _Consejo(c),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(t.mandaElManual),
          ),
        ],
      ),
    );
  }
}

class _Consejo extends StatelessWidget {
  const _Consejo(this.c);
  final ConsejoParaMoto c;

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final (titulo, texto) = textoConsejo(t, c.consejo.id);
    return ExpansionTile(
      title: Text(titulo),
      subtitle: Text(textoPorQue(t, c)),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      expandedAlignment: Alignment.centerLeft,
      children: [Text(texto)],
    );
  }
}

/// Un consejo suelto, como el que se abre desde una alerta.
class ConsejoPantalla extends StatelessWidget {
  const ConsejoPantalla(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final (titulo, texto) = textoConsejo(t, id);
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(texto),
          const SizedBox(height: 16),
          Text(t.mandaElManual, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
