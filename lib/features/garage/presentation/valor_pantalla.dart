import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/avisos.dart';
import '../../../core/widgets/campos.dart';
import '../../../l10n/textos.g.dart';
import '../domain/moto.dart';

/// Lo que costó la moto y lo que vale hoy. Todo es opcional.
class ValorPantalla extends ConsumerStatefulWidget {
  const ValorPantalla(this.actual, {super.key});
  final ValorDeMoto actual;

  @override
  ConsumerState<ValorPantalla> createState() => _ValorPantallaState();
}

class _ValorPantallaState extends ConsumerState<ValorPantalla> {
  static TextEditingController _campo(num? valor) =>
      TextEditingController(text: valor == null ? null : Formato.exacto(valor));
  static double? _pesos(int? centesimas) =>
      centesimas == null ? null : deCentesimas(centesimas).toDouble();

  late final _precio = _campo(_pesos(widget.actual.precio));
  late final _odometro = _campo(switch (widget.actual.lecturaCompraM) {
    null => null,
    final m => metrosAKm(m),
  });
  late final _valor = _campo(_pesos(widget.actual.actual));
  late final _controles = [_precio, _odometro, _valor];
  late Fecha? _fecha = widget.actual.compradaEl;
  var _guardando = false;

  @override
  void dispose() {
    for (final c in _controles) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _hayIlegibles => _controles.any(
    (c) => c.text.trim().isNotEmpty && leerGrande(c.text) == null,
  );

  Future<void> _guardar() async {
    if (_hayIlegibles) return;
    int? centesimas(TextEditingController c) => switch (leerGrande(c.text)) {
      null => null,
      final leido => aCentesimas(leido.valor),
    };
    setState(() => _guardando = true);
    try {
      final entorno = await ref.read(entornoProvider.future);
      final deshacer = await entorno.motos.guardarValor(
        ref.read(motoActivaProvider).value!.id,
        ValorDeMoto(
          compradaEl: _fecha,
          precio: centesimas(_precio),
          lecturaCompraM: switch (leerGrande(_odometro.text)) {
            null => null,
            final leido => kmAMetros(leido.valor),
          },
          actual: centesimas(_valor),
          actualEl: ref.read(hoyProvider)(),
        ),
      );
      if (!mounted) return;
      avisarConDeshacer(context, Textos.of(context).cambioGuardado, deshacer);
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(_controles),
    builder: (context, _) {
      final t = Textos.of(context);
      return PantallaFormulario(
        titulo: t.compraYValor,
        boton: t.guardar,
        alConfirmar: _guardando ? null : _guardar,
        porRevisar: _hayIlegibles,
        campos: [
          Text(t.compraYValorDetalle),
          CampoNumero(
            control: _precio,
            etiqueta: t.precioDeCompra,
            leer: leerGrande,
            prefijo: r'$ ',
            ayuda: t.precioDeCompraAyuda,
          ),
          CampoFecha(
            etiqueta: t.fechaDeCompra,
            fecha: _fecha,
            hasta: ref.read(hoyProvider)(),
            alCambiar: (f) => setState(() => _fecha = f),
            alQuitar: () => setState(() => _fecha = null),
          ),
          CampoNumero(
            control: _odometro,
            etiqueta: t.odometroDeCompra,
            leer: leerGrande,
            sufijo: 'km',
            ayuda: t.odometroDeCompraAyuda,
          ),
          CampoNumero(
            control: _valor,
            etiqueta: t.valorActual,
            leer: leerGrande,
            prefijo: r'$ ',
            ayuda: t.valorActualAyuda,
          ),
        ],
      );
    },
  );
}
