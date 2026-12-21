import 'package:flutter/material.dart';

import '../../l10n/textos.g.dart';

/// Aviso breve con la opción de deshacer lo que se acaba de hacer.
void avisarConDeshacer(
  BuildContext context,
  String texto,
  Future<void> Function() deshacer,
) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(texto),
      duration: const Duration(seconds: 8),
      persist: false,
      action: SnackBarAction(
        label: Textos.of(context).deshacer,
        onPressed: deshacer,
      ),
    ),
  );
