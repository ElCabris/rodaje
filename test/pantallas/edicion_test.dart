import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/core/widgets/miniatura.dart';

import '../apoyo/app_de_prueba.dart';

void main() {
  String valor(WidgetTester tester, String etiqueta) => tester
      .widget<TextField>(find.widgetWithText(TextField, etiqueta))
      .controller!
      .text;

  Future<void> tanquear(AppDePrueba app, String km, String total) async {
    await app.tocar('Registrar');
    await app.tocar('Tanqueada');
    await app.escribir('Odómetro', km);
    await app.escribir('Pagaste', total);
    await app.escribir('Precio', '16.000');
    await app.tocar('Guardar');
  }

  testWidgets('corregir una tanqueada recalcula el consumo', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto(litros: '12');
    await tanquear(app, '10.000', '33.600');
    app.hoy = Fecha(2026, 4, 25);
    await tanquear(app, '10.290', '40.000');
    expect(find.text('116,0 km/gal en 290 km'), findsOneWidget);

    await app.tocar('Historial');
    await app.tocar('25 abr 2026 · 10.290 km');
    await app.tocar('Corregir');
    expect(find.text('Corregir tanqueada'), findsOneWidget);
    expect(valor(tester, 'Odómetro'), '10.290');
    expect(valor(tester, 'Pagaste'), '40.000');
    expect(valor(tester, 'Precio'), '16.000');
    expect(valor(tester, 'Cantidad'), '2,500');
    await app.escribir('Odómetro', '10.300');
    expect(find.text('+300 km desde el registro anterior'), findsOneWidget);
    await app.tocar('Guardar');
    expect(find.text('Cambio guardado'), findsOneWidget);
    await app.tocar('Inicio');
    expect(find.text('120,0 km/gal'), findsOneWidget);
    await app.tocar('Deshacer');
    expect(find.text('116,0 km/gal'), findsOneWidget);
  });

  testWidgets('una tanqueada guarda, muestra y quita fotos', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto(litros: '12');
    await app.tocar('Registrar');
    await app.tocar('Tanqueada');
    await app.escribir('Odómetro', '10.100');
    await app.escribir('Pagaste', '32.000');
    await app.escribir('Precio', '16.000');
    await app.tocar('Más: estación, nota y fotos');
    await app.tocar('Elegir fotos');
    expect(find.byType(Miniatura), findsNWidgets(2));
    await app.tocar('Guardar');

    await app.tocar('Historial');
    await app.tocar(find.text(r'$ 32.000'));
    expect(find.byType(Miniatura), findsNWidgets(2));
    await app.tocar('Corregir');
    expect(find.byType(Miniatura), findsNWidgets(2));
    await app.tocar(find.byTooltip('Quitar foto'));
    await app.tocar('Guardar');
    await app.tocar(find.text(r'$ 32.000'));
    expect(find.byType(Miniatura), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await app.tocar('Deshacer');
    await app.tocar(find.text(r'$ 32.000'));
    expect(find.byType(Miniatura), findsNWidgets(2));
  });

  testWidgets('un dato raro queda por revisar hasta corregirlo', (
    tester,
  ) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Solo odómetro');
    await app.escribir('Odómetro', '19.000');
    await app.tocar('Guardar');
    await app.tocar('Guardar de todos modos');

    await app.tocar('1 registro por revisar');
    expect(find.byType(ListTile), findsNWidgets(2));
    await app.tocar('Por revisar (1)');
    expect(find.byType(ListTile), findsOneWidget);
    await app.tocar('20 abr 2026 · 19.000 km');
    expect(find.textContaining('1.000 km por día'), findsOneWidget);
    await app.tocar('Corregir');
    await app.escribir('Odómetro', '10.900');
    await app.tocar('Guardar');
    expect(find.text('Por revisar (1)'), findsNothing);
    expect(find.text('20 abr 2026 · 10.900 km'), findsOneWidget);
  });

  testWidgets('se puede dar por bueno y deshacer', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Solo odómetro');
    await app.escribir('Odómetro', '19.000');
    await app.tocar('Guardar');
    await app.tocar('Guardar de todos modos');
    await app.tocar('Historial');
    await app.tocar('20 abr 2026 · 19.000 km');
    await app.tocar('Está bien así');
    expect(find.text('Por revisar (1)'), findsNothing);
    await app.tocar('Deshacer');
    expect(find.text('Por revisar (1)'), findsOneWidget);
  });

  testWidgets('corregir un aditivo conserva lo que no se toca', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Aditivo');
    await app.escribir('¿Cuánto fue?', '18.000');
    await app.escribir('Producto', 'Ficticio');
    await app.escribir('Cantidad (opcional)', '100');
    await app.tocar(find.textContaining('Más: '));
    await app.escribir('Nota', 'una nota');
    await app.tocar('Guardar');

    await app.tocar('Historial');
    await app.tocar('Ficticio');
    await app.tocar('Corregir');
    expect(find.text('Corregir aditivo'), findsOneWidget);
    expect(valor(tester, 'Nota'), 'una nota', reason: 'se abre lo que tiene');
    await app.escribir('¿Cuánto fue?', '19.500');
    await app.tocar('Guardar');
    expect(find.text(r'$ 19.500'), findsOneWidget);
    final d = await app.base.select(app.base.additiveDetails).getSingle();
    expect((d.product, d.quantityMl), ('Ficticio', 100));
    final c = await app.base.select(app.base.costLines).getSingle();
    expect(c.amountMinor, 1950000);
  });

  testWidgets('la categoría de un gasto se puede cambiar', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Gasto');
    await app.escribir('¿Cuánto fue?', '5.000');
    await app.tocar('Categoría');
    await app.tocar(find.text('Parqueadero').last);
    await app.tocar('Guardar');
    await app.tocar('Historial');
    await app.tocar('Parqueadero');
    await app.tocar('Corregir');
    await app.tocar('Parqueadero');
    await app.tocar(find.text('Peajes').last);
    await app.tocar('Guardar');
    expect(find.text('Peajes'), findsOneWidget);
    expect(find.text('Parqueadero'), findsNothing);
  });

  testWidgets('el detalle con el texto al 200 %', (tester) async {
    final app = await AppDePrueba.abrir(tester, escala: 2);
    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Solo odómetro');
    await app.escribir('Odómetro', '19.000');
    await app.tocar('Guardar');
    await app.tocar('Guardar de todos modos');
    await app.tocar('Historial');
    await app.tocar('20 abr 2026 · 19.000 km');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await app.tocar('Corregir');
    expect(find.text('Corregir odómetro'), findsOneWidget);
  });
}
