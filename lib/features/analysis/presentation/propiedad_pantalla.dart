import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_analisis.dart';
import '../../../rutas.dart';

/// Lo que ha costado tener la moto, con la cuenta a la vista.
class PropiedadPantalla extends ConsumerWidget {
  const PropiedadPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final estilo = Theme.of(context).textTheme;
    final p = ref.watch(propiedadProvider);
    final valor = ref.watch(valorProvider).value;
    if (p == null || valor == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final c = p.costo;
    return Scaffold(
      appBar: AppBar(title: Text(t.costoTotal)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (c.porKm case final x?)
            Text(t.porKm(Formato.dinero(x)), style: estilo.headlineMedium)
          else
            Text(Formato.dinero(c.total), style: estilo.headlineMedium),
          Text(c.depreciacion == null ? t.sinDepreciacion : t.conDepreciacion),
          if (p.falta case final f?) ...[
            const SizedBox(height: 8),
            Text(
              textoFaltaPropiedad(t, f),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonal(
              onPressed: () => context.push(Rutas.valor),
              child: Text(
                valor.precio == null && valor.actual == null
                    ? t.agregarCompra
                    : t.cambiarCompra,
              ),
            ),
          ),
          const Divider(height: 32),
          Text(t.comoSeCalculo, style: estilo.titleSmall),
          const SizedBox(height: 8),
          if (c.depreciacion case final d?) ...[
            _Renglon(t.precioDeCompra, Formato.dinero(valor.precio!)),
            _Renglon(
              valor.actualEl == null
                  ? t.valorActual
                  : t.valorActualDel(Formato.fecha(valor.actualEl!)),
              '−${Formato.dinero(valor.actual!)}',
            ),
            _Renglon(t.loQuePerdio, Formato.dinero(d), fuerte: true),
            const SizedBox(height: 8),
          ],
          for (final g in GrupoCosto.values)
            if (p.porGrupo[g] case final x?)
              _Renglon(textoGrupo(t, g), Formato.dinero(x)),
          _Renglon(t.gastosAnotados, Formato.dinero(c.gastos), fuerte: true),
          const Divider(),
          _Renglon(t.total, Formato.dinero(c.total), fuerte: true),
          if (p.distanciaM case final m?)
            _Renglon(t.rodadoDesde(Formato.fecha(p.desde)), Formato.km(m)),
          const SizedBox(height: 16),
          Text(t.compraNoSeSuma),
          if (p.sinGastosHasta case final f?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(t.faltanGastosAntes(Formato.fecha(f))),
            ),
        ],
      ),
    );
  }
}

class _Renglon extends StatelessWidget {
  const _Renglon(this.concepto, this.valor, {this.fuerte = false});
  final String concepto;
  final String valor;
  final bool fuerte;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: DefaultTextStyle.merge(
        style: TextStyle(fontWeight: fuerte ? FontWeight.w600 : null),
        child: Row(
          spacing: 8,
          children: [
            Expanded(child: Text(concepto)),
            Text(
              valor,
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
