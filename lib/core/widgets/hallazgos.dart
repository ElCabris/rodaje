import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

import '../../l10n/textos.g.dart';
import '../formato.dart';

String textoHallazgo(Textos t, Codigo codigo) => switch (codigo) {
  Codigo.v2 => t.hallazgoFechaFutura,
  Codigo.v3 => t.hallazgoNegativo,
  Codigo.v5 => t.hallazgoVolumen,
  Codigo.v6 => t.hallazgoTanque,
  Codigo.v7 => t.hallazgoTotal,
  Codigo.v8 => t.hallazgoPrecio,
  Codigo.l1 => t.hallazgoRetrocede,
  Codigo.l2 => t.hallazgoSinAvance,
  Codigo.l3 => t.hallazgoSalto,
  Codigo.l6 => t.hallazgoRepetido,
  Codigo.t3 => t.hallazgoVuelta,
};

/// Lo que se encontró al revisar un registro. Se distingue por icono y texto,
/// no solo por color.
class ListaHallazgos extends StatelessWidget {
  const ListaHallazgos(this.hallazgos, {this.alCambiarTablero, super.key});
  final List<Hallazgo> hallazgos;

  /// Se ofrece cuando un tablero nuevo explicaría la lectura.
  final VoidCallback? alCambiarTablero;

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final colores = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        for (final h in hallazgos) ...[
          Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Icon(
                  h.bloquea ? Icons.block : Icons.warning_amber,
                  size: 20,
                  color: h.bloquea ? colores.error : colores.tertiary,
                ),
                Expanded(child: Text(textoHallazgo(t, h.codigo))),
              ],
            ),
          ),
          if (alCambiarTablero != null &&
              (h.arreglos.contains(Arreglo.registrarCambioDeTablero) ||
                  h.arreglos.contains(Arreglo.registrarVueltaDelContador)))
            TextButton.icon(
              onPressed: alCambiarTablero,
              icon: const Icon(Icons.speed),
              label: Text(t.cambieElTablero),
            ),
        ],
      ],
    );
  }
}

/// «+195 km desde el registro anterior», para comprobar la lectura a ojo.
String? textoAvance(Textos t, {int? totalM, int? anteriorM}) =>
    totalM == null || anteriorM == null || totalM < anteriorM
    ? null
    : t.desdeLaUltima(Formato.km(totalM - anteriorM));

/// Pide confirmar lo que es raro pero posible.
Future<bool> confirmarAdvertencias(
  BuildContext context,
  List<Hallazgo> advertencias,
) async {
  if (advertencias.isEmpty) return true;
  final t = Textos.of(context);
  final si = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: Text(t.revisaAntesDeGuardar),
      content: ListaHallazgos(advertencias),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(t.cancelar),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(t.guardarDeTodosModos),
        ),
      ],
    ),
  );
  return si ?? false;
}
