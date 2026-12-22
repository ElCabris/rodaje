import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/rutas.dart';

import '../apoyo/app_de_prueba.dart';

void main() {
  Future<void> irAAvisos(AppDePrueba app) async {
    await app.tocar('Moto');
    // Con el texto grande queda más abajo y la lista aún no lo ha creado.
    await app.tester.scrollUntilVisible(
      find.text('Avisos'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await app.tocar('Avisos');
  }

  /// La moto se crea con la hora real: el «hoy» de la prueba parte de ahí.
  void ponerHoy(AppDePrueba app, int dias) =>
      app.hoy = Fecha.deInstante(DateTime.now()).masDias(dias);

  testWidgets('no pide permiso hasta que se activan', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    ponerHoy(app, 0);
    await app.crearMoto();
    expect(app.avisador.preguntas, 0);
    expect(app.avisador.programados, isEmpty);

    await irAAvisos(app);
    await app.tocar('Avisar con notificaciones');
    expect(app.avisador.preguntas, 1);
    final aviso = app.avisador.programados.single;
    expect(aviso.fecha, app.hoy.masDias(30));
    expect(aviso.ruta, Rutas.respaldo);

    await app.tocar('Cada mes');
    await app.tocar(find.text('Cada semana').last);
    expect(app.avisador.programados.single.fecha, app.hoy.masDias(7));
    await app.tocar('Avisar con notificaciones');
    expect(app.avisador.programados, isEmpty);
  });

  testWidgets('si Android los bloquea lo explica', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    app.avisador.permiso = false;
    await app.crearMoto();
    await irAAvisos(app);
    await app.tocar('Avisar con notificaciones');
    expect(find.textContaining('Android los tiene bloqueados'), findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isFalse,
    );
  });

  testWidgets('Inicio lo recuerda sin notificaciones', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    ponerHoy(app, 31);
    await app.crearMoto();
    expect(find.text('Haz un respaldo de tu moto'), findsOneWidget);
    expect(find.text('Todavía no has guardado un respaldo'), findsOneWidget);
    await app.tocar('Haz un respaldo de tu moto');
    expect(find.text('Contraseña'), findsOneWidget);
  });

  testWidgets('tocar un aviso abre su pantalla', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    app.avisador.tocar(Rutas.respaldo);
    await tester.pumpAndSettle();
    expect(find.text('Contraseña'), findsOneWidget);
    await app.tocar(find.byType(BackButton));
    expect(find.text('Distancia real'), findsOneWidget);
  });

  testWidgets('un aviso que llega antes que los datos espera', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    app.avisador.tocar(Rutas.respaldo);
    await tester.pumpAndSettle();
    expect(find.text('¿Qué moto tienes?'), findsOneWidget);
    await app.crearMoto();
    expect(find.text('Contraseña'), findsOneWidget);
  });

  testWidgets('avisa antes de que venza el SOAT y abre sus documentos', (
    tester,
  ) async {
    final app = await AppDePrueba.abrir(tester);
    ponerHoy(app, 0);
    await app.crearMoto();
    await app.bajarHasta('Documentos y multas');
    await app.tocar('Documentos y multas');
    await app.tocar(
      find.descendant(
        of: find.ancestor(
          of: find.text('SOAT'),
          matching: find.byType(ListTile),
        ),
        matching: find.widgetWithText(FilledButton, 'Registrar'),
      ),
    );
    await app.tocar('Guardar');
    await app.esperarAviso();
    await app.tocar(find.byType(BackButton));
    await irAAvisos(app);
    await app.tocar('Avisar con notificaciones');

    final vence = vencimientoPropuesto(app.hoy, 12);
    final soat = [
      for (final a in app.avisador.programados)
        if (a.ruta.startsWith(Rutas.documentos)) a,
    ];
    expect(
      [for (final a in soat) a.fecha],
      [vence.masDias(-30), vence, vence.masDias(1)],
    );
    expect(soat.first.titulo, 'La Negra: SOAT');
    expect(soat.first.texto, startsWith('Vence en 30 días, el '));
    expect(soat[1].texto, 'Vence hoy');
    expect(soat.last.texto, startsWith('Venció el '));

    app.avisador.tocar(soat.first.ruta);
    await tester.pumpAndSettle();
    expect(find.text('Multas'), findsOneWidget);
  });

  testWidgets('los avisos con el texto al 200 %', (tester) async {
    final app = await AppDePrueba.abrir(tester, escala: 2);
    await app.crearMoto();
    await irAAvisos(app);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}
