import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/data/db/apertura.dart';

import '../apoyo/app_de_prueba.dart';

void main() {
  testWidgets('primer uso: pide la moto y lleva a Inicio', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    expect(find.text('¿Qué moto tienes?'), findsOneWidget);

    await app.tocar('Guardar');
    expect(find.text('Este dato es obligatorio'), findsNWidgets(4));

    await app.crearMoto();
    expect(find.text('La Negra'), findsOneWidget);
    expect(find.text('10.000 km'), findsOneWidget);
    expect(find.text('actualizado hoy'), findsOneWidget);
  });

  testWidgets('no guarda un dato opcional ilegible sin avisar', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.tocar('Más datos');
    await app.escribir('Capacidad del tanque', '1,2,3x');
    await app.crearMoto();
    expect(find.text('No se entiende este número'), findsOneWidget);
    expect(await app.base.select(app.base.vehicles).get(), isEmpty);
  });

  testWidgets('se agrega otra moto y se vuelve a la anterior', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('La Negra');
    await app.tocar('Agregar otra moto');
    await app.crearMoto(apodo: 'La Roja', km: '500');
    expect(find.text('500 km'), findsOneWidget);

    await app.tocar('La Roja');
    await app.tocar(find.widgetWithText(ListTile, 'La Negra'));
    expect(find.text('10.000 km'), findsOneWidget);
  });

  testWidgets('la transmisión y la alimentación se eligen de una lista', (
    tester,
  ) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto(litros: '12');
    await app.tocar('Moto');
    await app.tocar(find.byTooltip('Corregir la ficha'));
    await app.elegir('Transmisión', 'Automática de scooter');
    await app.elegir('Alimentación', 'Inyección');
    await app.tocar('Guardar');
    expect(
      find.textContaining('Automática de scooter · Inyección'),
      findsOneWidget,
    );
    await app.tocar(find.byTooltip('Corregir la ficha'));
    await app.elegir('Transmisión', 'No lo sé');
    await app.tocar('Guardar');
    expect(find.textContaining('Automática de scooter'), findsNothing);
    expect(find.textContaining('Inyección'), findsOneWidget);
  });

  testWidgets('corregir la ficha conserva lo que no se toca', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.tocar('Más datos');
    await app.escribir('Capacidad del tanque', '12,5');
    await app.crearMoto();
    await app.tocar('Moto');
    expect(find.textContaining('3,302 gal'), findsOneWidget);

    await app.tocar(find.byTooltip('Corregir la ficha'));
    expect(find.text('12,5'), findsOneWidget);
    await app.escribir('Modelo', 'Dos');
    await app.tocar('Guardar');
    expect(find.textContaining('Ficticia Dos'), findsOneWidget);
    expect(find.textContaining('3,302 gal'), findsOneWidget);
  });

  testWidgets('cambio de tablero: conflicto, corrección y efecto', (
    tester,
  ) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('Moto');
    await app.tocar('Cambié el tablero');

    await app.escribir('Última lectura del tablero viejo', '9.000');
    await app.tocar('Continuar');
    expect(find.text('Así no se puede aplicar'), findsOneWidget);
    final confirmar = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(confirmar.onPressed, isNull);

    // Atrás vuelve al paso 1 con lo escrito.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('9.000'), findsOneWidget);
    await app.escribir('Última lectura del tablero viejo', '10.560');
    await app.tocar('Sí, unos kilómetros');
    await app.escribir('Distancia sin tablero', '40');
    await app.tocar('Continuar');
    expect(find.textContaining('10.600 km reales'), findsOneWidget);

    await app.tocar('Confirmar el cambio');
    expect(find.text('Tablero cambiado'), findsOneWidget);
    await app.bajarHasta('Tableros');
    expect(find.textContaining('Tablero 2'), findsOneWidget);
    await app.bajarHasta('de 10.000 km a 10.560 km');
    expect(find.text('de 10.000 km a 10.560 km'), findsOneWidget);
  });

  testWidgets('si la base no abre lo explica y no ofrece borrar', (
    tester,
  ) async {
    await AppDePrueba.abrir(tester, fallo: const BaseMasNueva(9));
    expect(find.textContaining('Actualiza Rodaje'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    expect(find.bySubtype<ButtonStyleButton>(), findsOneWidget);
  });

  testWidgets('con el texto al 200 % nada se corta', (tester) async {
    final app = await AppDePrueba.abrir(tester, escala: 2);
    await app.crearMoto(apodo: 'Un nombre bastante largo para una moto');
    await app.tocar('Moto');
    await app.tocar('Cambié el tablero');
    await app.escribir('Última lectura del tablero viejo', '10.560');
    await app.tocar('Continuar');
    expect(tester.takeException(), isNull);
  });
}
