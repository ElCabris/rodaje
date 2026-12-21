import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/composicion.dart';
import 'package:rodaje/features/report/presentation/valoracion_pantalla.dart';

import '../apoyo/app_de_prueba.dart';

// Precios ficticios.
void main() {
  Future<AppDePrueba> abrir(WidgetTester tester, {double escala = 1}) async {
    final app = await AppDePrueba.abrir(tester, escala: escala);
    await app.crearMoto();
    await app.tocar('Moto');
    await app.bajarHasta('Vender o compartir');
    await app.tocar('Vender o compartir');
    await app.tocar('Valoración para la venta');
    return app;
  }

  Future<void> anotar(AppDePrueba app, String precio) async {
    await app.subir();
    await app.tocar('Agregar anuncio');
    await app.escribir('Precio pedido', precio);
    await app.escribir('Dónde lo viste', 'Feria ficticia');
    await app.tocar('Guardar');
    await app.esperarAviso();
  }

  testWidgets('con menos de tres anuncios dice cuántos faltan', (tester) async {
    final app = await abrir(tester);
    expect(find.text('Datos insuficientes'), findsOneWidget);
    expect(
      find.text('Ningún anuncio vigente. Faltan 3 para estimar un rango.'),
      findsOneWidget,
    );
    await anotar(app, '8.900.000');
    await anotar(app, '8.400.000');
    expect(
      find.text('2 anuncios vigentes. Falta 1 para estimar un rango.'),
      findsOneWidget,
    );
    await anotar(app, '9.300.000');
    expect(find.text(r'$ 8.400.000 – $ 9.300.000'), findsOneWidget);
    expect(
      find.textContaining('Mínimo y máximo de 3 anuncios'),
      findsOneWidget,
    );
    expect(
      find.text('Son precios pedidos en anuncios, no lo que se pagó.'),
      findsOneWidget,
    );
  });

  testWidgets('el precio y dónde se vio son obligatorios', (tester) async {
    final app = await abrir(tester);
    await app.tocar('Agregar anuncio');
    await app.tocar('Guardar');
    expect(find.text('Escribe el precio'), findsOneWidget);
    expect(find.text('Escribe dónde lo viste'), findsOneWidget);
    expect(find.text('Anuncio'), findsOneWidget, reason: 'no se cerró');
  });

  testWidgets('un ajuste va en su renglón y lo invertido aparte, al 200 %', (
    tester,
  ) async {
    final app = await abrir(tester, escala: 2);
    for (final p in ['8.000.000', '8.500.000', '9.000.000']) {
      await anotar(app, p);
    }
    await app.bajarHasta('Agregar ajuste');
    await app.tocar('Agregar ajuste');
    await app.escribir('Qué es', 'Llanta trasera por cambiar');
    await app.escribir('Porcentaje', '60');
    await app.tocar('Guardar');
    expect(find.textContaining('entre −50 y 50'), findsOneWidget);
    await app.escribir('Porcentaje', '−5');
    await app.tocar('Guardar');
    await app.esperarAviso();
    await app.subir();
    expect(find.text(r'$ 7.600.000 – $ 8.550.000'), findsWidgets);
    // Con el texto al 200 % cada renglón ocupa casi la pantalla.
    await app.bajarHasta('Según los anuncios');
    expect(find.text(r'$ 8.000.000 – $ 9.000.000'), findsOneWidget);
    await app.bajarHasta('Llanta trasera por cambiar, −5 %');
    expect(find.text(r'−$ 400.000 – −$ 450.000'), findsOneWidget);
    await app.bajarHasta('Con tus ajustes');
    await app.bajarHasta('Dinero invertido');
    expect(find.text('Todavía no hay gastos anotados.'), findsOneWidget);
  });

  testWidgets('corregir y borrar un anuncio, con deshacer', (tester) async {
    final app = await abrir(tester);
    await anotar(app, '8.900.000');
    await app.bajarHasta(r'$ 8.900.000');
    await app.tocar(r'$ 8.900.000');
    await app.escribir('Precio pedido', '8.700.000');
    await app.tocar('Guardar');
    await app.esperarAviso();
    await app.bajarHasta(r'$ 8.700.000');
    await app.tocar(r'$ 8.700.000');
    await app.tocar(find.byTooltip('Borrar anuncio'));
    expect(find.text('Anuncio borrado'), findsOneWidget);
    expect(find.text(r'$ 8.700.000'), findsNothing);
    await app.tocar('Deshacer');
    expect(find.text(r'$ 8.700.000'), findsOneWidget);
  });

  testWidgets('un anuncio de hace más de 180 días dice por qué no cuenta', (
    tester,
  ) async {
    final app = await abrir(tester);
    await anotar(app, '8.900.000');
    app.hoy = Fecha(2026, 11, 1);
    ProviderScope.containerOf(
      tester.element(find.byType(ValoracionPantalla)),
    ).invalidate(valoracionProvider);
    await tester.pumpAndSettle();
    expect(
      find.text('Ningún anuncio vigente. Faltan 3 para estimar un rango.'),
      findsOneWidget,
    );
    final porQue = find.textContaining('No cuenta: tiene más de 180 días');
    await tester.scrollUntilVisible(
      porQue,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(porQue, findsOneWidget);
  });
}
