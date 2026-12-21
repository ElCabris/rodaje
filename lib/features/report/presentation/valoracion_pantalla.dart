import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/avisos.dart';
import '../../../core/widgets/renglon.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_analisis.dart';
import '../../../l10n/textos_venta.dart';
import '../../../rutas.dart';
import '../domain/anuncios.dart';

/// El valor comercial estimado y, aparte, lo invertido: lo segundo no sube lo
/// primero.
class ValoracionPantalla extends ConsumerWidget {
  const ValoracionPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final estilo = Theme.of(context).textTheme;
    final v = ref.watch(valoracionProvider);
    final anuncios = ref.watch(anunciosProvider).value;
    final ajustes = ref.watch(ajustesVentaProvider).value;
    if (v == null || anuncios == null || ajustes == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final propiedad = ref.watch(propiedadProvider);
    final compra = ref.watch(valorProvider).value?.precio;
    String rango(int a, int b) => '${Formato.dinero(a)} – ${Formato.dinero(b)}';
    String conSigno(int c) =>
        c < 0 ? Formato.dinero(c) : '+${Formato.dinero(c)}';

    return Scaffold(
      appBar: AppBar(title: Text(t.valoracion)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(t.valorComercial, style: estilo.titleSmall),
          const SizedBox(height: 4),
          if (v.rango.valor case final r?) ...[
            Text(rango(r.bajoFinal, r.altoFinal), style: estilo.headlineSmall),
            Text(
              v.rango.calidad == Calidad.baja
                  ? t.rangoMinMax(v.vigentes)
                  : t.rangoPercentiles(v.vigentes),
            ),
            if (r.ajustadoPorKm && v.odometroM != null)
              Text(t.ajustadoPorKm(Formato.km(v.odometroM!))),
            if (r.ajustes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Renglon(t.deMercado, rango(r.bajo, r.alto)),
              for (final a in ajustes)
                if (r.ajustes[a.etiqueta.trim()] case (final b, final c))
                  Renglon(
                    t.ajusteDe(a.etiqueta, textoPorcentaje(a.porcentaje)),
                    '${conSigno(b)} – ${conSigno(c)}',
                  ),
              Renglon(
                t.conTusAjustes,
                rango(r.bajoFinal, r.altoFinal),
                fuerte: true,
              ),
            ],
          ] else ...[
            Text(t.datosInsuficientes, style: estilo.headlineSmall),
            Text(
              '${t.anunciosVigentes(v.vigentes)} '
              '${t.faltanAnuncios(v.faltan)}',
            ),
          ],
          const SizedBox(height: 8),
          Text(t.preciosPedidos),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonalIcon(
              onPressed: () => context.push(Rutas.anuncio()),
              icon: const Icon(Icons.add),
              label: Text(t.agregarAnuncio),
            ),
          ),
          const Divider(height: 32),
          Text(t.ajustesDeclarados, style: estilo.titleSmall),
          Text(t.ajustesDeclaradosDetalle),
          for (final (i, a) in ajustes.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(a.etiqueta),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(textoPorcentaje(a.porcentaje)),
                  IconButton(
                    tooltip: t.quitarAjuste(a.etiqueta),
                    icon: const Icon(Icons.close),
                    onPressed: () => _guardarAjustes(context, ref, [
                      ...ajustes.take(i),
                      ...ajustes.skip(i + 1),
                    ]),
                  ),
                ],
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () async {
                final nuevo = await showDialog<Ajuste>(
                  context: context,
                  builder: (_) => const _NuevoAjuste(),
                );
                if (nuevo != null && context.mounted) {
                  await _guardarAjustes(context, ref, [...ajustes, nuevo]);
                }
              },
              icon: const Icon(Icons.add),
              label: Text(t.agregarAjuste),
            ),
          ),
          const Divider(height: 32),
          Text(t.dineroInvertido, style: estilo.titleSmall),
          Text(t.dineroInvertidoDetalle),
          const SizedBox(height: 8),
          if (compra != null) Renglon(t.compra, Formato.dinero(compra)),
          for (final g in GrupoCosto.values)
            if (propiedad?.porGrupo[g] case final x?)
              Renglon(textoGrupo(t, g), Formato.dinero(x)),
          if (compra == null && (propiedad?.porGrupo.isEmpty ?? true))
            Text(t.sinGastosAnotados),
          const Divider(height: 32),
          Text(t.anunciosN(anuncios.length), style: estilo.titleSmall),
          for (final a in anuncios)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                [
                  Formato.dinero(a.precio),
                  if (a.anio != null) '${a.anio}',
                  if (a.odometroM != null) Formato.km(a.odometroM!),
                ].join(' · '),
              ),
              subtitle: Text(
                [
                  '${Formato.fecha(a.vistoEl)} · ${a.fuente}',
                  if (v.fuera[a.id] case final f?) textoFuera(t, f),
                ].join('\n'),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Rutas.anuncio(a.id)),
            ),
        ],
      ),
    );
  }

  Future<void> _guardarAjustes(
    BuildContext context,
    WidgetRef ref,
    List<Ajuste> ajustes,
  ) async {
    final t = Textos.of(context);
    final entorno = await ref.read(entornoProvider.future);
    final moto = ref.read(motoActivaProvider).value!;
    final deshacer = await entorno.anuncios.guardarAjustes(moto.id, ajustes);
    if (context.mounted) avisarConDeshacer(context, t.cambioGuardado, deshacer);
  }
}

class _NuevoAjuste extends StatefulWidget {
  const _NuevoAjuste();

  @override
  State<_NuevoAjuste> createState() => _NuevoAjusteState();
}

class _NuevoAjusteState extends State<_NuevoAjuste> {
  final _que = TextEditingController();
  final _pct = TextEditingController();
  var _intentado = false;

  @override
  void dispose() {
    _que.dispose();
    _pct.dispose();
    super.dispose();
  }

  /// Acepta `-5`, `−5`, `+3` y `3 %`.
  Ajuste? get _ajuste {
    final texto = _pct.text.replaceAll(RegExp(r'[\s%+]'), '');
    final pct = int.tryParse(texto.replaceAll('−', '-'));
    final a = Ajuste(_que.text.trim(), pct ?? 0);
    return pct != null && a.valido ? a : null;
  }

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    return AlertDialog(
      title: Text(t.agregarAjuste),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            TextField(
              controller: _que,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: t.ajusteQue),
            ),
            TextField(
              controller: _pct,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[-−+0-9 %]')),
              ],
              decoration: InputDecoration(
                labelText: t.ajustePorcentaje,
                suffixText: '%',
                helperText: t.ajustePorcentajeAyuda,
                helperMaxLines: 3,
                errorText: _intentado && _ajuste == null
                    ? t.ajusteInvalido
                    : null,
                errorMaxLines: 3,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.cancelar),
        ),
        TextButton(
          onPressed: () {
            final a = _ajuste;
            if (a == null) return setState(() => _intentado = true);
            Navigator.pop(context, a);
          },
          child: Text(t.guardar),
        ),
      ],
    );
  }
}
