import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';

import '../apoyo/app_de_prueba.dart';

void main() {
  Future<void> gasto(
    AppDePrueba app,
    Fecha dia,
    String importe,
    String categoria,
    String km, {
    bool extraordinario = false,
  }) async {
    app.hoy = dia;
    await app.tocar('Registrar');
    await app.tocar('Gasto');
    await app.escribir('¿Cuánto fue?', importe);
    await app.elegir('Categoría', categoria);
    await app.escribir('Odómetro (opcional)', km);
    if (extraordinario) {
      await app.tocar('Más: descripción, fotos, periodo y reembolso');
      await app.tocar('Es un gasto extraordinario');
    }
    await app.tocar('Guardar');
    await app.esperarAviso();
  }

  /// Dos trimestres: 90.000 en 900 km y 100.000 en 500 km.
  Future<AppDePrueba> conDosTrimestres(
    WidgetTester tester, {
    double escala = 1,
  }) async {
    final app = await AppDePrueba.abrir(tester, escala: escala);
    app.hoy = Fecha(2026, 1, 1);
    await app.crearMoto();
    await gasto(app, Fecha(2026, 2, 1), '90.000', 'Parqueadero', '10.300');
    await gasto(app, Fecha(2026, 4, 1), '0', 'Peajes', '10.900');
    await gasto(app, Fecha(2026, 5, 1), '80.000', 'Repuestos', '11.100');
    await gasto(
      app,
      Fecha(2026, 6, 30),
      '20.000',
      'Parqueadero',
      '11.400',
      extraordinario: true,
    );
    await gasto(app, Fecha(2026, 6, 30), '50.000', 'Impuestos', '11.400');
    await app.tocar('Análisis');
    return app;
  }

  testWidgets('sin datos dice qué falta', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('Análisis');
    expect(
      find.text('Faltan lecturas del odómetro en estas fechas.'),
      findsOneWidget,
    );
    expect(
      find.text('Falta lo que te costó la moto y lo que vale hoy.'),
      findsOneWidget,
    );
    await app.tocar('Costo por km');
    expect(find.text(r'En total: $ 0'), findsOneWidget);
    await app.bajarHasta('Entonces todavía no anotabas nada.');
  });

  testWidgets('costo por km: grupos, propiedad aparte y comparación', (
    tester,
  ) async {
    final app = await conDosTrimestres(tester);
    expect(find.text('1 abr 2026 a 30 jun 2026'), findsOneWidget);
    await app.tocar('Costo por km');
    // El dinero del trimestre entre sus 500 km. Los impuestos no entran.
    expect(find.text(r'$ 200 /km'), findsOneWidget);
    expect(find.text(r'$ 100.000 en 500 km · 2 pagos'), findsOneWidget);
    expect(find.text(r'$ 160 /km'), findsOneWidget);
    expect(find.text(r'$ 40 /km'), findsOneWidget);
    await app.bajarHasta(r'$ 100 /km');

    // Contra 90.000 en 900 km.
    await app.bajarHasta('100 % más por km');
    expect(find.text(r'+$ 160 /km'), findsOneWidget);
    expect(find.text(r'−$ 60 /km'), findsOneWidget);
    await app.tocar('Hace un año');
    expect(find.text('Entonces todavía no anotabas nada.'), findsOneWidget);
  });

  testWidgets('los filtros se nombran y no dejan la cuenta vacía', (
    tester,
  ) async {
    final app = await conDosTrimestres(tester);
    await app.tocar('Costo por km');
    await app.bajarHasta('Extraordinarios');
    await app.tocar('Extraordinarios');
    await app.tocar('Repuestos');
    await app.subir();
    expect(find.text('Sin contar: Repuestos, Extraordinarios'), findsOneWidget);
    expect(find.text(r'$ 0 /km'), findsWidgets);

    await app.bajarHasta('Recurrentes');
    await app.tocar('Recurrentes');
    await app.subir();
    expect(find.text('Sin contar: Repuestos, Recurrentes'), findsOneWidget);
  });

  testWidgets('se puede ir a otros periodos', (tester) async {
    final app = await conDosTrimestres(tester);
    await app.tocar('Costo por km');
    await app.tocar(find.byTooltip('Periodo anterior'));
    expect(find.text('1 ene 2026 a 31 mar 2026'), findsOneWidget);
    expect(find.text(r'$ 100 /km'), findsWidgets);
    await app.subir();
    await app.tocar('Mes');
    expect(find.text('1 jun 2026 a 30 jun 2026'), findsOneWidget);
    await app.subir();
    await app.tocar('Todo');
    expect(find.text('1 ene 2026 a 30 jun 2026'), findsOneWidget);
    expect(find.text('Comparar con'), findsNothing);
  });

  testWidgets('costo total: pide lo que falta y muestra la cuenta', (
    tester,
  ) async {
    final app = await conDosTrimestres(tester);
    await app.tocar('Costo total de propiedad');
    expect(
      find.text('Sin depreciación: solo lo que has anotado'),
      findsOneWidget,
    );
    await app.tocar('Agregar la compra');
    await app.escribir('Precio de compra', '8.000.000');
    await app.escribir('Vale hoy', '7.300.000');
    await app.tocar('Guardar');
    expect(find.textContaining('Falta el odómetro'), findsOneWidget);

    await app.tocar('Cambiar la compra o el valor');
    await app.escribir('Odómetro al comprarla', '9.400');
    await app.tocar('Guardar');
    // (700.000 + 240.000) en 2.000 km.
    expect(find.text(r'$ 470 /km'), findsOneWidget);
    expect(find.text(r'$ 940.000'), findsOneWidget);
    expect(
      find.text('Vale hoy, según lo que dijiste el 30 jun 2026'),
      findsOneWidget,
    );
    await app.tocar('Deshacer');
    expect(find.textContaining('Falta el odómetro'), findsOneWidget);
  });

  testWidgets('con el texto al 200 % nada se corta', (tester) async {
    final app = await conDosTrimestres(tester, escala: 2);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await app.bajarHasta('Costo por km');
    await app.tocar('Costo por km');
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await app.bajarHasta('Extraordinarios');
    await app.bajarHasta('Costo total de propiedad');
    await app.tocar('Costo total de propiedad');
    await app.bajarHasta('Total');
    expect(tester.takeException(), isNull);
  });
}
