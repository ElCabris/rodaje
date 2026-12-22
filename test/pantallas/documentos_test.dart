import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoyo/app_de_prueba.dart';

void main() {
  /// Sin nada urgente, la tarjeta va al final de Inicio.
  Future<void> irADocumentos(AppDePrueba app) async {
    await app.tocar('Inicio');
    await app.bajarHasta('Documentos y multas');
    await app.tocar('Documentos y multas');
  }

  Future<void> volver(AppDePrueba app) =>
      app.tocar(find.byType(BackButton).first);

  /// El botón de la tarjeta de [documento]: «Registrar» o «Renovar».
  Finder boton(String documento, String texto) => find.descendant(
    of: find.ancestor(
      of: find.text(documento),
      matching: find.byType(ListTile),
    ),
    matching: find.widgetWithText(FilledButton, texto),
  );

  testWidgets('el SOAT pagado queda vigente y su pago en los gastos', (
    tester,
  ) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.bajarHasta('Documentos y multas');
    expect(
      find.text(
        'SOAT: sin registrar\nTecnomecánica: sin registrar\n'
        'Multas: Sin multas registradas',
      ),
      findsOneWidget,
    );

    await irADocumentos(app);
    expect(
      find.textContaining('no consulta a ninguna entidad'),
      findsOneWidget,
    );
    await app.tocar(boton('SOAT', 'Registrar'));
    // Propone un año desde hoy, hasta el día antes del aniversario.
    expect(find.text('20 abr 2026'), findsOneWidget);
    expect(find.text('19 abr 2027'), findsOneWidget);
    expect(find.text('Aseguradora'), findsOneWidget);
    expect(
      find.text('Privado: no sale en el informe ni en las exportaciones'),
      findsNWidgets(2),
    );
    await app.escribir('Número de póliza o certificado', 'POLIZA-FICTICIA');
    await app.tocar('Anotar lo pagado');
    await app.tocar('Guardar');
    expect(find.text('Este dato es obligatorio'), findsOneWidget);
    await app.escribir('¿Cuánto fue?', '560.000');
    await app.tocar('Guardar');
    await app.esperarAviso();

    expect(
      find.text('Vigente\nVence en 364 días · Cubre hasta el 19 abr 2027'),
      findsOneWidget,
    );
    expect(find.text('20 abr 2026 – 19 abr 2027'), findsOneWidget);
    expect(find.text('\$ 560.000'), findsOneWidget);
    expect(boton('SOAT', 'Renovar'), findsOneWidget);

    // Renovar propone empezar cuando vence el anterior.
    await app.tocar(boton('SOAT', 'Renovar'));
    expect(find.text('20 abr 2027'), findsOneWidget);
    expect(find.text('19 abr 2028'), findsOneWidget);
    await volver(app);
    await volver(app);

    await app.bajarHasta('Documentos y multas');
    expect(find.textContaining('SOAT: Vence en 364 días'), findsOneWidget);
    await app.tocar('Historial');
    expect(find.text('SOAT'), findsOneWidget);
    expect(find.textContaining('560.000'), findsWidgets);
  });

  testWidgets('corregir y borrar un documento, con deshacer', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await irADocumentos(app);
    await app.tocar(boton('Tecnomecánica', 'Registrar'));
    expect(find.text('Centro de diagnóstico (CDA)'), findsOneWidget);
    await app.escribir('Centro de diagnóstico (CDA)', 'CDA Ficticio');
    await app.tocar('Guardar');
    await app.esperarAviso();
    expect(find.text('CDA Ficticio'), findsOneWidget);

    await app.tocar('CDA Ficticio');
    await app.tocar(find.byTooltip('Borrar'));
    expect(find.text('¿Borrar este documento?'), findsOneWidget);
    await app.tocar(find.widgetWithText(FilledButton, 'Borrar'));
    expect(find.text('CDA Ficticio'), findsNothing);
    expect(boton('Tecnomecánica', 'Registrar'), findsOneWidget);
    await app.tocar('Deshacer');
    expect(find.text('CDA Ficticio'), findsOneWidget);
  });

  testWidgets('un documento propio necesita nombre', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await irADocumentos(app);
    await app.tocar('Otro documento');
    await app.tocar('Guardar');
    expect(find.text('Este dato es obligatorio'), findsOneWidget);
    await app.escribir('Nombre del documento', 'Permiso ficticio');
    await app.tocar('Guardar');
    await app.esperarAviso();
    expect(find.text('Otros documentos'), findsOneWidget);
    expect(find.text('Permiso ficticio'), findsOneWidget);
    expect(find.text('Sin fecha de vencimiento'), findsOneWidget);
  });

  testWidgets('una multa pendiente, pagada y anulada', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await irADocumentos(app);
    expect(find.text('Sin multas registradas'), findsOneWidget);
    await app.tocar(boton('Multas', 'Registrar'));
    await app.escribir('Código o motivo', 'C02');
    await app.escribir('Valor', '604.275');
    await app.escribir('Número de comparendo u orden', 'COMPARENDO-FICTICIO');
    await app.tocar('Guardar');
    await app.esperarAviso();
    expect(find.text('1 pendiente por \$ 604.275'), findsOneWidget);
    expect(find.text('20 abr 2026 · \$ 604.275 · Pendiente'), findsOneWidget);

    // Con una multa pendiente, Inicio la muestra arriba, junto a mantenimiento.
    await volver(app);
    await app.subir();
    final arriba = tester.getTopLeft(find.text('Documentos y multas')).dy;
    expect(arriba, lessThan(tester.getTopLeft(find.text('Este mes')).dy));
    expect(
      find.textContaining('Multas: 1 pendiente por \$ 604.275'),
      findsOneWidget,
    );
    await app.tocar('Documentos y multas');

    await app.tocar('C02');
    await app.tocar('Pagada');
    // Propone lo que dice la multa.
    expect(
      find.descendant(
        of: find.widgetWithText(TextField, 'Cuánto pagaste'),
        matching: find.text('604.275'),
      ),
      findsOneWidget,
    );
    await app.tocar('Guardar');
    await app.esperarAviso();
    expect(find.text('Sin multas pendientes'), findsOneWidget);
    await volver(app);
    await app.tocar('Historial');
    expect(find.text('Multa C02'), findsOneWidget);

    await irADocumentos(app);
    await app.tocar('C02');
    await app.tocar('Anulada');
    expect(
      find.text('Impugnada o anulada no suma nada a los gastos'),
      findsOneWidget,
    );
    await app.tocar('Guardar');
    await app.esperarAviso();
    expect(find.text('20 abr 2026 · \$ 604.275 · Anulada'), findsOneWidget);
    await volver(app);
    await app.tocar('Historial');
    expect(find.text('Multa C02'), findsNothing);
  });

  testWidgets('la ficha de la moto resume documentos y multas', (tester) async {
    final app = await AppDePrueba.abrir(tester);
    await app.crearMoto();
    await app.tocar('Moto');
    await app.bajarHasta('Documentos y multas');
    expect(
      find.text(
        'SOAT: Sin registrar\nTecnomecánica: Sin registrar\n'
        'Sin multas registradas',
      ),
      findsOneWidget,
    );
    await app.tocar('Documentos y multas');
    expect(find.text('Multas'), findsOneWidget);
  });
}
