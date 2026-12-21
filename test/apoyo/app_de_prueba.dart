import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/app.dart';
import 'package:rodaje/avisos.dart';
import 'package:rodaje/composicion.dart';
import 'package:rodaje/data/db/base.dart';

import 'avisador_de_prueba.dart';
import 'fotos_de_prueba.dart';

/// Maneja la app como lo haría una persona: por lo que se lee en pantalla.
class Manejo {
  Manejo(this.tester);
  final WidgetTester tester;

  Future<void> escribir(String etiqueta, String texto) async {
    // El último es el del diálogo, si hay uno abierto.
    final campo = find.widgetWithText(TextField, etiqueta).last;
    await tester.ensureVisible(campo);
    await tester.enterText(campo, texto);
    await tester.pump();
  }

  Future<void> tocar(Object que) async {
    final f = que is Finder ? que : find.text('$que');
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
    await tester.tap(f.first);
    await tester.pumpAndSettle();
  }

  /// Deja vencer el aviso con «Deshacer», que tapa la parte de abajo.
  Future<void> esperarAviso() async {
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
  }

  /// Baja por la lista de la pantalla que se ve hasta [texto].
  Future<void> bajarHasta(String texto) async {
    await tester.scrollUntilVisible(
      find.text(texto),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
  }

  /// Vuelve al principio de la lista de la pantalla que se ve.
  Future<void> subir() async {
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 5000));
    await tester.pumpAndSettle();
  }

  /// Elige una opción de una lista desplegable.
  Future<void> elegir(String etiqueta, String opcion) async {
    await tocar(
      find.ancestor(
        of: find.text(etiqueta),
        matching: find.byWidgetPredicate((w) => w is DropdownButtonFormField),
      ),
    );
    // La lista abierta queda encima del campo.
    await tester.tap(find.text(opcion).last);
    await tester.pumpAndSettle();
  }

  Future<void> crearMoto({
    String apodo = 'La Negra',
    String km = '10.000',
    String? litros,
  }) async {
    await escribir('Nombre', apodo);
    await escribir('Marca', 'Ficticia');
    await escribir('Modelo', 'Uno');
    await escribir('Odómetro actual', km);
    if (litros != null) {
      await tocar('Más datos');
      await escribir('Capacidad del tanque', litros);
    }
    await tocar('Guardar');
  }
}

/// La app completa sobre una base en memoria.
final class AppDePrueba extends Manejo {
  AppDePrueba._(super.tester, this.base);

  static Future<AppDePrueba> abrir(
    WidgetTester tester, {
    List<Override> cambios = const [],
    Exception? fallo,
    double escala = 1,
  }) async {
    // Tocar algo tapado es un fallo de la pantalla, no un aviso.
    WidgetController.hitTestWarningShouldBeFatal = true;
    // Un teléfono corriente, para que los cortes de texto salgan aquí.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    tester.platformDispatcher.textScaleFactorTestValue = escala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final base = BaseRodaje(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    final app = AppDePrueba._(tester, base);
    // Abrir la base usa trabajo asíncrono real, que el reloj falso no avanza.
    final entorno = await tester.runAsync(() => Entorno.abrir(base));
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          entornoProvider.overrideWith((ref) {
            ref.onDispose(base.close);
            if (fallo != null) throw fallo;
            return entorno!;
          }),
          hoyProvider.overrideWithValue(() => app.hoy),
          avisadorProvider.overrideWithValue(app.avisador),
          fotosProvider.overrideWithValue(app.fotos),
          ...cambios,
        ],
        child: const RodajeApp(),
      ),
    );
    // La base cierra con el árbol, antes de que se busquen relojes pendientes.
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    await tester.pumpAndSettle();
    return app;
  }

  final BaseRodaje base;
  final avisador = AvisadorDePrueba();
  final fotos = FotosDePrueba();

  /// El «hoy» de la app. Se puede adelantar durante la prueba.
  Fecha hoy = Fecha(2026, 4, 20);
}
