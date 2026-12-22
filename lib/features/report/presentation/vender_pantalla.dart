import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../l10n/textos.g.dart';
import '../../../rutas.dart';

/// Lo que sale del teléfono o sirve para vender la moto.
class VenderPantalla extends ConsumerWidget {
  const VenderPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final rango = ref.watch(valoracionProvider)?.rango.valor;
    return Scaffold(
      appBar: AppBar(title: Text(t.venderOCompartir)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.price_check),
            title: Text(t.valoracion),
            subtitle: Text(
              rango == null
                  ? t.valoracionResumen
                  : '${Formato.dinero(rango.bajoFinal)} – '
                        '${Formato.dinero(rango.altoFinal)}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Rutas.valoracion),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: Text(t.informeDeVenta),
            subtitle: Text(t.informeDeVentaResumen),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Rutas.informe),
          ),
          ListTile(
            leading: const Icon(Icons.table_view_outlined),
            title: Text(t.exportarCsv),
            subtitle: Text(t.exportarCsvResumen),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Rutas.exportarCsv),
          ),
        ],
      ),
    );
  }
}
