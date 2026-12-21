import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';

import '../apoyo/app_de_prueba.dart';

void main() {
  String valor(WidgetTester tester, String etiqueta) => tester
      .widget<TextField>(find.widgetWithText(TextField, etiqueta))
      .controller!
      .text;

  Future<void> abrirFormulario(AppDePrueba app) async {
    await app.tocar('Registrar');
    await app.tocar('Tanqueada');
  }

  /// Llenado con total y precio; la cantidad se calcula.
  Future<void> llenar(
    AppDePrueba app,
    String km,
    String total, {
    String? precio,
  }) async {
    await abrirFormulario(app);
    await app.escribir('Odómetro', km);
    await app.escribir('Pagaste', total);
    if (precio != null) await app.escribir('Precio', precio);
    await app.tocar('Guardar');
  }

  testWidgets('dos tanques llenos dan el primer consumo', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto(litros: '12');
    await llenar(app, '10.000', '33.600', precio: '16.000');
    expect(find.textContaining('El próximo dará tu consumo'), findsOneWidget);

    app.hoy = Fecha(2026, 4, 25);
    await abrirFormulario(app);
    expect(valor(tester, 'Precio'), '16.000', reason: 'propone el anterior');
    await app.escribir('Odómetro', '10.290');
    expect(find.text('+290 km desde el registro anterior'), findsOneWidget);
    await app.escribir('Pagaste', '40.000');
    expect(valor(tester, 'Cantidad'), '2,500');
    expect(find.text('calculado'), findsOneWidget);
    await app.tocar('Guardar');
    expect(find.text('116,0 km/gal en 290 km'), findsOneWidget);

    await app.tocar('Análisis');
    await app.tocar('Consumo');
    expect(find.text('1 tanque válido'), findsOneWidget);
    await app.tocar(find.byType(ExpansionTile));
    expect(find.text('290 km ÷ 2,500 gal = 116,0 km/gal'), findsOneWidget);
  });

  testWidgets('sin la capacidad del tanque pide completarla', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await llenar(app, '10.000', '33.600', precio: '16.000');
    app.hoy = Fecha(2026, 4, 25);
    await llenar(app, '10.290', '40.000');
    await app.tocar('Análisis');
    await app.tocar('Consumo');
    expect(find.textContaining('falta la capacidad'), findsOneWidget);
    expect(find.textContaining('muy poco combustible'), findsNothing);

    await app.tocar('Agregar la capacidad');
    await app.escribir('Capacidad del tanque', '12');
    await app.tocar('Guardar');
    expect(find.text('1 tanque válido'), findsOneWidget);
    expect(find.textContaining('368 km con el tanque lleno'), findsOneWidget);
  });

  testWidgets('siempre se calcula el valor que no se escribió', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await abrirFormulario(app);
    await app.escribir('Precio', '16.000');
    expect(find.textContaining('Escribe dos'), findsOneWidget);
    await app.escribir('Cantidad', '1,75');
    expect(valor(tester, 'Pagaste'), '28.000');

    // Al corregir el calculado, deja de mandar el más antiguo.
    await app.escribir('Pagaste', '29.750');
    expect(valor(tester, 'Precio'), '17.000');

    // Al borrar uno no queda un cálculo viejo a la vista.
    await app.escribir('Cantidad', '');
    expect(valor(tester, 'Precio'), isEmpty);
    await app.tocar('Guardar');
    expect(find.text('Este dato es obligatorio'), findsNWidgets(2));
  });

  testWidgets('avisa cómo entendió un número ambiguo', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await abrirFormulario(app);
    await app.escribir('Cantidad', '1.750');
    expect(find.text('Se entendió 1,750'), findsOneWidget);
  });

  testWidgets('en litros', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await abrirFormulario(app);
    await app.escribir('Pagaste', '40.000');
    await app.escribir('Precio', '4.000');
    await app.tocar('L');
    expect(valor(tester, 'Cantidad'), '10,000');
    await app.tocar('Guardar');
    await app.tocar('Historial');
    await app.tocar('Tanqueada');
    expect(find.textContaining('10,00 L'), findsOneWidget);
    expect(find.text(r'$ 4.000/L'), findsOneWidget);
  });

  testWidgets('deshacer quita la tanqueada recién guardada', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await llenar(app, '10.000', '33.600', precio: '16.000');
    await app.tocar('Deshacer');
    await app.tocar('Análisis');
    await app.tocar('Consumo');
    expect(find.textContaining('Registra un tanque lleno'), findsOneWidget);
  });

  testWidgets('al borrar pregunta si ocurrió y ajusta el consumo', (
    tester,
  ) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto(litros: '12');
    await llenar(app, '10.000', '33.600', precio: '16.000');
    app.hoy = Fecha(2026, 4, 23);
    await abrirFormulario(app);
    await app.escribir('Odómetro', '10.120');
    await app.escribir('Pagaste', '16.000');
    await app.tocar('Parcial');
    await app.tocar('Guardar');
    expect(find.textContaining('próximo tanque lleno'), findsOneWidget);
    app.hoy = Fecha(2026, 4, 28);
    await llenar(app, '10.290', '24.000');
    expect(find.text('116,0 km/gal en 290 km'), findsOneWidget);

    await app.tocar('Historial');
    await app.tocar('23 abr 2026 · 10.120 km');
    await app.tocar('Borrar');
    expect(find.text('¿Esta tanqueada ocurrió?'), findsOneWidget);
    await app.tocar('Sí, pero el dato no sirve');
    await app.tocar('Análisis');
    await app.tocar('Consumo');
    expect(find.text('Sin cálculo'), findsOneWidget);
    expect(find.textContaining('olvidaste registrar'), findsOneWidget);

    await app.tocar('Deshacer');
    expect(find.text('116,0 km/gal'), findsNWidgets(2));
  });

  testWidgets('con el texto al 200 % nada se corta', (tester) async {
    final app = await AppDePrueba.abrir(tester, escala: 2);
    await app.crearMoto();
    await llenar(app, '10.000', '33.600', precio: '16.000');
    app.hoy = Fecha(2026, 4, 25);
    await llenar(app, '10.290', '40.000');
    await app.tocar('Análisis');
    await app.bajarHasta('Consumo');
    await app.tocar('Consumo');
    await app.tocar(find.byType(ExpansionTile));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await app.tocar('Historial');
    await app.tocar('Tanqueada');
    expect(tester.takeException(), isNull);
  });

  testWidgets('los controles cumplen el tamaño táctil y tienen nombre', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await abrirFormulario(app);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantica.dispose();
  });
}
