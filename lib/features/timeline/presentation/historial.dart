import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/avisos.dart';
import '../../../l10n/textos.g.dart';
import '../domain/registro.dart';

String _nombre(Textos t, TipoRegistro tipo) => switch (tipo) {
  TipoRegistro.tanqueada => t.tipoTanqueada,
  TipoRegistro.mantenimiento => t.tipoMantenimiento,
  TipoRegistro.aditivo => t.tipoAditivo,
  TipoRegistro.lavada => t.tipoLavada,
  TipoRegistro.gasto => t.tipoGasto,
  TipoRegistro.falla => t.tipoFalla,
  TipoRegistro.lectura => t.tipoLectura,
};

IconData _icono(TipoRegistro tipo) => switch (tipo) {
  TipoRegistro.tanqueada => Icons.local_gas_station_outlined,
  TipoRegistro.mantenimiento => Icons.build_outlined,
  TipoRegistro.aditivo => Icons.science_outlined,
  TipoRegistro.lavada => Icons.water_drop_outlined,
  TipoRegistro.gasto => Icons.receipt_long_outlined,
  TipoRegistro.falla => Icons.report_outlined,
  TipoRegistro.lectura => Icons.speed,
};

/// Todos los registros de la moto, del más reciente al más antiguo.
class Historial extends ConsumerWidget {
  const Historial({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final linea = ref.watch(lineaProvider).value;
    if (linea == null) return const Center(child: CircularProgressIndicator());
    if (linea.isEmpty) return Center(child: Text(t.historialVacio));
    final reciente = linea.reversed.toList();
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: reciente.length,
      itemBuilder: (context, i) {
        final r = reciente[i];
        final empiezaMes =
            i == 0 || reciente[i - 1].fecha.inicioDeMes != r.fecha.inicioDeMes;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (empiezaMes)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Semantics(
                  header: true,
                  child: Text(
                    Formato.mes(r.fecha),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
            ListTile(
              leading: Icon(_icono(r.tipo)),
              title: Text(r.titulo ?? _nombre(t, r.tipo)),
              subtitle: Text(
                [
                  Formato.fecha(r.fecha),
                  if (r.totalM != null) Formato.km(r.totalM!),
                ].join(' · '),
              ),
              trailing: r.importe == null
                  ? null
                  : Text(
                      Formato.dinero(r.importe!),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
              onTap: () => _verDetalle(context, ref, r),
            ),
          ],
        );
      },
    );
  }

  Future<void> _verDetalle(
    BuildContext context,
    WidgetRef ref,
    Registro r,
  ) async {
    final borrar = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      // Dentro de la pestaña, el aviso de «guardado» taparía sus botones.
      useRootNavigator: true,
      builder: (_) => _Detalle(r),
    );
    if (borrar != true || !context.mounted) return;
    final bitacora = (await ref.read(entornoProvider.future)).bitacora;
    await bitacora.borrar(r.id);
    if (!context.mounted) return;
    avisarConDeshacer(
      context,
      Textos.of(context).registroBorrado,
      () => bitacora.restaurar(r.id),
    );
  }
}

class _Detalle extends StatelessWidget {
  const _Detalle(this.r);
  final Registro r;

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(_icono(r.tipo)),
              title: Text(r.titulo ?? _nombre(t, r.tipo)),
              subtitle: Text(
                '${_nombre(t, r.tipo)} · ${Formato.fecha(r.fecha)}',
              ),
            ),
            if (r.importe != null) _Dato(t.importe, Formato.dinero(r.importe!)),
            if (r.totalM != null) _Dato(t.distanciaReal, Formato.km(r.totalM!)),
            if (r.lecturaM != null && r.lecturaM != r.totalM)
              _Dato(t.loQueMarcaba, Formato.km(r.lecturaM!)),
            if (r.nota != null) _Dato(t.nota, r.nota!),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.delete_outline),
              label: Text(t.borrar),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.etiqueta, this.valor);
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) =>
      ListTile(dense: true, title: Text(etiqueta), subtitle: Text(valor));
}
