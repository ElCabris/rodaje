import 'package:flutter/material.dart';

import 'core/tema.dart';

class RodajeApp extends StatelessWidget {
  const RodajeApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Rodaje',
    theme: temaClaro,
    darkTheme: temaOscuro,
    home: const Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Rodaje está en construcción.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    ),
  );
}
