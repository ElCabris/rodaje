import 'package:flutter/material.dart';

/// Un concepto y su valor en la misma línea, con cifras alineadas. Se lee como
/// una sola cosa. Si no caben juntos, como con el texto al 200 %, el valor
/// baja a la línea siguiente.
class Renglon extends StatelessWidget {
  const Renglon(this.concepto, this.valor, {super.key, this.fuerte = false});
  final String concepto;
  final String valor;
  final bool fuerte;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: DefaultTextStyle.merge(
        style: TextStyle(fontWeight: fuerte ? FontWeight.w600 : null),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          children: [
            Text(concepto),
            Text(
              valor,
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
