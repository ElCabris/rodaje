import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/app.dart';

void main() {
  for (final brillo in Brightness.values) {
    testWidgets('arranca y respeta el tema ${brillo.name}', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brillo;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(const RodajeApp());

      final contexto = tester.element(find.byType(Scaffold));
      expect(Theme.of(contexto).brightness, brillo);
      expect(tester.takeException(), isNull);
    });
  }
}
