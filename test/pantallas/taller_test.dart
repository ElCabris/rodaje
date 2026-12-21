import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/core/fotos.dart';
import 'package:rodaje/core/widgets/miniatura.dart';

import '../apoyo/app_de_prueba.dart';

void main() {
  Future<AppDePrueba> enTaller(WidgetTester tester, {double escala = 1}) async {
    final app = await AppDePrueba.abrir(tester, escala: escala);
    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Mantenimiento');
    return app;
  }

  Future<void> agregarRepuesto(
    AppDePrueba app,
    String nombre,
    String costo,
  ) async {
    await app.tocar('Agregar repuesto');
    await app.escribir('Nombre del repuesto', nombre);
    await app.escribir('Costo (opcional)', costo);
    await app.tocar('Listo');
  }

  testWidgets('un servicio completo, de principio a fin', (tester) async {
    final app = await enTaller(tester);
    await app.escribir('Odómetro (opcional)', '10.500');
    await app.tocar('Agregar trabajo');
    await app.escribir('Buscar', 'aceite de mot');
    await app.tocar('Cambiar aceite de motor');
    await app.escribir('Buscar', 'BUJIA');
    await app.tocar('Revisar bujía');
    await app.tocar('Listo');
    await app.tocar('Revisar bujía');
    await app.escribir('Qué se encontró', 'Un poco negra');
    await app.tocar('Listo');

    await agregarRepuesto(app, 'Aceite ficticio', '45.000');
    await app.escribir('Mano de obra', '20.000');
    expect(find.text(r'Total: $ 65.000'), findsOneWidget);
    await app.tocar('Elegir fotos');
    expect(find.byType(Miniatura), findsNWidgets(2));
    await app.tocar('Tomar foto');
    expect(find.byType(Miniatura), findsNWidgets(2), reason: 'es la misma');
    await app.tocar(find.byTooltip('Quitar foto').last);
    await app.tocar('Taller y notas');
    await app.escribir('Taller', 'Taller Ficticio');
    await app.tocar('Guardar');

    await app.tocar('Historial');
    expect(find.text(r'$ 65.000'), findsOneWidget);
    await app.tocar('Aceite de motor, Bujía');
    expect(
      find.text('Cambiar aceite de motor\nRevisar bujía: Un poco negra'),
      findsOneWidget,
    );
    expect(find.text(r'Aceite ficticio · $ 45.000'), findsOneWidget);
    expect(find.text('Taller Ficticio'), findsOneWidget);
    expect(find.byType(Miniatura), findsOneWidget);

    await app.tocar('Corregir');
    expect(find.text('Corregir mantenimiento'), findsOneWidget);
    await app.tocar(find.byTooltip('Quitar Aceite ficticio'));
    await app.tocar('Guardar');
    expect(find.text(r'$ 20.000'), findsOneWidget);
    await app.tocar('Deshacer');
    expect(find.text(r'$ 65.000'), findsOneWidget);
  });

  testWidgets('sin decir qué se hizo no guarda y dice qué falta', (
    tester,
  ) async {
    final app = await enTaller(tester);
    await app.escribir('Mano de obra', '20.000');
    await app.tocar('Guardar');
    expect(
      find.text('Agrega un trabajo, un repuesto o una descripción'),
      findsOneWidget,
    );
    await app.escribir('Descripción', 'Cambio del guardabarros');
    await app.tocar('Guardar');
    expect(find.text('Registro guardado'), findsOneWidget);
  });

  testWidgets('se puede crear un trabajo que no está en la lista', (
    tester,
  ) async {
    final app = await enTaller(tester);
    await app.tocar('Agregar trabajo');
    await app.escribir('Buscar', 'Defensas');
    await app.tocar('Crear «Defensas»');
    await app.tocar('Ajustar');
    await app.tocar('Listo');
    expect(find.text('Ajustar defensas'), findsOneWidget);
  });

  testWidgets('lo que la moto no lleva se oculta y se puede recuperar', (
    tester,
  ) async {
    final app = await enTaller(tester);
    await app.tocar('Agregar trabajo');
    await app.escribir('Buscar', 'cadena');
    expect(find.text('Lubricar cadena'), findsOneWidget);
    await app.escribir('Buscar', '');
    await app.bajarHasta('Mantenimientos que aplican');
    await app.tocar('Mantenimientos que aplican');
    await app.bajarHasta('Lubricar cadena');
    await app.tocar('Lubricar cadena');
    expect(find.text('Lo ocultaste'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('1 oculto porque no aplica'), findsOneWidget);
    expect(find.text('Lubricar cadena'), findsNothing);

    // Buscarlo por su nombre lo encuentra igual.
    await app.escribir('Buscar', 'cadena');
    expect(find.text('No aplican a esta moto'), findsOneWidget);
    await app.tocar('Lubricar cadena');
    await app.tocar('Listo');
    expect(find.text('Lubricar cadena'), findsOneWidget);

    // Ya elegido, se sigue viendo para poder quitarlo.
    await app.tocar('Agregar trabajo');
    await app.bajarHasta('Lubricar cadena');
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, 'Lubricar cadena'),
          )
          .value,
      isTrue,
    );
  });

  testWidgets('una foto que no se puede limpiar no entra', (tester) async {
    final app = await enTaller(tester);
    app.fotos.fallo = const FotoNoAdmitida();
    await app.tocar('Elegir fotos');
    expect(find.textContaining('no se puede limpiar'), findsOneWidget);
    expect(find.byType(Miniatura), findsNothing);
  });

  testWidgets('se puede usar con el texto al 200 %', (tester) async {
    final app = await enTaller(tester, escala: 2);
    await app.tocar('Agregar trabajo');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await app.tocar(find.byType(CheckboxListTile).first);
    await app.tocar('Listo');
    await agregarRepuesto(app, 'Filtro de aceite con nombre largo', '15.000');
    await app.tocar('Elegir fotos');
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await app.tocar('Guardar');
    expect(find.text('Registro guardado'), findsOneWidget);
  });
}
