import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'avisos.dart';
import 'composicion.dart';
import 'core/tema.dart';
import 'l10n/textos.g.dart';
import 'rutas.dart';

class RodajeApp extends ConsumerWidget {
  const RodajeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..watch(programadorProvider)
      ..watch(conciliadorProvider);
    return MaterialApp.router(
      title: 'Rodaje',
      theme: temaClaro,
      darkTheme: temaOscuro,
      localizationsDelegates: Textos.localizationsDelegates,
      supportedLocales: Textos.supportedLocales,
      routerConfig: ref.watch(rutasProvider),
    );
  }
}
