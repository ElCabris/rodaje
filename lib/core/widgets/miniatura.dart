import 'dart:io';

import 'package:flutter/material.dart';

import '../../l10n/textos.g.dart';

/// Una foto guardada. Al tocarla se ve completa.
class Miniatura extends StatefulWidget {
  const Miniatura({
    required this.ruta,
    required this.etiqueta,
    this.alQuitar,
    super.key,
  });

  final Future<String> ruta;

  /// Lo que lee el lector de pantalla.
  final String etiqueta;
  final VoidCallback? alQuitar;

  @override
  State<Miniatura> createState() => _MiniaturaState();
}

class _MiniaturaState extends State<Miniatura> {
  String? _ruta;

  @override
  void initState() {
    super.initState();
    widget.ruta.then((r) {
      if (mounted) setState(() => _ruta = r);
    });
  }

  void _ver() => Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(widget.etiqueta)),
        body: InteractiveViewer(
          maxScale: 6,
          child: Center(child: _imagen(BoxFit.contain)),
        ),
      ),
    ),
  );

  Widget _imagen(BoxFit ajuste, {int? ancho}) => Image.file(
    File(_ruta!),
    fit: ajuste,
    cacheWidth: ancho,
    semanticLabel: widget.etiqueta,
    // El archivo pudo no venir en un respaldo.
    errorBuilder: (context, _, _) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.broken_image_outlined),
          Text(Textos.of(context).fotoPerdida, textAlign: TextAlign.center),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    return SizedBox.square(
      dimension: 112,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            label: widget.etiqueta,
            image: true,
            button: true,
            excludeSemantics: true,
            onTap: _ruta == null ? null : _ver,
            child: Material(
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(8),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: InkWell(
                onTap: _ruta == null ? null : _ver,
                child: _ruta == null
                    ? const SizedBox()
                    : _imagen(BoxFit.cover, ancho: 336),
              ),
            ),
          ),
          if (widget.alQuitar case final quitar?)
            Align(
              alignment: Alignment.topRight,
              child: IconButton.filledTonal(
                tooltip: t.quitarFoto,
                onPressed: quitar,
                icon: const Icon(Icons.close),
              ),
            ),
        ],
      ),
    );
  }
}
