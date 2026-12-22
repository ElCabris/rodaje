import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/composicion.dart';

import '../apoyo/app_de_prueba.dart';

// Datos ficticios, con coma decimal y punto de miles como en Colombia.
const _csv =
    'Fecha;Kilometraje;Galones;Total\n'
    '20/04/2026;10.100;1,8;28.800\n'
    '20/04/2026;10.250;2;32.000\n'
    '30/02/2026;10.300;1;16.000\n'
    '20/04/2026;10.250;2;32.000\n';

void main() {
  Future<AppDePrueba> abrir(
    WidgetTester tester,
    String csv, {
    double escala = 1,
  }) async {
    final app = await AppDePrueba.abrir(
      tester,
      escala: escala,
      cambios: [
        elegirArchivoProvider.overrideWithValue(
          () async => ('otra-app.csv', utf8.encode(csv)),
        ),
      ],
    );
    await app.crearMoto();
    await app.tocar('Moto');
    await app.bajarHasta('Importar desde CSV');
    await app.tocar('Importar desde CSV');
    await app.tocar('Elegir archivo');
    return app;
  }

  Future<int> tanqueadas(WidgetTester tester, AppDePrueba app) async =>
      (await tester.runAsync(
        () => app.base
            .customSelect('SELECT count(*) AS n FROM fuel_fills')
            .getSingle(),
      ))!.read<int>('n');

  testWidgets('muestra qué entra y qué no antes de escribir, e importa en '
      'un solo paso', (tester) async {
    final app = await abrir(tester, _csv);
    expect(find.text('otra-app.csv'), findsOneWidget);
    expect(
      find.text('4 filas · De otra app u hoja de cálculo'),
      findsOneWidget,
    );
    expect(await tanqueadas(tester, app), 0);

    await app.bajarHasta('Antes de importar');
    expect(find.text('Se importarán 2 registros'), findsOneWidget);
    expect(find.text('1 con errores: no se importa'), findsOneWidget);
    expect(find.textContaining('1 posible duplicado'), findsOneWidget);
    await app.bajarHasta('Filas que no entran o se revisan');
    expect(
      find.textContaining('La fecha 30/02/2026 no existe'),
      findsOneWidget,
    );
    expect(find.textContaining(r'$ 28.800'), findsWidgets);

    await app.bajarHasta('Importar 2 registros');
    await app.tocar('Importar 2 registros');
    expect(find.text('Se importaron 2 registros'), findsOneWidget);
    expect(find.text('Importar desde CSV'), findsOneWidget, reason: 'volvió');
    expect(await tanqueadas(tester, app), 2);

    // El mismo archivo otra vez: todo es un posible duplicado.
    await app.esperarAviso();
    await app.tocar('Importar desde CSV');
    await app.tocar('Elegir archivo');
    await app.bajarHasta('Antes de importar');
    expect(find.text('No hay filas para importar'), findsWidgets);
    await app.bajarHasta('Importar también los posibles duplicados');
    await app.tocar('Importar también los posibles duplicados');
    await app.bajarHasta('Importar 3 registros');
    expect(find.text('Importar 3 registros'), findsOneWidget);
  });

  testWidgets('documentos y multas de Rodaje: se reconocen y se importan', (
    tester,
  ) async {
    final app = await abrir(
      tester,
      'Documento,Desde,Vence,Entidad,Fecha de pago,Importe (\$)\n'
      'SOAT,2026-03-01,2027-02-28,Aseguradora Ficticia,2026-03-01,400000\n'
      "'=Permiso ficticio,,2026-12-31,,,\n",
    );
    expect(find.text('2 filas · Exportación de Rodaje'), findsOneWidget);
    expect(find.text('Documentos'), findsOneWidget);
    // Vienen solo de Rodaje: no se ofrece leerlas como otra cosa.
    expect(find.text('Tanqueadas'), findsNothing);
    await app.bajarHasta('Antes de importar');
    expect(
      find.text(r'SOAT · 1 mar 2026 – 28 feb 2027 · $ 400.000'),
      findsOneWidget,
    );
    expect(find.text('=Permiso ficticio · 31 dic 2026'), findsOneWidget);
    await app.bajarHasta('Importar 2 registros');
    await app.tocar('Importar 2 registros');
    expect(find.text('Se importaron 2 registros'), findsOneWidget);
    final n = (await tester.runAsync(
      () => app.base
          .customSelect(
            'SELECT count(*) AS n FROM vehicle_documents d '
            'JOIN cost_lines c ON c.id = d.cost_line_id',
          )
          .getSingle(),
    ))!.read<int>('n');
    expect(n, 1, reason: 'el SOAT llega con su pago');
  });

  testWidgets('deshacer quita lo importado', (tester) async {
    final app = await abrir(tester, _csv);
    await app.bajarHasta('Importar 2 registros');
    await app.tocar('Importar 2 registros');
    expect(await tanqueadas(tester, app), 2);
    await app.tocar('Deshacer');
    final vivas = (await tester.runAsync(
      () => app.base
          .customSelect(
            "SELECT count(*) AS n FROM entries WHERE kind = 'fuel' "
            'AND deleted_at IS NULL',
          )
          .getSingle(),
    ))!.read<int>('n');
    expect(vivas, 0);
  });

  testWidgets('un archivo que no se puede leer lo dice y no ofrece importar', (
    tester,
  ) async {
    await abrir(tester, 'a,b\n"1,2\n');
    expect(
      find.text('El archivo tiene comillas sin cerrar y no se puede leer.'),
      findsOneWidget,
    );
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('cambiar el separador decimal cambia lo que se lee', (
    tester,
  ) async {
    final app = await abrir(tester, _csv);
    await app.bajarHasta('Punto: 1,234.5');
    await app.tocar('Punto: 1,234.5');
    await app.bajarHasta('Antes de importar');
    expect(find.text('Se importará 1 registro'), findsOneWidget);
    expect(find.text('2 con errores: no se importan'), findsOneWidget);
    await app.bajarHasta('Filas que no entran o se revisan');
    expect(
      find.textContaining('galones: «1,8» no es un número'),
      findsOneWidget,
    );
    // Con punto decimal, «32.000» son treinta y dos pesos.
    expect(find.textContaining(r'$ 32.000'), findsNothing);
    expect(find.textContaining(RegExp(r'\$ 32$')), findsWidgets);
  });

  testWidgets('al 200 % no se corta nada', (tester) async {
    final app = await abrir(tester, _csv, escala: 2);
    await app.bajarHasta('Antes de importar');
    await app.bajarHasta('Filas que no entran o se revisan');
    await app.bajarHasta('Importar 2 registros');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'las fechas con el mes primero se reconocen y se pueden voltear',
    (tester) async {
      final app = await abrir(
        tester,
        'Date,Description,Amount\n03/04/2026,Casco,100000\n'
        '04/20/2026,Guantes,50000\n',
      );
      await app.bajarHasta('Orden de la fecha');
      final orden = tester.widget<SegmentedButton<Object?>>(
        find.byWidgetPredicate(
          (w) =>
              w is SegmentedButton &&
              w.selected.first.toString().contains('OrdenFecha'),
        ),
      );
      expect(orden.selected.single.toString(), 'OrdenFecha.mesDia');
      await app.bajarHasta('Antes de importar');
      expect(find.text('Se importarán 2 registros'), findsOneWidget);
      await app.bajarHasta('Así quedan las primeras');
      expect(find.textContaining('4 mar 2026'), findsWidgets);
      expect(find.textContaining('3 abr 2026'), findsNothing);

      await app.subir();
      await app.bajarHasta('Día/mes: 20/04');
      await app.tocar('Día/mes: 20/04');
      await app.bajarHasta('Antes de importar');
      expect(find.text('Se importará 1 registro'), findsOneWidget);
      expect(find.text('1 con errores: no se importa'), findsOneWidget);
    },
  );
}
