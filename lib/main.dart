import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() => runApp(
  // Un fallo al leer la base se muestra; no se reintenta a escondidas.
  ProviderScope(retry: (_, _) => null, child: const RodajeApp()),
);
