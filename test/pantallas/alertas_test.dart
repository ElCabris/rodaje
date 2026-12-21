import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';

import '../apoyo/app_de_prueba.dart';

void main() {
  /// Un tanque lleno cada 300 km.
  Future<void> llenar(AppDePrueba app, int km, String galones) async {
    app.hoy = app.hoy.masDias(3);
    await app.tocar('Registrar');
    await app.tocar('Tanqueada');
    await app.escribir(
      'Odómetro',
      '${km ~/ 1000}.${'${km % 1000}'.padLeft(3, '0')}',
    );
    await app.escribir('Cantidad', galones);
    await app.escribir('Precio', '16.000');
    await app.tocar('Guardar');
    // Las alertas se guardan cuando los datos se asientan.
    await app.tester.pump(const Duration(milliseconds: 400));
    await app.esperarAviso();
  }

  /// Ocho tanques normales y dos que gastan un 28 % más.
  Future<AppDePrueba> conPico(WidgetTester tester, {double escala = 1}) async {
    final app = await AppDePrueba.abrir(tester, escala: escala);
    app.hoy = Fecha(2026, 3, 1);
    await app.crearMoto(litros: '12');
    var km = 10000;
    await llenar(app, km, '2,5');
    for (final g in ['2,4', '2,5', '2,6', '2,5', '2,4', '2,6', '2,5', '2,5']) {
      await llenar(app, km += 300, g);
    }
    expect(find.text('1 alerta por revisar'), findsNothing);
    await llenar(app, km += 300, '3,2');
    // Con un solo tanque es informativa: no sale en Inicio.
    expect(find.text('1 alerta por revisar'), findsNothing);
    await llenar(app, km += 300, '3,2');
    return app;
  }

  testWidgets('un consumo alto llega a Inicio con su sustento', (tester) async {
    final app = await conPico(tester);
    expect(find.text('1 alerta por revisar'), findsOneWidget);
    await app.tocar('Consumo por encima de lo habitual');
    expect(find.text('Advertencia'), findsOneWidget);
    expect(
      find.textContaining(
        'El último tanque rindió 93,8 km/gal; lo habitual en tu moto son 120,0',
      ),
      findsOneWidget,
    );
    expect(find.text('Pasó en 2 tanques seguidos.'), findsOneWidget);
    expect(
      find.text('Comparado con tus 8 tanques anteriores.'),
      findsOneWidget,
    );
    await app.bajarHasta('Es una diferencia estadística, no un diagnóstico.');
    await app.tocar('Mide la presión de las llantas en frío.');
    expect(find.text('Presión de las llantas'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await app.tocar('Hay una razón');
    await app.tocar('Carga o parrillero');
    await app.subir();
    expect(
      find.textContaining('Descartada: Carga o parrillero'),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await app.tocar('Deshacer');
    expect(find.textContaining('Por revisar'), findsOneWidget);
    await app.tocar('Es real');
    expect(find.textContaining('Es real ·'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('1 alerta por revisar'), findsNothing);
  });

  testWidgets('Análisis lista las alertas y lo que se revisa', (tester) async {
    final app = await conPico(tester);
    await app.tocar('Análisis');
    expect(find.text('1 alerta por revisar'), findsOneWidget);
    await app.tocar('Alertas');
    expect(find.text('Por revisar'), findsOneWidget);
    await app.bajarHasta('Es una diferencia estadística, no un diagnóstico.');

    // Un tanque normal cierra la racha: la que nadie revisó ya no se cumple.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await llenar(app, 13300, '2,5');
    await app.tocar('Análisis');
    await app.tocar('Alertas');
    expect(
      find.text('Nada fuera de lo habitual en lo que se puede revisar.'),
      findsOneWidget,
    );
    await app.tocar('Anteriores (1)');
    expect(find.textContaining('Ya no se cumple'), findsOneWidget);
  });

  testWidgets('sin datos dice desde cuándo se revisa el consumo', (
    tester,
  ) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('Análisis');
    expect(
      find.text(
        'El consumo se revisa desde el tanque válido número 6; '
        'llevas 0.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('con el texto al 200 % nada se corta', (tester) async {
    final semantica = tester.ensureSemantics();
    final app = await conPico(tester, escala: 2);
    await app.tocar('1 alerta por revisar');
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await app.bajarHasta('Es una diferencia estadística, no un diagnóstico.');
    expect(find.byType(FilledButton), findsNWidgets(3));
    expect(tester.takeException(), isNull);
    semantica.dispose();
  });
}
