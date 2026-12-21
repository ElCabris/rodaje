import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/app_de_prueba.dart';

void main() {
  for (final brillo in Brightness.values) {
    testWidgets('arranca y respeta el tema ${brillo.name}', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brillo;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await AppDePrueba.abrir(tester);

      final contexto = tester.element(find.byType(Scaffold));
      expect(Theme.of(contexto).brightness, brillo);
      expect(tester.takeException(), isNull);
    });
  }
}
