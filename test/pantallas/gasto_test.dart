import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/core/widgets/miniatura.dart';

import '../apoyo/app_de_prueba.dart';

void main() {
  Future<void> abrir(AppDePrueba app, String tipo) async {
    await app.tocar('Registrar');
    await app.tocar(tipo);
  }

  Future<List<int>> importes(AppDePrueba app) async => [
    for (final l in await app.base.select(app.base.costLines).get())
      l.amountMinor,
  ];

  testWidgets('un gasto con su categoría', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await abrir(app, 'Gasto');
    await app.tocar('Guardar');
    expect(find.text('Este dato es obligatorio'), findsNWidgets(2));

    await app.escribir('¿Cuánto fue?', '5.000');
    await app.tocar('Categoría');
    expect(find.text('Combustible'), findsNothing, reason: 'va en Tanqueada');
    await app.tocar(find.text('Parqueadero').last);
    await app.tocar('Guardar');
    await app.tocar('Historial');
    expect(find.text('Parqueadero'), findsOneWidget);
    expect(find.text(r'$ 5.000'), findsOneWidget);
  });

  testWidgets('la foto de un recibo queda con su gasto', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await abrir(app, 'Lavada');
    await app.escribir('¿Cuánto fue?', '15.000');
    await app.escribir('Tipo de lavado', 'General');
    await app.tocar('Más: descripción, fotos, periodo y reembolso');
    await app.tocar('Tomar foto');
    await app.tocar('Guardar');
    await app.tocar('Historial');
    await app.tocar('General');
    expect(find.byType(Miniatura), findsOneWidget);
    await app.tocar('Corregir');
    expect(find.byType(Miniatura), findsOneWidget);
  });

  testWidgets('una lavada gratis y un aditivo', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await abrir(app, 'Lavada');
    await app.escribir('¿Cuánto fue?', '0');
    await app.escribir('Tipo de lavado', 'General');
    await app.tocar('Guardar');

    await abrir(app, 'Aditivo');
    await app.escribir('¿Cuánto fue?', '18.000');
    await app.escribir('Producto', 'Limpiador ficticio');
    await app.escribir('Odómetro (opcional)', '10.050');
    await app.tocar('Guardar');

    await app.tocar('Historial');
    expect(find.text('General'), findsOneWidget);
    expect(find.text('Limpiador ficticio'), findsOneWidget);
    expect(await importes(app), [0, aCentesimas(18000)]);
  });

  testWidgets('un seguro anual reembolsado se guarda con su periodo', (
    tester,
  ) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await abrir(app, 'Gasto');
    await app.escribir('¿Cuánto fue?', '365.000');
    await app.tocar('Categoría');
    await app.tocar(find.text('SOAT y seguros').last);
    await app.tocar('Más: descripción, fotos, periodo y reembolso');
    await app.tocar('Cubre varios meses');
    await app.tocar('Es un reembolso');
    await app.tocar('Guardar');
    final l = await app.base.select(app.base.costLines).getSingle();
    expect((l.accrualFrom, l.accrualTo), ('2026-04-20', '2027-04-20'));
    expect((l.amountMinor, l.isRefund), (-aCentesimas(365000), 1));
  });

  testWidgets('un gasto repetido pide confirmar', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    for (var i = 0; i < 2; i++) {
      await abrir(app, 'Lavada');
      await app.escribir('¿Cuánto fue?', '12.000');
      await app.escribir('Tipo de lavado', 'General');
      await app.tocar('Guardar');
    }
    expect(find.text('Revisa antes de guardar'), findsOneWidget);
    await app.tocar('Cancelar');
    expect(await importes(app), hasLength(1));
  });

  testWidgets('con el texto al 200 % nada se corta', (tester) async {
    final app = await AppDePrueba.abrir(tester, escala: 2);
    await app.crearMoto();
    await abrir(app, 'Aditivo');
    await app.tocar('Más: descripción, fotos, periodo y reembolso');
    await app.tocar('Cubre varios meses');
    await tester.ensureVisible(find.text('Es un gasto extraordinario'));
    expect(tester.takeException(), isNull);
  });
}
