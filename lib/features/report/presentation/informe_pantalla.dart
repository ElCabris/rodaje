import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../data/pdf/informe_pdf.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_registro.dart';
import '../../../rutas.dart';
import '../../planner/domain/agenda.dart' show PlanEnAgenda;
import '../../timeline/domain/registro.dart' show TipoRegistro;
import '../domain/informe.dart';
import 'informe_vista_previa.dart';

/// Elegir qué se comparte en el informe de venta. Lo privado no se puede
/// marcar: el generador ni siquiera lo recibe.
class InformePantalla extends ConsumerStatefulWidget {
  const InformePantalla({super.key});

  @override
  ConsumerState<InformePantalla> createState() => _InformePantallaState();
}

class _InformePantallaState extends ConsumerState<InformePantalla> {
  var _seleccion = const SeleccionInforme();
  var _preparando = false;

  /// El PDF con lo elegido. `null` si no se pudo preparar.
  Future<Uint8List?> _preparar() async {
    final t = Textos.of(context);
    final mensajero = ScaffoldMessenger.of(context);
    final d = ref.read(datosInformeProvider);
    if (d == null) return null;
    setState(() => _preparando = true);
    try {
      final fotos = await ref.read(fotosDeMotoProvider.future);
      final bytes = {
        for (final f in d.elegidas(_seleccion))
          f.sha256: ?await fotos.leer(f.sha256),
      };
      final informe = armarInforme(
        d,
        _seleccion,
        hoy: ref.read(hoyProvider)(),
        bytes: bytes,
      );
      return await generarInformePdf(informe, t);
    } on Object {
      mensajero
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.informeNoSePreparo)));
      return null;
    } finally {
      if (mounted) setState(() => _preparando = false);
    }
  }

  String get _nombre => 'rodaje-informe-${ref.read(hoyProvider)()}.pdf';

  Future<void> _vistaPrevia() async {
    final pdf = await _preparar();
    if (pdf == null || !mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => InformeVistaPrevia(pdf: pdf, nombre: _nombre),
      ),
    );
  }

  Future<void> _exportar() async {
    final t = Textos.of(context);
    final mensajero = ScaffoldMessenger.of(context);
    final pdf = await _preparar();
    if (pdf == null) return;
    if (await ref.read(guardarArchivoProvider)(_nombre, pdf)) {
      mensajero
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.archivoGuardado)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final estilo = Theme.of(context).textTheme;
    final d = ref.watch(datosInformeProvider);
    if (d == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final s = _seleccion;
    final vencidos = [
      for (final p in d.agenda?.planes ?? const <PlanEnAgenda>[])
        if (p.situacion.estado == EstadoPlan.vencido) p,
    ];
    final rango = d.valoracion.rango.valor;
    final textoRango = rango == null
        ? ''
        : '${Formato.dinero(rango.bajoFinal)} – '
              '${Formato.dinero(rango.altoFinal)}';
    final elegidas = d.elegidas(s).length;
    final mantenimientos = d.mantenimientos.values;
    final fallas = d.fallas.where((f) => f.pendiente).length;

    bool incluida(SeccionInforme x) => s.secciones.contains(x);

    Widget seccion(
      SeccionInforme x,
      String titulo,
      String resumen, {
      String? siFalta,
      bool sePuede = true,
    }) {
      final marcada = sePuede && incluida(x);
      return CheckboxListTile(
        value: marcada,
        onChanged: sePuede
            ? (_) => setState(() => _seleccion = s.alternar(x))
            : null,
        title: Text(titulo),
        subtitle: Text(
          marcada ? resumen : '$resumen\n${siFalta ?? t.seOmitira}',
        ),
        contentPadding: EdgeInsets.zero,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.informeDeVenta)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(t.informeIncluir, style: estilo.titleSmall),
          seccion(SeccionInforme.general, t.seccionGeneral, t.resumenGeneral),
          seccion(
            SeccionInforme.mantenimiento,
            t.seccionMantenimiento,
            t.resumenMantenimiento(
              d.linea.where((r) => r.tipo == TipoRegistro.mantenimiento).length,
            ),
          ),
          if (incluida(SeccionInforme.mantenimiento)) ...[
            if (mantenimientos.any((m) => m.descripcion != null))
              _Aviso(t.avisoDescripciones),
            if (mantenimientos.any((m) => m.conObservaciones))
              _Aviso(t.avisoObservaciones),
          ],
          seccion(
            SeccionInforme.consumo,
            t.seccionConsumo,
            d.consumo.promedio.hayCifra
                ? t.resumenConsumo
                : t.resumenConsumoSinMuestra,
          ),
          if (incluida(SeccionInforme.consumo) && d.tanqueadas.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 16),
              child: CheckboxListTile(
                value: s.conTanqueadas,
                onChanged: (v) => setState(
                  () => _seleccion = s.con(conTanqueadas: v ?? false),
                ),
                title: Text(t.incluirTablaTanqueadas),
                subtitle: Text(t.incluirTablaTanqueadasDetalle),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          seccion(
            SeccionInforme.financiero,
            t.seccionFinanciero,
            t.resumenFinanciero,
          ),
          seccion(
            SeccionInforme.pendientes,
            t.seccionPendientes,
            t.resumenPendientes(fallas, vencidos.length),
          ),
          if (incluida(SeccionInforme.pendientes) && fallas > 0)
            _Aviso(t.avisoSintomas),
          seccion(
            SeccionInforme.documentos,
            t.seccionDocumentos,
            t.resumenDocumentos,
          ),
          seccion(
            SeccionInforme.valoracion,
            t.seccionValoracion,
            rango == null
                ? t.valoracionBloqueada(
                    '${t.anunciosVigentes(d.valoracion.vigentes)} '
                    '${t.faltanAnuncios(d.valoracion.faltan)}',
                  )
                : textoRango,
            siFalta: t.valoracionNoIncluida,
            sePuede: rango != null,
          ),
          if (rango != null && incluida(SeccionInforme.valoracion))
            _Aviso(t.avisoRangoCompleto(textoRango)),
          if (rango == null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => context.push(Rutas.anuncio()),
                icon: const Icon(Icons.add),
                label: Text(t.agregarAnuncio),
              ),
            ),
          if (d.fotos.isEmpty)
            ListTile(
              enabled: false,
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(t.seccionFotos),
              subtitle: Text(t.sinFotosGuardadas),
              contentPadding: EdgeInsets.zero,
            )
          else ...[
            seccion(
              SeccionInforme.fotos,
              t.seccionFotos,
              t.resumenFotos(elegidas, d.fotos.length),
            ),
            if (incluida(SeccionInforme.fotos)) ...[
              _Aviso(t.avisoFotos),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => setState(
                    () => _seleccion = s.con(
                      fotos: elegidas == d.fotos.length
                          ? const {}
                          : {for (final f in d.fotos) f.sha256},
                    ),
                  ),
                  child: Text(
                    elegidas == d.fotos.length ? t.quitarTodas : t.elegirTodas,
                  ),
                ),
              ),
              for (final f in d.fotos) ...[
                _FotoParaElegir(
                  foto: f,
                  elegida: s.fotos.contains(f.sha256),
                  alCambiar: (si) => setState(
                    () => _seleccion = s.con(
                      fotos: si
                          ? {...s.fotos, f.sha256}
                          : ({...s.fotos}..remove(f.sha256)),
                    ),
                  ),
                ),
                if (s.fotos.contains(f.sha256) && !f.esFactura)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 72),
                    child: CheckboxListTile(
                      value: s.facturas.contains(f.sha256),
                      onChanged: (v) => setState(
                        () => _seleccion = s.con(
                          facturas: v ?? false
                              ? {...s.facturas, f.sha256}
                              : ({...s.facturas}..remove(f.sha256)),
                        ),
                      ),
                      title: Text(t.esFactura),
                      subtitle: Text(t.esFacturaDetalle),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
              ],
            ],
          ],
          const SizedBox(height: 16),
          Text(t.ocultoPorPrivacidad, style: estilo.titleSmall),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(t.placaYVin),
            subtitle: Text(t.nuncaEnInforme),
            contentPadding: EdgeInsets.zero,
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(t.estacionesYDirecciones),
            subtitle: Text(t.nuncaEnInforme),
            contentPadding: EdgeInsets.zero,
          ),
          SwitchListTile(
            value: s.conNotas,
            onChanged: (v) => setState(() => _seleccion = s.con(conNotas: v)),
            title: Text(t.incluirNotasMantenimiento),
            subtitle: Text(t.notasSoloSiIncluyes),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 8),
          Text(t.informeAvisoPie, style: estilo.bodySmall),
          const SizedBox(height: 16),
          if (_preparando)
            Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(t.preparandoInforme)),
                ],
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: _vistaPrevia,
                  child: Text(t.vistaPrevia),
                ),
                FilledButton(onPressed: _exportar, child: Text(t.exportarPdf)),
              ],
            ),
        ],
      ),
    );
  }
}

/// Lo que hay que saber de una sección antes de compartirla. Aparece al
/// marcarla, y el lector de pantalla lo dice en ese momento.
class _Aviso extends StatelessWidget {
  const _Aviso(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(texto)),
        ],
      ),
    ),
  );
}

/// Se pide una vez por foto, no en cada redibujo.
final _fotoProvider = FutureProvider.autoDispose.family<Uint8List?, String>(
  (ref, sha256) => ref.watch(fotosProvider).leer(sha256),
);

class _FotoParaElegir extends ConsumerWidget {
  const _FotoParaElegir({
    required this.foto,
    required this.elegida,
    required this.alCambiar,
  });

  final FotoDeMoto foto;
  final bool elegida;
  final ValueChanged<bool> alCambiar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final imagen = ref.watch(_fotoProvider(foto.sha256));
    final etiqueta = (foto.esFactura ? t.facturaDe : t.fotoDe)(
      textoTipoRegistro(t, foto.tipo),
      Formato.fecha(foto.fecha),
    );
    return CheckboxListTile(
      value: elegida,
      onChanged: (v) => alCambiar(v ?? false),
      title: Text(etiqueta),
      contentPadding: EdgeInsets.zero,
      secondary: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: switch (imagen) {
            AsyncData(value: final bytes?) => Image.memory(
              bytes,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              cacheWidth: 168,
              errorBuilder: (_, _, _) => const _SinFoto(),
            ),
            AsyncLoading() => const SizedBox.square(dimension: 56),
            _ => const _SinFoto(),
          },
        ),
      ),
    );
  }
}

class _SinFoto extends StatelessWidget {
  const _SinFoto();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 56,
    child: Icon(Icons.broken_image_outlined),
  );
}
