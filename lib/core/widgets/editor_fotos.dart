import 'package:flutter/material.dart';

import '../../l10n/textos.g.dart';
import '../fotos.dart';
import 'miniatura.dart';

/// Las fotos de un registro, con los botones para agregar y quitar.
class EditorFotos extends StatefulWidget {
  const EditorFotos({
    required this.origen,
    required this.fotos,
    required this.alCambiar,
    super.key,
  });

  /// De dónde salen. Entrega las fotos ya sin datos personales.
  final Fotos origen;
  final List<Foto> fotos;
  final ValueChanged<List<Foto>> alCambiar;

  @override
  State<EditorFotos> createState() => _EditorFotosState();
}

class _EditorFotosState extends State<EditorFotos> {
  var _agregando = false;

  Future<void> _agregar(Future<List<Foto>> Function(Fotos) pedir) async {
    final t = Textos.of(context);
    final avisos = ScaffoldMessenger.of(context);
    setState(() => _agregando = true);
    try {
      final nuevas = await pedir(widget.origen);
      if (!mounted) return;
      final fotos = [...widget.fotos];
      for (final f in nuevas) {
        // La misma foto dos veces no aporta nada.
        if (fotos.every((x) => x.sha256 != f.sha256)) fotos.add(f);
      }
      widget.alCambiar(fotos);
    } on Object catch (e) {
      avisos
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              e is FotoNoAdmitida ? t.fotoNoAdmitida : t.fotoFallida,
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _agregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(t.fotos, style: Theme.of(context).textTheme.titleMedium),
        Text(t.fotosDetalle),
        if (widget.fotos.isNotEmpty)
          GaleriaFotos(
            origen: widget.origen,
            fotos: widget.fotos,
            alQuitar: (i) => widget.alCambiar([...widget.fotos]..removeAt(i)),
          ),
        if (_agregando) const LinearProgressIndicator(),
        OverflowBar(
          spacing: 8,
          overflowSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _agregando
                  ? null
                  : () => _agregar((f) async => [?await f.tomar()]),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(t.tomarFoto),
            ),
            OutlinedButton.icon(
              onPressed: _agregando ? null : () => _agregar((f) => f.elegir()),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(t.elegirFotos),
            ),
          ],
        ),
      ],
    );
  }
}

/// Las fotos en miniatura. Al tocar una se ve completa.
class GaleriaFotos extends StatelessWidget {
  const GaleriaFotos({
    required this.origen,
    required this.fotos,
    this.alQuitar,
    super.key,
  });

  final Fotos origen;
  final List<Foto> fotos;
  final ValueChanged<int>? alQuitar;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (i, f) in fotos.indexed)
        Miniatura(
          key: ValueKey(f.sha256),
          bytes: origen.leer(f.sha256),
          etiqueta: Textos.of(context).fotoN(i + 1),
          alQuitar: alQuitar == null ? null : () => alQuitar!(i),
        ),
    ],
  );
}
