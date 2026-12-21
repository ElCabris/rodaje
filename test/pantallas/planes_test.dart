import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoyo/app_de_prueba.dart';

void main() {
  Future<void> irAPlanes(AppDePrueba app) async {
    await app.tocar('Inicio');
    await app.tocar('Próximo mantenimiento');
  }

  Future<void> planear(
    AppDePrueba app,
    String buscar,
    String trabajo, {
    String? km,
    String? meses,
    String? desdeKm,
  }) async {
    await app.tocar('Nuevo plan');
    await app.tocar(find.byType(InputDecorator).first);
    expect(find.text('Qué se hace'), findsOneWidget);
    await app.escribir('Buscar', buscar);
    await app.tocar(trabajo);
    if (km != null) await app.escribir('Por kilómetros', km);
    if (meses != null) await app.escribir('Por tiempo', meses);
    if (desdeKm != null) await app.escribir('Odómetro (opcional)', desdeKm);
    await app.tocar('Guardar');
  }

  Future<void> leer(AppDePrueba app, String km) async {
    await app.tocar('Registrar');
    await app.tocar('Solo odómetro');
    await app.escribir('Odómetro', km);
    await app.tocar('Guardar');
  }

  Future<void> volver(AppDePrueba app) =>
      app.tocar(find.byType(BackButton).first);

  testWidgets('de «sin base» a vencido, y «Ya lo hice» lo reprograma', (
    tester,
  ) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await irAPlanes(app);
    expect(find.textContaining('no inventa intervalos'), findsOneWidget);
    await planear(app, 'aceite de m', 'Cambiar aceite de motor', km: '3.000');
    expect(find.text('Sin base'), findsOneWidget);

    await app.tocar('¿Cuándo fue la última?');
    expect(find.text('Corregir plan'), findsOneWidget);
    await app.escribir('Odómetro (opcional)', '7.000');
    await app.tocar('Guardar');
    // Justo en el límite todavía no está vencido.
    expect(find.text('Próximo'), findsOneWidget);
    expect(find.textContaining('Faltan 0 km'), findsOneWidget);
    await volver(app);

    await leer(app, '10.120');
    expect(find.text('Vencido hace 120 km'), findsOneWidget);
    await irAPlanes(app);
    expect(find.text('Vencido'), findsOneWidget);
    expect(find.textContaining('Cada 3.000 km'), findsOneWidget);
    await app.tocar('Ya lo hice');
    expect(find.text('Cambiar aceite de motor'), findsOneWidget);
    await app.escribir('Odómetro (opcional)', '10.120');
    await app.tocar('Guardar');
    expect(find.text('Pendiente'), findsOneWidget);
    expect(find.textContaining('Faltan 3.000 km'), findsOneWidget);
  });

  testWidgets('el formulario dice qué falta y no deja repetir', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await irAPlanes(app);
    await app.tocar('Nuevo plan');
    await app.tocar('Lo dice el manual');
    await app.tocar('Guardar');
    expect(
      find.text('Escribe los kilómetros, el tiempo o ambos'),
      findsOneWidget,
    );
    expect(find.text('Este dato es obligatorio'), findsNWidgets(2));
    await volver(app);
    await planear(app, 'bujia', 'Cambiar bujía', meses: '12');
    expect(find.textContaining('Cada 12 meses'), findsOneWidget);
    await app.tocar('Nuevo plan');
    await app.tocar(find.byType(InputDecorator).first);
    await app.escribir('Buscar', 'bujia');
    await app.tocar('Cambiar bujía');
    expect(find.text('Ya hay un plan para esto'), findsOneWidget);
  });

  testWidgets('quitar un plan se puede deshacer', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await irAPlanes(app);
    await planear(app, 'bujia', 'Cambiar bujía', meses: '12');
    await app.tocar('Cambiar bujía');
    await app.tocar(find.byTooltip('Quitar plan'));
    expect(find.text('Cambiar bujía'), findsNothing);
    await app.tocar('Deshacer');
    expect(find.text('Cambiar bujía'), findsOneWidget);
  });

  testWidgets('las notificaciones siguen a los planes de cada moto', (
    tester,
  ) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await irAPlanes(app);
    await planear(
      app,
      'cadena',
      'Lubricar cadena',
      km: '500',
      desdeKm: '9.000',
    );
    await volver(app);
    expect(app.avisador.programados, isEmpty, reason: 'están apagadas');
    await app.tocar('Moto');
    await app.esperarAviso();
    await app.bajarHasta('Avisos');
    await app.tocar('Avisos');
    await app.tocar('Avisar con notificaciones');
    await app.tocar('Cada mes');
    await app.tocar(find.text('Nunca').last);

    final [vencido, lectura] = app.avisador.programados;
    expect(vencido.fecha, app.hoy.masDias(7));
    expect(vencido.titulo, 'La Negra: mantenimiento');
    expect(vencido.texto, 'Vencido: Lubricar cadena');
    expect(lectura.fecha, app.hoy.masDias(14));
    expect(lectura.titulo, '¿Cuánto marca La Negra?');
    await volver(app);

    // Con otra moto activa, el aviso abre la suya.
    await app.tocar('Inicio');
    await app.tocar('La Negra');
    await app.tocar('Agregar otra moto');
    await app.crearMoto(apodo: 'Otra');
    expect(app.avisador.programados, hasLength(2));
    app.avisador.tocar(vencido.ruta);
    await tester.pumpAndSettle();
    expect(find.text('Lubricar cadena'), findsOneWidget);
    await app.tocar('Ya lo hice');
    await app.escribir('Odómetro (opcional)', '10.000');
    await app.tocar('Guardar');
    expect(
      app.avisador.programados.map((a) => a.titulo),
      ['¿Cuánto marca La Negra?'],
      reason: 'hecho, ya no hay nada vencido',
    );
  });

  testWidgets('se puede usar con el texto al 200 %', (tester) async {
    final app = await AppDePrueba.abrir(tester, escala: 2);
    await app.crearMoto();
    await irAPlanes(app);
    await planear(
      app,
      'cadena',
      'Lubricar cadena',
      km: '500',
      meses: '1',
      desdeKm: '9.000',
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await app.tocar('Lubricar cadena');
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}
