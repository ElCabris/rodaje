import 'package:flutter/material.dart';

typedef Barra = ({String nombre, num valor, String texto});

/// Barras horizontales para comparar importes. El valor va escrito junto a cada
/// una, así que no hace falta distinguir colores ni medir a ojo.
class Barras extends StatelessWidget {
  const Barras(this.filas, {super.key});
  final List<Barra> filas;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final mayor = filas.fold<num>(0, (m, f) => f.valor > m ? f.valor : m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final f in filas)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              MergeSemantics(
                child: Row(
                  spacing: 8,
                  children: [
                    Expanded(child: Text(f.nombre)),
                    Text(
                      f.texto,
                      style: const TextStyle(
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              // Un reembolso puede dejar un grupo en negativo: no hay barra.
              FractionallySizedBox(
                widthFactor: mayor <= 0 || f.valor <= 0 ? 0 : f.valor / mayor,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
