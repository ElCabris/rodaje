import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../l10n/textos.g.dart';

/// Una foto guardada. Al tocarla se ve completa.
class Miniatura extends StatefulWidget {
  const Miniatura({
    required this.bytes,
    required this.etiqueta,
    this.alQuitar,
    super.key,
  });

  /// `null` si la foto no está, por ejemplo porque no venía en un respaldo.
  final Future<Uint8List?> bytes;

  /// Lo que lee el lector de pantalla.
  final String etiqueta;
  final VoidCallback? alQuitar;

  @override
  State<Miniatura> createState() => _MiniaturaState();
}

class _MiniaturaState extends State<Miniatura> {
  var _leida = false;
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    widget.bytes.then<Uint8List?>((b) => b, onError: (Object _) => null).then((
      b,
    ) {
      if (mounted) {
        setState(() {
          _leida = true;
          _bytes = b;
        });
      }
    });
  }

  void _ver() => Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(widget.etiqueta)),
        body: InteractiveViewer(
          maxScale: 6,
          child: Center(child: _imagen(BoxFit.contain, completa: true)),
        ),
      ),
    ),
  );

  Widget _imagen(BoxFit ajuste, {int? ancho, bool completa = false}) =>
      switch (_bytes) {
        final bytes? => Image.memory(
          bytes,
          fit: ajuste,
          cacheWidth: ancho,
          semanticLabel: widget.etiqueta,
          errorBuilder: (context, _, _) => _Perdida(conTexto: completa),
        ),
        null => _Perdida(conTexto: completa),
      };

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    return SizedBox.square(
      dimension: 112,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            label: _leida && _bytes == null
                ? '${widget.etiqueta}. ${t.fotoPerdida}'
                : widget.etiqueta,
            image: true,
            button: true,
            excludeSemantics: true,
            onTap: _leida ? _ver : null,
            child: Material(
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(8),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: InkWell(
                onTap: _leida ? _ver : null,
                child: _leida
                    ? _imagen(BoxFit.cover, ancho: 336)
                    : const SizedBox(),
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

/// La foto no está, por ejemplo porque no venía en un respaldo, o no se puede
/// leer. En la miniatura no cabe el texto: solo lo dice el lector de pantalla.
class _Perdida extends StatelessWidget {
  const _Perdida({required this.conTexto});

  final bool conTexto;

  @override
  Widget build(BuildContext context) {
    final texto = Textos.of(context).fotoPerdida;
    return Center(
      child: conTexto
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.broken_image_outlined),
                  Text(texto, textAlign: TextAlign.center),
                ],
              ),
            )
          : const Icon(Icons.broken_image_outlined),
    );
  }
}
