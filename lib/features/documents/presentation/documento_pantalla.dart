import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/fotos.dart';
import '../../../core/widgets/avisos.dart';
import '../../../core/widgets/campos.dart';
import '../../../core/widgets/editor_fotos.dart';
import '../../../core/widgets/hallazgos.dart';
import '../../../l10n/textos.g.dart';
import '../../../rutas.dart';
import '../domain/documentos.dart';

/// Registra, renueva o corrige un documento. Sin [id], uno nuevo de [tipo]; si
/// ya hay otros del mismo, propone empezar cuando vence el último.
class DocumentoPantalla extends ConsumerStatefulWidget {
  const DocumentoPantalla({this.id, this.tipo, this.nombre, super.key});
  final String? id;
  final String? tipo;

  /// Nombre de un documento propio que se renueva.
  final String? nombre;

  @override
  ConsumerState<DocumentoPantalla> createState() => _DocumentoPantallaState();
}

class _DocumentoPantallaState extends ConsumerState<DocumentoPantalla> {
  final _nombre = TextEditingController();
  final _entidad = TextEditingController();
  final _referencia = TextEditingController();
  final _nota = TextEditingController();
  final _importe = TextEditingController();
  late final _controles = [_nombre, _entidad, _referencia, _nota, _importe];

  late String _tipo = widget.tipo ?? codigoDocumentoPropio;
  Fecha? _desde;
  Fecha? _vence;

  /// Mientras el usuario no lo cambie, el vencimiento sigue al inicio.
  var _venceTocado = false;
  var _fotos = <Foto>[];
  var _pagar = false;
  Fecha? _fechaPago;
  var _cargado = false;
  var _intentado = false;
  var _guardando = false;

  @override
  void initState() {
    super.initState();
    _nombre.text = widget.nombre ?? '';
    if (widget.id case final id?) {
      _cargar(id);
    } else {
      _proponer();
    }
  }

  TipoDocumento? get _delPerfil =>
      ref.read(perfilRegionalProvider).documento(_tipo);

  void _proponer() {
    final hoy = ref.read(hoyProvider)();
    final clave = BorradorDocumento(tipo: _tipo, nombrePropio: _nombre.text);
    final anteriores = [
      for (final d in ref.read(documentosProvider).value ?? const <Documento>[])
        if (d.clave == _claveDe(clave)) d,
    ];
    final siguiente = anteriores.lastOrNull?.vence?.masDias(1);
    // Renovar antes de tiempo empieza donde termina el anterior; si ya venció
    // hace rato, hoy.
    _desde = siguiente != null && siguiente >= hoy ? siguiente : hoy;
    _vence = _propuesto(_desde);
    _fechaPago = hoy;
    _cargado = true;
  }

  static String _claveDe(BorradorDocumento b) => Documento(
    id: '',
    motoId: '',
    tipo: b.tipo,
    nombrePropio: b.nombrePropio,
  ).clave;

  Fecha? _propuesto(Fecha? desde) =>
      switch ((desde, _delPerfil?.vigenciaMeses)) {
        (final d?, final meses?) => vencimientoPropuesto(d, meses),
        _ => null,
      };

  Future<void> _cargar(String id) async {
    final entorno = await ref.read(entornoProvider.future);
    final b = await entorno.documentos.leer(id);
    if (!mounted) return;
    setState(() {
      _tipo = b.tipo;
      _nombre.text = b.nombrePropio ?? '';
      _desde = b.desde;
      _vence = b.vence;
      _venceTocado = true;
      _entidad.text = b.entidad ?? '';
      _referencia.text = b.referencia ?? '';
      _nota.text = b.nota ?? '';
      _fotos = b.fotos;
      _fechaPago = ref.read(hoyProvider)();
      _cargado = true;
    });
  }

  @override
  void dispose() {
    for (final c in _controles) {
      c.dispose();
    }
    super.dispose();
  }

  Documento? get _guardado => widget.id == null
      ? null
      : ref
            .watch(documentosProvider)
            .value
            ?.where((d) => d.id == widget.id)
            .firstOrNull;

  BorradorDocumento get _borrador => BorradorDocumento(
    tipo: _tipo,
    nombrePropio: _nombre.text,
    desde: _desde,
    vence: _vence,
    entidad: _entidad.text,
    referencia: _referencia.text,
    nota: _nota.text,
    fotos: _fotos,
  );

  String get _nombreVisible =>
      _delPerfil?.nombre ??
      (_nombre.text.trim().isEmpty
          ? Textos.of(context).docOtro
          : _nombre.text.trim());

  int? get _importeLeido => switch (leerGrande(_importe.text)) {
    null => null,
    final l => aCentesimas(l.valor),
  };

  /// El pago revisado como cualquier gasto. `null` si no se anota o faltan datos.
  PagoNuevo? _pago() {
    if (!_pagar || _guardado?.pago != null) return null;
    final importe = _importeLeido;
    final linea = ref.watch(lineaProvider).value;
    final tableros = ref.watch(tablerosProvider).value;
    if (importe == null || linea == null || tableros == null) return null;
    return revisarPago(
      gastoDeDocumento(
        _borrador,
        fecha: _fechaPago!,
        importe: importe,
        categoria: _delPerfil?.categoria ?? categoriaDocumentoPropio,
        descripcion: _nombreVisible,
      ),
      hoy: ref.watch(hoyProvider)(),
      linea: linea,
      tableros: tableros,
    );
  }

  bool _sePuedeGuardar(Set<FaltaEnDocumento> faltan, PagoNuevo? pago) =>
      faltan.isEmpty &&
      (!_pagar ||
          _guardado?.pago != null ||
          (pago?.revision.sePuedeGuardar ?? false));

  Future<void> _guardar(Set<FaltaEnDocumento> faltan, PagoNuevo? pago) async {
    setState(() => _intentado = true);
    if (!_sePuedeGuardar(faltan, pago)) return;
    if (pago != null &&
        !await confirmarAdvertencias(context, pago.revision.advertencias)) {
      return;
    }
    if (!mounted) return;
    final t = Textos.of(context);
    setState(() => _guardando = true);
    try {
      final repo = (await ref.read(entornoProvider.future)).documentos;
      if (widget.id case final id?) {
        final deshacer = await repo.editar(id, _borrador, pago: pago);
        if (!mounted) return;
        avisarConDeshacer(context, t.cambioGuardado, deshacer);
      } else {
        final id = await repo.guardar(
          ref.read(motoActivaProvider).value!.id,
          _borrador,
          pago: pago,
        );
        if (!mounted) return;
        avisarConDeshacer(context, t.docGuardado, () => repo.borrar(id));
      }
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _borrar() async {
    final t = Textos.of(context);
    final seguro = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: Text(t.docBorrarPregunta),
        content: Text(t.docBorrarDetalle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: Text(t.cancelar),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: Text(t.borrar),
          ),
        ],
      ),
    );
    if (seguro != true || !mounted) return;
    final repo = (await ref.read(entornoProvider.future)).documentos;
    final deshacer = await repo.borrar(widget.id!);
    if (!mounted) return;
    avisarConDeshacer(context, t.docBorrado, deshacer);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(_controles),
    builder: (context, _) => _formulario(context),
  );

  Widget _formulario(BuildContext context) {
    final t = Textos.of(context);
    if (!_cargado) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final propio = _delPerfil == null;
    final faltan = revisarDocumento(_borrador);
    final pago = _pago();
    final pagoGuardado = _guardado?.pago;
    String? error(FaltaEnDocumento f, String texto) =>
        _intentado && faltan.contains(f) ? texto : null;

    return PantallaFormulario(
      titulo: _nombreVisible,
      boton: t.guardar,
      alConfirmar: _guardando ? null : () => _guardar(faltan, pago),
      porRevisar: _intentado && !_sePuedeGuardar(faltan, pago),
      acciones: [
        if (widget.id != null)
          IconButton(
            tooltip: t.borrar,
            onPressed: _borrar,
            icon: const Icon(Icons.delete_outline),
          ),
      ],
      campos: [
        if (propio && _tipo == codigoDocumentoPropio)
          CampoTexto(
            control: _nombre,
            etiqueta: t.docNombre,
            error: error(FaltaEnDocumento.nombre, t.obligatorio),
          ),
        CampoFecha(
          etiqueta: t.docDesde,
          fecha: _desde,
          alQuitar: () => setState(() => _desde = null),
          alCambiar: (f) => setState(() {
            _desde = f;
            if (!_venceTocado) _vence = _propuesto(f) ?? _vence;
          }),
        ),
        Text(t.docDesdeAyuda, style: Theme.of(context).textTheme.bodySmall),
        CampoFecha(
          etiqueta: t.docVence,
          fecha: _vence,
          error:
              error(FaltaEnDocumento.venceAntes, t.docVenceAntes) ??
              error(FaltaEnDocumento.fecha, t.docFaltaFecha),
          alQuitar: () => setState(() {
            _vence = null;
            _venceTocado = true;
          }),
          alCambiar: (f) => setState(() {
            _vence = f;
            _venceTocado = true;
          }),
        ),
        Text(t.docVenceAyuda, style: Theme.of(context).textTheme.bodySmall),
        CampoTexto(
          control: _entidad,
          etiqueta: switch (_tipo) {
            'soat' => t.docAseguradora,
            'rtm' => t.docCda,
            _ => t.docEntidad,
          },
        ),
        CampoTexto(
          control: _referencia,
          etiqueta: t.docNumero,
          ayuda: t.docPrivado,
        ),
        CampoTexto(
          control: _nota,
          etiqueta: t.nota,
          ayuda: t.docPrivado,
          lineas: 3,
        ),
        EditorFotos(
          origen: ref.read(fotosProvider),
          fotos: _fotos,
          alCambiar: (f) => setState(() => _fotos = f),
        ),
        if (pagoGuardado != null)
          Text(
            t.docPagado(
              Formato.dinero(pagoGuardado.importe),
              Formato.fecha(pagoGuardado.fecha),
            ),
          )
        else ...[
          SwitchListTile(
            value: _pagar,
            onChanged: (v) => setState(() => _pagar = v),
            title: Text(t.docAnotarPago),
            subtitle: Text(t.docAnotarPagoDetalle),
            contentPadding: EdgeInsets.zero,
          ),
          if (_pagar) ...[
            CampoNumero(
              control: _importe,
              etiqueta: t.cuantoFue,
              leer: leerGrande,
              prefijo: r'$ ',
              error: _intentado && _importeLeido == null ? t.obligatorio : null,
            ),
            CampoFecha(
              etiqueta: t.docFechaPago,
              fecha: _fechaPago,
              hasta: ref.read(hoyProvider)(),
              alCambiar: (f) => setState(() => _fechaPago = f),
            ),
            if (pago != null && pago.revision.hallazgos.isNotEmpty)
              ListaHallazgos(
                pago.revision.hallazgos,
                alCambiarTablero: () => context.push(Rutas.cambioTablero),
              ),
          ],
        ],
      ],
    );
  }
}
