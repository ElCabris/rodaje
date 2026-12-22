import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';

import '../apoyo/app_de_prueba.dart';

void main() {
  String tarjeta(WidgetTester tester, String titulo) => [
    for (final e
        in find
            .descendant(
              of: find.widgetWithText(Card, titulo),
              matching: find.byType(Text),
            )
            .evaluate())
      (e.widget as Text).data,
  ].join('|');

  Future<void> llenar(AppDePrueba app, int dia, String km, String total) async {
    app.hoy = Fecha(2026, 4, dia);
    await app.tocar('Registrar');
    await app.tocar('Tanqueada');
    await app.escribir('Odómetro', km);
    await app.escribir('Precio', '16.000');
    await app.escribir('Pagaste', total);
    await app.tocar('Guardar');
    await app.tocar('Inicio');
  }

  testWidgets('cada cifra dice su muestra, o qué falta', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto(litros: '12');
    expect(find.text('Registra tu primera tanqueada'), findsOneWidget);
    expect(
      tarjeta(tester, 'Costo por km'),
      'Costo por km|Faltan kilómetros de abril 2026 para calcularlo',
    );

    await llenar(app, 20, '10.000', '33.600');
    expect(
      tarjeta(tester, 'Consumo'),
      'Consumo|Te falta 1 tanque lleno para calcular el consumo.',
    );
    await llenar(app, 25, '10.290', '40.000');
    expect(tarjeta(tester, 'Consumo'), 'Consumo|116,0 km/gal|1 tanque válido');
    expect(
      tarjeta(tester, 'Este mes'),
      r'Este mes|$ 73.600|lo pagado en abril 2026',
    );
    // (33.600 + 40.000) / 290 km
    expect(
      tarjeta(tester, 'Costo por km'),
      r'Costo por km|$ 254|operativo de abril 2026, con datos incompletos',
    );
    expect(tarjeta(tester, 'Acumulado'), contains('desde el 20 abr 2026'));
    await app.esperarAviso();
    await app.tocar('Costo por km');
    expect(find.text('1 abr 2026 a 25 abr 2026'), findsOneWidget);
    expect(find.text(r'$ 254 /km'), findsNWidgets(2));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    app.hoy = Fecha(2026, 5, 2);
    await app.tocar('Moto');
    await app.tocar('Inicio');
    // La lista quedó donde estaba «Costo por km».
    await app.subir();
    expect(find.text('10.290 km'), findsOneWidget);
  });

  testWidgets('con el texto al 200 % nada se corta', (tester) async {
    final app = await AppDePrueba.abrir(tester, escala: 2);
    await app.crearMoto(litros: '12');
    await llenar(app, 20, '10.000', '33.600');
    await llenar(app, 25, '10.290', '40.000');
    await tester.dragUntilVisible(
      find.text('Acumulado'),
      find.byType(ListView).first,
      const Offset(0, -200),
    );
    expect(tester.takeException(), isNull);
  });
}
