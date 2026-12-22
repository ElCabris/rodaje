import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/composicion.dart';

import '../apoyo/app_de_prueba.dart';
import '../apoyo/texto_pdf.dart';

// Datos ficticios.
void main() {
  // Un PNG de 1×1 píxel.
  final png = base64.decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGP4z8DwHwAFAAH/'
    'iZk9HQAAAABJRU5ErkJggg==',
  );

  Future<AppDePrueba> conHistoria(
    WidgetTester tester, {
    Map<String, Uint8List>? guardados,
    double escala = 1,
  }) async {
    final app = await AppDePrueba.abrir(
      tester,
      escala: escala,
      cambios: [
        if (guardados != null)
          guardarArchivoProvider.overrideWithValue((nombre, bytes) async {
            guardados[nombre] = bytes;
            return true;
          }),
      ],
    );
    final carpeta = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('fotos'),
    ))!;
    addTearDown(() => carpeta.delete(recursive: true));
    await tester.runAsync(
      () => File('${carpeta.path}/${'a' * 64}').writeAsBytes(png),
    );
    app.fotos.carpeta = carpeta;

    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Mantenimiento');
    await app.escribir('Descripción', 'Cambio de bobina');
    await app.tocar('Elegir fotos');
    await app.tocar('Taller y notas');
    await app.escribir('Taller', 'TALLER-SECRETO');
    await app.escribir('Mecánico', 'MECANICO-SECRETO');
    await app.escribir('Nota', 'NOTA-PRIVADA');
    await app.tocar('Guardar');
    await app.esperarAviso();
    await app.tocar('Registrar');
    await app.tocar('Falla');
    await app.escribir('¿Qué le pasa?', 'Ruido al frenar');
    await app.tocar('Guardar');
    await app.esperarAviso();

    await app.tocar('Moto');
    await app.bajarHasta('Vender o compartir');
    await app.tocar('Vender o compartir');
    await app.tocar('Informe de venta');
    return app;
  }

  /// Generar el PDF lee las fotos del disco, que el reloj falso no espera.
  Future<void> esperarArchivo(
    WidgetTester tester,
    Map<String, Uint8List> guardados,
  ) async {
    for (var i = 0; i < 100 && guardados.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('se elige qué va, y lo que se quita queda dicho en el PDF', (
    tester,
  ) async {
    final guardados = <String, Uint8List>{};
    final app = await conHistoria(tester, guardados: guardados);
    expect(
      find.text('Fallas sin arreglar: 1. Mantenimientos vencidos: 0.'),
      findsOneWidget,
    );
    expect(
      find.text('Ningún anuncio vigente. Faltan 3 para estimar un rango.'),
      findsOneWidget,
    );
    await app.bajarHasta('Agregar anuncio');
    expect(find.text('Agregar anuncio'), findsOneWidget);
    await app.subir();

    await app.tocar('Reparaciones pendientes');
    expect(
      find.text(
        'Fallas sin arreglar: 1. Mantenimientos vencidos: 0.\n'
        'El PDF dirá que omitiste esta sección.',
      ),
      findsOneWidget,
    );
    // Los documentos se piden a propósito.
    expect(
      find.text(
        'Vigencias y si hay multas pendientes, sin números de póliza ni de '
        'comparendo\nEl PDF dirá que omitiste esta sección.',
      ),
      findsOneWidget,
    );
    await app.tocar('Documentos y multas');

    await app.bajarHasta('Fotos y facturas');
    expect(
      find.text('0 de 2 elegidas\nEl PDF dirá que omitiste esta sección.'),
      findsOneWidget,
    );
    await app.tocar('Fotos y facturas');
    await app.bajarHasta('Elegir todas');
    await app.tocar('Elegir todas');
    expect(find.text('Quitar todas'), findsOneWidget);
    await tester.ensureVisible(find.text('Mantenimiento del 20 abr 2026').last);
    await tester.pumpAndSettle();
    expect(find.text('Mantenimiento del 20 abr 2026'), findsNWidgets(2));
    await app.tocar(find.text('Mantenimiento del 20 abr 2026').last);
    await app.subir();
    await app.bajarHasta('1 de 2 elegidas');

    await app.bajarHasta('Placa y VIN');
    expect(find.text('No salen nunca en el informe.'), findsNWidgets(2));

    await app.bajarHasta('Exportar PDF');
    await tester.tap(find.text('Exportar PDF'));
    await esperarArchivo(tester, guardados);
    expect(find.text('Archivo guardado'), findsOneWidget);

    final s = textoDelPdf(guardados['rodaje-informe-2026-04-20.pdf']!);
    expect(
      s,
      contains(
        'El propietario no incluyó: historial financiero, reparaciones '
        'pendientes.',
      ),
    );
    expect(s, contains('Cambio de bobina'));
    expect(s, contains('Mantenimiento del 20 abr 2026'));
    expect(s, contains('SOAT Sin vigencia declarada'));
    expect(s, contains('Multas pendientes Ninguna declarada'));
    expect(s, isNot(contains('Ruido al frenar')));
    expect(s, isNot(contains('Esta foto no se pudo incluir.')));
    for (final privado in [
      'NOTA-PRIVADA',
      'TALLER-SECRETO',
      'MECANICO-SECRETO',
      'La Negra',
    ]) {
      expect(s, isNot(contains(privado)), reason: privado);
    }
    expect(
      contenidoDelPdf(guardados.values.single),
      contains('/Subtype/Image'),
      reason: 'la foto elegida va dentro',
    );
  });

  testWidgets('la nota se puede incluir a propósito', (tester) async {
    final guardados = <String, Uint8List>{};
    final app = await conHistoria(tester, guardados: guardados);
    await app.bajarHasta('Incluir las notas de los mantenimientos');
    await app.tocar('Incluir las notas de los mantenimientos');
    await app.bajarHasta('Exportar PDF');
    await tester.tap(find.text('Exportar PDF'));
    await esperarArchivo(tester, guardados);
    final s = textoDelPdf(guardados.values.single);
    expect(s, contains('NOTA-PRIVADA'));
    expect(s, isNot(contains('TALLER-SECRETO')));
  });

  testWidgets('la vista previa guarda el mismo PDF que muestra', (
    tester,
  ) async {
    final guardados = <String, Uint8List>{};
    final app = await conHistoria(tester, guardados: guardados);
    await app.bajarHasta('Vista previa');
    await tester.tap(find.text('Vista previa'));
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      if (find
          .text('Esto es exactamente lo que se comparte.')
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }
    expect(
      find.text('Esto es exactamente lo que se comparte.'),
      findsOneWidget,
    );
    // Sin el teléfono no se dibujan las páginas; la transición sí termina.
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byTooltip('Guardar'));
    await esperarArchivo(tester, guardados);
    expect(
      textoDelPdf(guardados.values.single),
      contains(
        'El propietario no incluyó: historial financiero, documentos y '
        'multas, fotos y facturas.',
      ),
    );
  });

  testWidgets('a 200 % de texto no se corta nada', (tester) async {
    final app = await conHistoria(tester, escala: 2);
    await app.bajarHasta('Fotos y facturas');
    await app.tocar('Fotos y facturas');
    await app.bajarHasta('Elegir todas');
    await app.bajarHasta('Exportar PDF');
    expect(find.text('Vista previa'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}
