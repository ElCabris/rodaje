import 'package:flutter/material.dart';

final ThemeData temaClaro = _tema(Brightness.light);
final ThemeData temaOscuro = _tema(Brightness.dark);

ThemeData _tema(Brightness brillo) => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF1F6F5C),
    brightness: brillo,
  ),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
  ),
);
