import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/avisos.dart';
import '../../../core/widgets/titulo_de_lista.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_alertas.dart';
import '../../../l10n/textos_registro.dart';
import '../../../rutas.dart';
import '../../maintenance/domain/intervencion.dart';
import '../../timeline/domain/registro.dart';
import '../../tips/domain/consejos.dart';
import '../domain/alertas.dart';
import 'alertas_pantalla.dart';

/// Una alerta con todo su sustento.
class AlertaPantalla extends ConsumerWidget {
  const AlertaPantalla(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final alertas = ref.watch(alertasProvider);
    final a = alertas?.where((x) => x.id == id).firstOrNull;
    final procedimientos =
        ref.watch(procedimientosProvider).value ?? const <Procedimiento>[];
    final registros = {
      for (final r in ref.watch(lineaProvider).value ?? const <Registro>[])
        r.id: r,
    };
    if (a == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: alertas == null
              ? const CircularProgressIndicator()
              : Text(t.alertaNoEsta),
        ),
      );
    }
    final alerta = a.alerta;
    final estilo = Theme.of(context).textTheme;
    final observados = [for (final x in alerta.observados) ?registros[x]];
    final base = [for (final x in alerta.base) ?registros[x]];
    return Scaffold(
      appBar: AppBar(title: Text(textoTituloAlerta(t, alerta, procedimientos))),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ListTile(
            leading: IconoNivel(alerta.nivel),
            title: Text(textoNivel(t, alerta.nivel)),
            subtitle: Text(
              '${textoEstado(t, a)} · '
              '${t.detectadaEl(Formato.fecha(a.guardada.detectadaEl))}',
            ),
          ),
          TituloDeLista(t.queSeDetecto),
          _Parrafos(textoDetectado(t, alerta)),
          if (observados.isNotEmpty) ...[
            TituloDeLista(t.registrosDeLaAlerta),
            for (final r in observados) _FilaRegistro(r),
          ],
          if (base.isNotEmpty)
            ExpansionTile(
              title: Text(t.comparadoConRegistros(base.length)),
              children: [for (final r in base) _FilaRegistro(r)],
            ),
          if (alerta.causas.isNotEmpty) ...[
            TituloDeLista(t.causasPosibles),
            _Parrafos([
              alerta.causas.map((c) => textoCausa(t, c)).join(' · '),
              t.causasSinOrden,
            ]),
          ],
          if (alerta.componentes.isNotEmpty) ...[
            TituloDeLista(t.queInspeccionar),
            _Parrafos([
              alerta.componentes
                  .map((c) => textoComponente(t, c, procedimientos))
                  .join(' · '),
            ]),
          ],
          if (alerta.acciones.isNotEmpty) ...[
            TituloDeLista(t.queHacer),
            for (final x in alerta.acciones)
              ListTile(
                title: Text(textoQueHacer(t, x)),
                subtitle: consejoDeAccion.containsKey(x)
                    ? Text(t.verConsejo)
                    : null,
                trailing: _ruta(x, alerta.componentes) == null
                    ? null
                    : const Icon(Icons.chevron_right),
                onTap: switch (_ruta(x, alerta.componentes)) {
                  null => null,
                  Rutas.historial => () => context.go(Rutas.historial),
                  final ruta => () => context.push(ruta),
                },
              ),
          ],
          const SizedBox(height: 8),
          _Parrafos([t.noEsDiagnostico], estilo: estilo.bodySmall),
        ],
      ),
      bottomNavigationBar: a.estado == EstadoAlerta.obsoleta
          ? null
          : _Botones(a),
    );
  }

  static String? _ruta(String accion, List<String> componentes) =>
      switch (accion) {
        _ when consejoDeAccion.containsKey(accion) => Rutas.consejo(
          consejoDeAccion[accion]!,
        ),
        'programar_mantenimiento' || 'revisar_planes' => Rutas.planes,
        'registrar_si_ya_se_hizo' when componentes.isNotEmpty =>
          Rutas.tallerCon(componentes.first),
        'revisar_gastos_del_mes' => Rutas.historial,
        _ => null,
      };
}

class _Parrafos extends StatelessWidget {
  const _Parrafos(this.textos, {this.estilo});
  final List<String> textos;
  final TextStyle? estilo;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [for (final x in textos) Text(x, style: estilo)],
    ),
  );
}

class _FilaRegistro extends StatelessWidget {
  const _FilaRegistro(this.r);
  final Registro r;

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    return ListTile(
      title: Text(r.titulo ?? r.detalle ?? textoTipoRegistro(t, r.tipo)),
      subtitle: Text(
        [
          Formato.fecha(r.fecha),
          if (r.totalM != null) Formato.km(r.totalM!),
        ].join(' · '),
      ),
      trailing: const Icon(Icons.edit_outlined),
      onTap: () => context.push(Rutas.corregir(r)),
    );
  }
}

class _Botones extends ConsumerWidget {
  const _Botones(this.a);
  final AlertaDeMoto a;

  Future<void> _marcar(
    BuildContext context,
    WidgetRef ref,
    EstadoAlerta estado, {
    RazonDescarte? razon,
  }) async {
    final entorno = await ref.read(entornoProvider.future);
    final deshacer = await entorno.alertas.marcar(a.id, estado, razon: razon);
    if (!context.mounted) return;
    avisarConDeshacer(context, Textos.of(context).cambioGuardado, deshacer);
  }

  Future<void> _descartar(BuildContext context, WidgetRef ref) async {
    final razon = await showModalBottomSheet<RazonDescarte>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        final t = Textos.of(context);
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TituloDeLista(t.cualRazon),
                for (final r in RazonDescarte.para(a.alerta.regla))
                  ListTile(
                    title: Text(textoRazon(t, r)),
                    onTap: () => Navigator.pop(context, r),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (razon == null || !context.mounted) return;
    await _marcar(context, ref, EstadoAlerta.descartada, razon: razon);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    VoidCallback? si(EstadoAlerta e, VoidCallback hacer) =>
        a.estado == e ? null : hacer;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            FilledButton.tonal(
              onPressed: si(
                EstadoAlerta.confirmada,
                () => _marcar(context, ref, EstadoAlerta.confirmada),
              ),
              child: Text(t.esReal),
            ),
            FilledButton.tonal(
              onPressed: si(
                EstadoAlerta.descartada,
                () => _descartar(context, ref),
              ),
              child: Text(t.hayUnaRazon),
            ),
            FilledButton.tonal(
              onPressed: si(
                EstadoAlerta.resuelta,
                () => _marcar(context, ref, EstadoAlerta.resuelta),
              ),
              child: Text(t.listo),
            ),
          ],
        ),
      ),
    );
  }
}
