import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../composicion.dart';
import '../../../l10n/textos.g.dart';

/// El PDF ya generado, el mismo que se guarda o se comparte desde aquí.
class InformeVistaPrevia extends ConsumerWidget {
  const InformeVistaPrevia({
    required this.pdf,
    required this.nombre,
    super.key,
  });

  final Uint8List pdf;
  final String nombre;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.vistaPrevia),
        actions: [
          IconButton(
            tooltip: t.compartir,
            icon: const Icon(Icons.share_outlined),
            onPressed: () async {
              final mensajero = ScaffoldMessenger.of(context);
              try {
                await Printing.sharePdf(bytes: pdf, filename: nombre);
              } on Object {
                mensajero
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(t.noSeCompartio)));
              }
            },
          ),
          IconButton(
            tooltip: t.guardar,
            icon: const Icon(Icons.save_alt),
            onPressed: () async {
              final mensajero = ScaffoldMessenger.of(context);
              if (await ref.read(guardarArchivoProvider)(nombre, pdf)) {
                mensajero
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(t.archivoGuardado)));
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(t.vistaPreviaExacta),
          ),
          Expanded(
            child: Semantics(
              label: t.informeTitulo,
              child: PdfPreview(
                build: (_) => pdf,
                useActions: false,
                canChangeOrientation: false,
                canChangePageFormat: false,
                canDebug: false,
                pdfFileName: nombre,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
