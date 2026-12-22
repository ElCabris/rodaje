import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/avisos.dart';
import '../../../core/widgets/campos.dart';
import '../../../core/widgets/hallazgos.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_documentos.dart';
import '../../../rutas.dart';
import '../domain/documentos.dart';

/// Registra o corrige una multa y su estado. Pagada anota lo pagado en los
/// gastos; impugnada o anulada no suma nada.
class MultaPantalla extends ConsumerStatefulWidget {
  const MultaPantalla({this.id, super.key});
  final String? id;

  @override
  ConsumerState<MultaPantalla> createState() => _MultaPantallaState();
}

class _MultaPantallaState extends ConsumerState<MultaPantalla> {
  final _motivo = TextEditingController();
  final _referencia = TextEditingController();
  final _valor = TextEditingController();
  final _nota = TextEditingController();
  final _pagado = TextEditingController();
  late final _controles = [_motivo, _referencia, _valor, _nota, _pagado];

  late Fecha _fecha = ref.read(hoyProvider)();
  var _estado = EstadoMulta.pendiente;
  late Fecha _fechaPago = ref.read(hoyProvider)();
  Multa? _antes;
  var _intentado = false;
  var _guardando = false;

  @override
  void initState() {
    super.initState();
    if (widget.id case final id?) {
      // Espera la lista si todavía no llegó; después no pisa lo que se escribe.
      ref.listenManual(multasProvider, (_, multas) {
        final m = multas.value?.where((m) => m.id == id).firstOrNull;
        if (m != null && _antes == null) setState(() => _cargar(m));
      }, fireImmediately: true);
    }
  }

  void _cargar(Multa m) {
    _antes = m;
    _fecha = m.fecha;
    _motivo.text = m.motivo ?? '';
    _referencia.text = m.referencia ?? '';
    if (m.valor case final v?) _valor.text = Formato.exacto(deCentesimas(v));
    _nota.text = m.nota ?? '';
    _estado = m.estado;
    _fechaPago = m.fechaPago ?? ref.read(hoyProvider)();
    if (m.pago case final p?) {
      _pagado.text = Formato.exacto(deCentesimas(p.importe));
    }
  }

  @override
  void dispose() {
    for (final c in _controles) {
      c.dispose();
    }
    super.dispose();
  }

  static int? _pesos(TextEditingController c) => switch (leerGrande(c.text)) {
    null => null,
    final l => aCentesimas(l.valor),
  };

  BorradorMulta get _borrador => BorradorMulta(
    fecha: _fecha,
    motivo: _motivo.text,
    referencia: _referencia.text,
    valor: _pesos(_valor),
    nota: _nota.text,
  );

  /// Lo pagado, si cambia. Una multa que sigue pagada con el mismo pago no
  /// toca los gastos.
  bool get _cambiaElPago {
    final antes = _antes;
    if (_estado != EstadoMulta.pagada) return false;
    return antes == null ||
        antes.estado != EstadoMulta.pagada ||
        antes.fechaPago != _fechaPago ||
        antes.pago?.importe != _pesos(_pagado);
  }

  PagoNuevo? _pago() {
    if (!_cambiaElPago) return null;
    final importe = _pesos(_pagado);
    final linea = ref.watch(lineaProvider).value;
    final tableros = ref.watch(tablerosProvider).value;
    if (importe == null || linea == null || tableros == null) return null;
    final motivo = _motivo.text.trim();
    return revisarPago(
      gastoDeMulta(
        fecha: _fechaPago,
        importe: importe,
        descripcion: motivo.isEmpty
            ? Textos.of(context).multa
            : '${Textos.of(context).multa} $motivo',
      ),
      hoy: ref.watch(hoyProvider)(),
      linea: linea,
      tableros: tableros,
    );
  }

  bool get _pagoAntes => _estado == EstadoMulta.pagada && _fechaPago < _fecha;

  bool _sePuedeGuardar(PagoNuevo? pago) =>
      !_pagoAntes &&
      (!_cambiaElPago || (pago?.revision.sePuedeGuardar ?? false));

  CambioDeEstado? _cambio(PagoNuevo? pago) {
    final antes = _antes;
    if (antes == null && _estado == EstadoMulta.pendiente) return null;
    if (antes != null && antes.estado == _estado && !_cambiaElPago) {
      return null;
    }
    return (estado: _estado, pago: pago);
  }

  Future<void> _guardar(PagoNuevo? pago) async {
    setState(() => _intentado = true);
    if (!_sePuedeGuardar(pago)) return;
    if (pago != null &&
        !await confirmarAdvertencias(context, pago.revision.advertencias)) {
      return;
    }
    if (!mounted) return;
    final t = Textos.of(context);
    setState(() => _guardando = true);
    try {
      final repo = (await ref.read(entornoProvider.future)).documentos;
      final cambio = _cambio(pago);
      if (widget.id case final id?) {
        final deshacer = await repo.editarMulta(id, _borrador, estado: cambio);
        if (!mounted) return;
        avisarConDeshacer(context, t.cambioGuardado, deshacer);
      } else {
        final id = await repo.guardarMulta(
          ref.read(motoActivaProvider).value!.id,
          _borrador,
          estado: cambio,
        );
        if (!mounted) return;
        avisarConDeshacer(context, t.multaGuardada, () => repo.borrarMulta(id));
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
        title: Text(t.multaBorrarPregunta),
        content: Text(t.multaBorrarDetalle),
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
    final deshacer = await repo.borrarMulta(widget.id!);
    if (!mounted) return;
    avisarConDeshacer(context, t.multaBorrada, deshacer);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(_controles),
    builder: (context, _) => _formulario(context),
  );

  Widget _formulario(BuildContext context) {
    final t = Textos.of(context);
    if (widget.id != null && _antes == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final hoy = ref.read(hoyProvider)();
    final pago = _pago();
    return PantallaFormulario(
      titulo: widget.id == null ? t.multaRegistrar : t.multa,
      boton: t.guardar,
      alConfirmar: _guardando ? null : () => _guardar(pago),
      porRevisar: _intentado && !_sePuedeGuardar(pago),
      acciones: [
        if (widget.id != null)
          IconButton(
            tooltip: t.borrar,
            onPressed: _borrar,
            icon: const Icon(Icons.delete_outline),
          ),
      ],
      campos: [
        CampoFecha(
          etiqueta: t.multaFecha,
          fecha: _fecha,
          hasta: hoy,
          alCambiar: (f) => setState(() => _fecha = f),
        ),
        CampoTexto(control: _motivo, etiqueta: t.multaMotivo),
        CampoNumero(
          control: _valor,
          etiqueta: t.multaValor,
          leer: leerGrande,
          prefijo: r'$ ',
        ),
        CampoTexto(
          control: _referencia,
          etiqueta: t.multaNumero,
          ayuda: t.docPrivado,
        ),
        CampoTexto(
          control: _nota,
          etiqueta: t.nota,
          ayuda: t.docPrivado,
          lineas: 3,
        ),
        Text(t.multaEstado, style: Theme.of(context).textTheme.titleSmall),
        Wrap(
          spacing: 8,
          children: [
            for (final e in EstadoMulta.values)
              ChoiceChip(
                label: Text(textoEstadoMulta(t, e)),
                selected: _estado == e,
                onSelected: (_) => setState(() {
                  _estado = e;
                  if (e == EstadoMulta.pagada && _pagado.text.isEmpty) {
                    _pagado.text = _valor.text;
                  }
                }),
              ),
          ],
        ),
        if (_estado == EstadoMulta.impugnada || _estado == EstadoMulta.anulada)
          Text(t.multaSinDinero, style: Theme.of(context).textTheme.bodySmall),
        if (_estado == EstadoMulta.pagada) ...[
          CampoNumero(
            control: _pagado,
            etiqueta: t.multaCuantoPagaste,
            leer: leerGrande,
            prefijo: r'$ ',
            error: _intentado && _pesos(_pagado) == null ? t.obligatorio : null,
          ),
          CampoFecha(
            etiqueta: t.docFechaPago,
            fecha: _fechaPago,
            hasta: hoy,
            error: _pagoAntes ? t.multaPagoAntes : null,
            alCambiar: (f) => setState(() => _fechaPago = f),
          ),
          if (pago != null && pago.revision.hallazgos.isNotEmpty)
            ListaHallazgos(
              pago.revision.hallazgos,
              alCambiarTablero: () => context.push(Rutas.cambioTablero),
            ),
        ],
      ],
    );
  }
}
