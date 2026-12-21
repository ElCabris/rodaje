import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';

import '../apoyo/app_de_prueba.dart';

void main() {
  testWidgets('anotar el odómetro, borrarlo y deshacer', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Solo odómetro');
    await app.escribir('Odómetro', '10.120');
    expect(find.text('+120 km desde el registro anterior'), findsOneWidget);
    await app.tocar('Guardar');
    expect(find.text('10.120 km'), findsOneWidget);

    await app.tocar('Historial');
    expect(find.text('abril 2026'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(2));
    await app.tocar('20 abr 2026 · 10.120 km');
    await app.tocar('Borrar');
    expect(find.byType(ListTile), findsOneWidget);
    await app.tocar('Deshacer');
    expect(find.byType(ListTile), findsNWidgets(2));
  });

  testWidgets('tablero nuevo el mismo día del alta', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Solo odómetro');
    await app.escribir('Odómetro', '145');
    expect(find.textContaining('1.000 km por día'), findsOneWidget);

    await app.tocar('Cambié el tablero');
    await app.escribir('Última lectura del tablero viejo', '10.560');
    await app.tocar('Continuar');
    await app.tocar('Confirmar el cambio');
    expect(find.textContaining('1.000 km por día'), findsNothing);
    await app.tocar('Guardar');
    expect(find.text('10.705 km'), findsOneWidget);
  });

  testWidgets('una lectura imposible no se guarda', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    app.hoy = Fecha(2026, 4, 25);
    await app.tocar('Registrar');
    await app.tocar('Solo odómetro');
    await app.escribir('Odómetro', '9.300');
    await app.tocar('Guardar');
    expect(find.text('Revisa los datos marcados'), findsOneWidget);
    expect(find.textContaining('no cuadra'), findsOneWidget);
    await app.escribir('Odómetro', '10.300');
    expect(find.text('Revisa los datos marcados'), findsNothing);
    await app.tocar('Guardar');
    expect(find.text('10.300 km'), findsOneWidget);
  });

  testWidgets('lo raro se guarda solo si se confirma', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Solo odómetro');
    await app.escribir('Odómetro', '19.000');
    await app.tocar('Guardar');
    expect(find.text('Revisa antes de guardar'), findsOneWidget);
    await app.tocar('Cancelar');
    expect(find.text('Solo odómetro'), findsOneWidget);
    await app.tocar('Guardar');
    await app.tocar('Guardar de todos modos');
    expect(find.text('19.000 km'), findsOneWidget);
  });
}
