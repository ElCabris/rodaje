import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/core/widgets/miniatura.dart';

import '../apoyo/app_de_prueba.dart';

void main() {
  Future<AppDePrueba> conFalla(WidgetTester tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Falla');
    await app.escribir('¿Qué le pasa?', 'Se apaga en ralentí');
    await app.elegir('¿Qué tan grave es?', 'Así no se puede usar');
    await app.elegir('Parte de la moto (opcional)', 'Motor');
    await app.tocar('Tomar foto');
    await app.tocar('Guardar');
    return app;
  }

  testWidgets('sin decir qué pasa no guarda', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Falla');
    await app.tocar('Guardar');
    expect(find.text('Este dato es obligatorio'), findsOneWidget);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });

  testWidgets('se ve en Inicio hasta registrar su reparación', (tester) async {
    final app = await conFalla(tester);
    expect(find.text('1 falla sin arreglar'), findsOneWidget);
    await app.tocar('Se apaga en ralentí');
    expect(find.text('Sin arreglar'), findsOneWidget);
    await app.tocar('Se apaga en ralentí');
    expect(find.text('Así no se puede usar'), findsOneWidget);
    expect(find.byType(Miniatura), findsOneWidget);
    await app.tocar('Ya se arregló');
    await app.tocar('Registrar la reparación');
    expect(find.text('Arregla la falla: Se apaga en ralentí'), findsOneWidget);
    expect(find.text('Correctivo: para arreglar algo'), findsOneWidget);
    await app.escribir('Descripción', 'Limpieza de contactos');
    await app.tocar('Guardar');

    expect(find.text('Sin arreglar'), findsNothing);
    await app.tocar('Inicio');
    expect(find.text('1 falla sin arreglar'), findsNothing);
    // Deshacer la reparación deja la falla como estaba.
    await app.tocar('Deshacer');
    expect(find.text('1 falla sin arreglar'), findsOneWidget);
  });

  testWidgets('se enlaza con un mantenimiento ya anotado y se reabre', (
    tester,
  ) async {
    final app = await conFalla(tester);
    await app.tocar('Registrar');
    await app.tocar('Mantenimiento');
    await app.escribir('Descripción', 'Cambio de bobina');
    await app.tocar('Guardar');
    await app.tocar('Historial');
    await app.tocar('Fallas sin arreglar (1)');
    expect(find.text('Cambio de bobina'), findsNothing);
    await app.tocar('Se apaga en ralentí');
    await app.tocar('Ya se arregló');
    await app.tocar('Cambio de bobina');
    expect(find.text('Falla arreglada'), findsOneWidget);
    expect(find.textContaining('Fallas sin arreglar'), findsNothing);

    await app.tocar('Se apaga en ralentí');
    expect(find.text('Cambio de bobina, 20 abr 2026'), findsOneWidget);
    await app.tocar('Sigue sin arreglar');
    expect(find.text('Fallas sin arreglar (1)'), findsOneWidget);
  });

  testWidgets('se corrige conservando lo que no se toca', (tester) async {
    final app = await conFalla(tester);
    await app.tocar('Historial');
    await app.tocar('Se apaga en ralentí');
    await app.tocar('Corregir');
    expect(find.text('Corregir falla'), findsOneWidget);
    expect(find.text('Motor'), findsOneWidget);
    expect(find.byType(Miniatura), findsOneWidget);
    await app.escribir('¿Qué le pasa?', 'Se apaga en frío');
    await app.tocar('Guardar');
    expect(find.text('Se apaga en frío'), findsOneWidget);
    await app.tocar('Deshacer');
    expect(find.text('Se apaga en ralentí'), findsOneWidget);
  });

  testWidgets('se puede usar con el texto al 200 %', (tester) async {
    final app = await AppDePrueba.abrir(tester, escala: 2);
    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Falla');
    await app.escribir('¿Qué le pasa?', 'Vibra al frenar');
    await app.tocar('Guardar');
    expect(find.textContaining('Falla guardada'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
