import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/avisos.dart';
import '../../../core/widgets/editor_fotos.dart';
import '../../../core/widgets/hallazgos.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_taller.dart';
import '../../../rutas.dart';
import '../../maintenance/domain/falla.dart';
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

/// Lo que se puede hacer desde el detalle de un registro.
enum _Accion { corregir, darPorBueno, borrar, arreglar, reabrir }

/// Qué parte del historial se muestra.
enum _Filtro { porRevisar, fallas }

/// Todos los registros de la moto, del más reciente al más antiguo.
class Historial extends ConsumerStatefulWidget {
  const Historial({super.key});

  @override
  ConsumerState<Historial> createState() => _HistorialState();
}

class _HistorialState extends ConsumerState<Historial> {
  _Filtro? _filtro;

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final linea = ref.watch(lineaProvider).value;
    if (linea == null) return const Center(child: CircularProgressIndicator());
    if (linea.isEmpty) return Center(child: Text(t.historialVacio));
    final pendientes = {
      for (final f in ref.watch(fallasProvider).value ?? const <Falla>[])
        if (f.pendiente) f.id,
    };
    final marcados = {
      for (final r in linea)
        if (r.porRevisar.isNotEmpty) r.id,
    };
    // Al atender el último, el filtro se queda sin nada que mostrar.
    final grupos = {
      if (marcados.isNotEmpty) _Filtro.porRevisar: marcados,
      if (pendientes.isNotEmpty) _Filtro.fallas: pendientes,
    };
    final elegidos = grupos[_filtro];
    final reciente = [
      for (final r in linea.reversed)
        if (elegidos == null || elegidos.contains(r.id)) r,
    ];
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: reciente.length + 1,
      itemBuilder: (context, n) {
        if (n == 0) {
          if (grupos.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Wrap(
              spacing: 8,
              children: [
                for (final MapEntry(:key, :value) in grupos.entries)
                  FilterChip(
                    label: Text(switch (key) {
                      _Filtro.porRevisar => t.porRevisarFiltro(value.length),
                      _Filtro.fallas => t.fallasFiltro(value.length),
                    }),
                    selected: key == _filtro,
                    onSelected: (si) =>
                        setState(() => _filtro = si ? key : null),
                  ),
              ],
            ),
          );
        }
        final i = n - 1;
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
              title: Text(r.titulo ?? r.detalle ?? _nombre(t, r.tipo)),
              subtitle: _resumen(t, r, [
                if (r.porRevisar.isNotEmpty) t.porRevisar,
                if (pendientes.contains(r.id)) t.fallaPendiente,
              ]),
              trailing: r.importe == null
                  ? null
                  : Text(
                      Formato.dinero(r.importe!),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
              onTap: () => _verDetalle(r),
            ),
          ],
        );
      },
    );
  }

  Widget _resumen(Textos t, Registro r, List<String> avisos) {
    final datos = Text(
      [
        Formato.fecha(r.fecha),
        if (r.totalM != null) Formato.km(r.totalM!),
      ].join(' · '),
    );
    if (avisos.isEmpty) return datos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        datos,
        Row(
          spacing: 4,
          children: [
            Icon(
              Icons.warning_amber,
              size: 16,
              color: Theme.of(context).colorScheme.tertiary,
            ),
            Flexible(child: Text(avisos.join(' · '))),
          ],
        ),
      ],
    );
  }

  Future<void> _verDetalle(Registro r) async {
    final accion = await showModalBottomSheet<_Accion>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      // Dentro de la pestaña, el aviso de «guardado» taparía sus botones.
      useRootNavigator: true,
      builder: (_) => _Detalle(r),
    );
    if (!mounted) return;
    switch (accion) {
      case null:
        break;
      case _Accion.corregir:
        await context.push(Rutas.corregir(r));
      case _Accion.darPorBueno:
        final entorno = await ref.read(entornoProvider.future);
        final deshacer = await entorno.bitacora.marcarRevisado(r.id);
        if (!mounted) return;
        avisarConDeshacer(context, Textos.of(context).marcaQuitada, deshacer);
      case _Accion.borrar:
        await _borrar(r);
      case _Accion.arreglar:
        await context.push(Rutas.elegirReparacion(r.id));
      case _Accion.reabrir:
        final entorno = await ref.read(entornoProvider.future);
        final deshacer = await entorno.fallas.resolver(
          r.id,
          reparacionId: null,
        );
        if (!mounted) return;
        avisarConDeshacer(context, Textos.of(context).fallaReabierta, deshacer);
    }
  }

  Future<void> _borrar(Registro r) async {
    final entorno = await ref.read(entornoProvider.future);
    if (!mounted) return;
    final Future<void> Function() deshacer;
    if (r.tipo == TipoRegistro.tanqueada) {
      final ocurrio = await _preguntarSiOcurrio();
      if (ocurrio == null) return;
      final marcada = await entorno.combustible.borrar(
        r.id,
        seOlvidoElDato: ocurrio,
      );
      deshacer = () => entorno.combustible.restaurar(r.id, desmarcar: marcada);
    } else {
      await entorno.bitacora.borrar(r.id);
      deshacer = () => entorno.bitacora.restaurar(r.id);
    }
    if (!mounted) return;
    avisarConDeshacer(context, Textos.of(context).registroBorrado, deshacer);
  }

  /// Borrar una tanqueada que sí ocurrió haría parecer que la moto gastó menos.
  Future<bool?> _preguntarSiOcurrio() => showDialog<bool>(
    context: context,
    builder: (context) {
      final t = Textos.of(context);
      return AlertDialog(
        scrollable: true,
        title: Text(t.ocurrioTanqueada),
        content: Text(t.ocurrioTanqueadaDetalle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.noOcurrio),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.siOcurrio),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cancelar),
          ),
        ],
      );
    },
  );
}

class _Detalle extends ConsumerWidget {
  const _Detalle(this.r);
  final Registro r;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final carga = ref
        .watch(tanqueadasProvider)
        .value
        ?.where((x) => x.id == r.id)
        .firstOrNull;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(_icono(r.tipo)),
              title: Text(r.titulo ?? r.detalle ?? _nombre(t, r.tipo)),
              subtitle: Text(
                [
                  _nombre(t, r.tipo),
                  if (r.titulo != null) ?r.detalle,
                  Formato.fecha(r.fecha),
                ].join(' · '),
              ),
            ),
            if (r.importe != null) _Dato(t.importe, Formato.dinero(r.importe!)),
            if (carga != null) ...[
              _Dato(
                t.cantidad,
                '${Formato.volumen(carga.ml, carga.unidad)} · '
                '${carga.completa ? t.lleno : t.parcial}',
              ),
              if (carga.precioUnitario != null)
                _Dato(
                  t.precio,
                  Formato.dinero(carga.precioUnitario!) +
                      (carga.unidad == UnidadVolumen.galon
                          ? t.porGalon
                          : t.porLitro),
                ),
              if (carga.estacion != null) _Dato(t.estacion, carga.estacion!),
            ],
            if (r.tipo == TipoRegistro.mantenimiento) _DetalleTaller(r.id),
            if (r.tipo == TipoRegistro.falla) _DetalleFalla(r.id),
            if (r.totalM != null) _Dato(t.distanciaReal, Formato.km(r.totalM!)),
            if (r.lecturaM != null && r.lecturaM != r.totalM)
              _Dato(t.loQueMarcaba, Formato.km(r.lecturaM!)),
            if (r.nota != null) _Dato(t.nota, r.nota!),
            if (ref.watch(fotosDeRegistroProvider(r.id)).value case final fotos?
                when fotos.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: GaleriaFotos(
                    origen: ref.read(fotosProvider),
                    fotos: fotos,
                  ),
                ),
              ),
            if (r.porRevisar.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Text(
                      t.porRevisar,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    ListaHallazgos([
                      for (final c in r.porRevisar)
                        Hallazgo(c, Gravedad.advierte),
                    ]),
                    TextButton.icon(
                      onPressed: () =>
                          Navigator.pop(context, _Accion.darPorBueno),
                      icon: const Icon(Icons.check),
                      label: Text(t.estaBienAsi),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    onPressed: () => Navigator.pop(context, _Accion.borrar),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(t.borrar),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => Navigator.pop(context, _Accion.corregir),
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(t.corregir),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetalleFalla extends ConsumerWidget {
  const _DetalleFalla(this.id);
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final f = ref
        .watch(fallasProvider)
        .value
        ?.where((f) => f.id == id)
        .firstOrNull;
    if (f == null) return const SizedBox.shrink();
    final arreglo = ref
        .watch(lineaProvider)
        .value
        ?.where((r) => r.id == f.reparacionId)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Dato(t.gravedadFalla, textoGravedad(t, f.gravedad)),
        if (f.parte case final p?) _Dato(t.parteDeMoto, textoParte(t, p)),
        if (arreglo == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FilledButton.icon(
              onPressed: () => Navigator.pop(context, _Accion.arreglar),
              icon: const Icon(Icons.build_outlined),
              label: Text(t.yaSeArreglo),
            ),
          )
        else ...[
          _Dato(
            t.fallaArreglada,
            t.fallaArregladaCon(
              arreglo.titulo ?? arreglo.detalle ?? t.tipoMantenimiento,
              Formato.fecha(arreglo.fecha),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _Accion.reabrir),
            child: Text(t.siguePendiente),
          ),
        ],
      ],
    );
  }
}

class _DetalleTaller extends ConsumerWidget {
  const _DetalleTaller(this.id);
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final b = ref.watch(intervencionProvider(id)).value;
    if (b == null) return const LinearProgressIndicator();
    final procedimientos = ref.watch(procedimientosPorIdProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Dato(t.tipoIntervencion, textoTipo(t, b.tipo)),
        if (b.trabajos.isNotEmpty)
          _Dato(
            t.queSeHizo,
            [
              for (final x in b.trabajos)
                if (procedimientos[x.procedimientoId] case final p?)
                  [textoProcedimiento(t, p), ?x.hallazgo].join(': '),
            ].join('\n'),
          ),
        if (b.descripcion != null) _Dato(t.descripcion, b.descripcion!),
        if (b.repuestos.isNotEmpty)
          _Dato(
            t.repuestos,
            [
              for (final x in b.repuestos)
                [
                  x.nombre,
                  if (x.importe != null) Formato.dinero(x.importe!),
                ].join(' · '),
            ].join('\n'),
          ),
        if (b.manoDeObra != null)
          _Dato(t.manoDeObra, Formato.dinero(b.manoDeObra!)),
        if (b.taller != null) _Dato(t.taller, b.taller!),
        if (b.mecanico != null) _Dato(t.mecanico, b.mecanico!),
      ],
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
