import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/avisos.dart';
import '../../../core/widgets/campos.dart';
import '../../../l10n/textos.g.dart';
import '../domain/anuncios.dart';

/// Anotar o corregir un anuncio. Sin [id], uno nuevo.
class AnuncioPantalla extends ConsumerWidget {
  const AnuncioPantalla({super.key, this.id});
  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) return const _Formulario(null);
    final anuncios = ref.watch(anunciosProvider).value;
    if (anuncios == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final anuncio = anuncios.where((a) => a.id == id).firstOrNull;
    // Borrado mientras tanto: no hay nada que corregir.
    if (anuncio == null) return const _Formulario(null);
    return _Formulario(anuncio);
  }
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario(this.anuncio);
  final Anuncio? anuncio;

  @override
  ConsumerState<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends ConsumerState<_Formulario> {
  static TextEditingController _campo(num? valor) =>
      TextEditingController(text: valor == null ? null : Formato.exacto(valor));

  late final _precio = _campo(switch (widget.anuncio?.precio) {
    null => null,
    final c => deCentesimas(c),
  });
  late final _anio = TextEditingController(
    text: widget.anuncio?.anio?.toString(),
  );
  late final _km = _campo(switch (widget.anuncio?.odometroM) {
    null => null,
    final m => metrosAKm(m),
  });
  late final _fuente = TextEditingController(text: widget.anuncio?.fuente);
  late final _controles = [_precio, _anio, _km, _fuente];
  late Fecha _visto = widget.anuncio?.vistoEl ?? ref.read(hoyProvider)();
  var _intentado = false;
  var _guardando = false;

  @override
  void dispose() {
    for (final c in _controles) {
      c.dispose();
    }
    super.dispose();
  }

  bool _ilegible(TextEditingController c) =>
      c.text.trim().isNotEmpty && leerGrande(c.text) == null;

  bool get _hayIlegibles => [_precio, _anio, _km].any(_ilegible);

  DatosAnuncio get _datos => DatosAnuncio(
    vistoEl: _visto,
    precio: switch (leerGrande(_precio.text)) {
      null => null,
      final x => aCentesimas(x.valor),
    },
    fuente: _fuente.text,
    anio: leerGrande(_anio.text)?.valor.round(),
    odometroM: switch (leerGrande(_km.text)) {
      null => null,
      final x => kmAMetros(x.valor),
    },
  );

  Future<void> _guardar() async {
    final t = Textos.of(context);
    setState(() => _intentado = true);
    final datos = _datos;
    if (_hayIlegibles || datos.errores(ref.read(hoyProvider)()).isNotEmpty) {
      return;
    }
    setState(() => _guardando = true);
    try {
      final repo = (await ref.read(entornoProvider.future)).anuncios;
      final Future<void> Function() deshacer;
      if (widget.anuncio case final a?) {
        deshacer = await repo.corregir(a.id, datos);
      } else {
        final moto = ref.read(motoActivaProvider).value!;
        final id = await repo.agregar(moto.id, datos);
        deshacer = () => repo.borrar(id);
      }
      if (!mounted) return;
      avisarConDeshacer(context, t.cambioGuardado, deshacer);
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _borrar() async {
    final t = Textos.of(context);
    final repo = (await ref.read(entornoProvider.future)).anuncios;
    final deshacer = await repo.borrar(widget.anuncio!.id);
    if (!mounted) return;
    avisarConDeshacer(context, t.anuncioBorrado, deshacer);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(_controles),
    builder: (context, _) {
      final t = Textos.of(context);
      final errores = _intentado
          ? _datos.errores(ref.read(hoyProvider)())
          : const <ErrorAnuncio>{};
      return PantallaFormulario(
        titulo: t.anuncio,
        boton: t.guardar,
        alConfirmar: _guardando ? null : _guardar,
        porRevisar: _hayIlegibles,
        acciones: [
          if (widget.anuncio != null)
            IconButton(
              tooltip: t.borrarAnuncio,
              icon: const Icon(Icons.delete_outline),
              onPressed: _borrar,
            ),
        ],
        campos: [
          CampoNumero(
            control: _precio,
            etiqueta: t.precioPedido,
            leer: leerGrande,
            prefijo: r'$ ',
            autofoco: widget.anuncio == null,
            error: errores.contains(ErrorAnuncio.precio)
                ? t.escribePrecio
                : null,
          ),
          CampoFecha(
            etiqueta: t.vistoEl,
            fecha: _visto,
            hasta: ref.read(hoyProvider)(),
            alCambiar: (f) => setState(() => _visto = f),
            error: errores.contains(ErrorAnuncio.futuro)
                ? t.fechaNoFutura
                : null,
          ),
          CampoNumero(
            control: _anio,
            etiqueta: t.anioDelModelo,
            leer: leerGrande,
            ayuda: t.opcional,
            error: errores.contains(ErrorAnuncio.anio)
                ? t.anioFueraDeRango
                : null,
          ),
          CampoNumero(
            control: _km,
            etiqueta: t.kilometrajeDelAnuncio,
            leer: leerGrande,
            sufijo: 'km',
            ayuda: t.opcional,
          ),
          CampoTexto(
            control: _fuente,
            etiqueta: t.dondeLoViste,
            ayuda: t.dondeLoVisteAyuda,
            error: errores.contains(ErrorAnuncio.fuente)
                ? t.escribeDonde
                : null,
          ),
        ],
      );
    },
  );
}
