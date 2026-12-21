import 'package:flutter/material.dart';

/// Encabezado de un grupo dentro de una lista.
class TituloDeLista extends StatelessWidget {
  const TituloDeLista(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Semantics(
      header: true,
      child: Text(texto, style: Theme.of(context).textTheme.titleSmall),
    ),
  );
}
