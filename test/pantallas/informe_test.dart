import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart' show CheckboxListTile;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/app.dart';
import 'package:rodaje/composicion.dart';
import 'package:rodaje/features/fuel/domain/revisar.dart';
import 'package:rodaje/features/fuel/domain/tanqueada.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/maintenance/domain/revisar_intervencion.dart';
import 'package:rodaje/features/report/domain/anuncios.dart';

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
    // Las descripciones y los síntomas son texto libre: se avisa.
    expect(find.textContaining('La descripción de cada'), findsOneWidget);
    await app.bajarHasta(
      'El síntoma de cada falla es texto libre y se comparte tal como lo '
      'escribiste. Revisa que no diga nada privado.',
    );
    await app.bajarHasta('Agregar anuncio');
    expect(find.text('Agregar anuncio'), findsOneWidget);
    await app.subir();

    await app.tocar('Reparaciones pendientes');
    expect(find.textContaining('El síntoma de cada falla'), findsNothing);
    expect(
      find.text(
        'Fallas sin arreglar: 1. Mantenimientos vencidos: 0.\n'
        'El PDF dirá que omitiste esta sección.',
      ),
      findsOneWidget,
    );
    // Los documentos se piden a propósito.
    await app.bajarHasta('Documentos y multas');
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
    expect(find.textContaining('pueden mostrar la placa'), findsNothing);
    await app.tocar('Fotos y facturas');
    await app.bajarHasta(
      'Las fotos, sobre todo las facturas, pueden mostrar la placa, tu nombre, '
      'el taller o una dirección. Revisa cada una antes de compartirla.',
    );
    await app.bajarHasta('Elegir todas');
    await tester.ensureVisible(find.text('Mantenimiento del 20 abr 2026').last);
    await tester.pumpAndSettle();
    expect(find.text('Mantenimiento del 20 abr 2026'), findsNWidgets(2));
    expect(find.text('Es una factura'), findsNothing);
    await app.subir();
    await app.bajarHasta('Elegir todas');
    await app.tocar('Elegir todas');
    await app.tocar('Quitar todas');
    // Solo una foto elegida se puede marcar como factura.
    expect(find.text('Es una factura'), findsNothing);
    await app.tocar(find.text('Mantenimiento del 20 abr 2026').first);
    await app.bajarHasta('Es una factura');
    await app.tocar('Es una factura');
    await app.subir();
    await app.bajarHasta('1 de 2 elegidas');

    await app.bajarHasta('Placa y VIN');
    expect(
      find.text(
        'El informe no los incluye, pero una foto o un texto tuyo puede '
        'mostrarlos.',
      ),
      findsNWidgets(2),
    );

    await app.bajarHasta('Exportar PDF');
    await tester.tap(find.text('Exportar PDF'));
    await esperarArchivo(tester, guardados);
    expect(find.text('Archivo guardado'), findsOneWidget);

    final s = textoDelPdf(guardados['rodaje-informe-2026-04-20.pdf']!);
    expect(
      s,
      contains(
        'El propietario no incluyó: consumo, historial financiero, '
        'reparaciones pendientes. Este informe no incluye valoración.',
      ),
    );
    expect(s, contains('Descripción: Cambio de bobina'));
    expect(s, contains('no el contenido de las imágenes'));
    expect(s, contains('Factura: Mantenimiento del 20 abr 2026'));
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
        'El propietario no incluyó: consumo, historial financiero, documentos '
        'y multas, fotos y facturas.',
      ),
    );
  });

  /// Guarda sin pasar por los formularios, con la misma base que ve la app.
  Future<void> guardar(
    WidgetTester tester,
    AppDePrueba app,
    Future<void> Function(Entorno e, String motoId) accion,
  ) async {
    final c = ProviderScope.containerOf(tester.element(find.byType(RodajeApp)));
    final moto = await app.base.select(app.base.vehicles).getSingle();
    await accion(await c.read(entornoProvider.future), moto.id);
    await tester.pumpAndSettle();
  }

  Future<void> conAnuncios(WidgetTester tester, AppDePrueba app, int cuantos) =>
      guardar(tester, app, (e, id) async {
        for (var i = 0; i < cuantos; i++) {
          await e.anuncios.agregar(
            id,
            DatosAnuncio(
              vistoEl: Fecha(2026, 4, 1),
              precio: aCentesimas(8000000 + 500000 * i),
              fuente: 'Feria ficticia',
            ),
          );
        }
      });

  CheckboxListTile casilla(WidgetTester tester, String titulo) => tester.widget(
    find.ancestor(
      of: find.text(titulo),
      matching: find.byType(CheckboxListTile),
    ),
  );

  testWidgets('la valoración se bloquea con menos de 3 anuncios, y dice por '
      'qué', (tester) async {
    final app = await conHistoria(tester);
    await conAnuncios(tester, app, 2);
    await app.bajarHasta('Valoración');
    final bloqueada = casilla(tester, 'Valoración');
    expect((bloqueada.value, bloqueada.onChanged), (false, null));
    expect(
      find.text(
        'No se puede incluir todavía. 2 anuncios vigentes. Falta 1 para '
        'estimar un rango.\nEl PDF solo dirá que no incluye valoración.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('El comprador verá'), findsNothing);

    // Con el tercero se puede, pero sigue apagada hasta que se pida.
    await conAnuncios(tester, app, 1);
    expect(casilla(tester, 'Valoración').value, isFalse);
    await app.tocar('Valoración');
    expect(casilla(tester, 'Valoración').value, isTrue);
    expect(
      find.text(
        r'El comprador verá el rango completo: $ 8.000.000 – $ 8.500.000.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('el consumo se pide aparte, y la tabla dentro de él', (
    tester,
  ) async {
    final guardados = <String, Uint8List>{};
    final app = await conHistoria(tester, guardados: guardados);
    await app.bajarHasta('Consumo');
    expect(casilla(tester, 'Consumo').value, isFalse);
    await app.tocar('Consumo');
    expect(
      find.text(
        'Todavía no hay una muestra suficiente: el PDF lo dirá sin dar una '
        'cifra.',
      ),
      findsOneWidget,
    );
    const tabla = 'Incluir la tabla de tanqueadas';
    expect(find.text(tabla), findsNothing, reason: 'no hay tanqueadas');

    await guardar(tester, app, (e, id) async {
      final b = BorradorTanqueada(
        fecha: Fecha(2026, 4, 10),
        completa: true,
        ml: galonesAMl(2),
        precioUnitario: aCentesimas(16000),
        estacion: 'ESTACION-SECRETA',
      );
      await e.combustible.guardar(
        id,
        b,
        revisarTanqueada(
          b,
          hoy: app.hoy,
          linea: const [],
          tableros: const [],
          previas: const [],
          capacidadMl: null,
        ),
      );
    });
    await app.bajarHasta(tabla);
    expect(casilla(tester, tabla).value, isFalse);
    await app.tocar(tabla);
    await app.bajarHasta('Exportar PDF');
    await tester.tap(find.text('Exportar PDF'));
    await esperarArchivo(tester, guardados);
    final s = textoDelPdf(guardados.values.single);
    expect(s, contains('Muestra insuficiente'));
    expect(s, contains('10 abr 2026 2,00 gal sí'));
    expect(s, isNot(contains('ESTACION-SECRETA')));
  });

  testWidgets('avisa que las observaciones de los trabajos no se muestran', (
    tester,
  ) async {
    final app = await conHistoria(tester);
    final aviso = find.textContaining('se encontró en los trabajos no sale');
    expect(aviso, findsNothing);
    await guardar(tester, app, (e, id) async {
      final b = BorradorIntervencion(
        fecha: Fecha(2026, 4, 10),
        trabajos: const [
          Trabajo('sistema.air_filter.clean', hallazgo: 'muy sucio'),
        ],
      );
      await e.taller.guardar(
        id,
        b,
        revisarIntervencion(
          b,
          hoy: app.hoy,
          linea: const [],
          tableros: const [],
        ),
      );
    });
    expect(aviso, findsOneWidget);
    await app.tocar('Historial de mantenimiento');
    expect(aviso, findsNothing, reason: 'sin el historial no hay qué avisar');
  });

  testWidgets('a 200 % de texto no se corta nada', (tester) async {
    final app = await conHistoria(tester, escala: 2);
    await conAnuncios(tester, app, 3);
    await app.bajarHasta('Consumo');
    await app.tocar('Consumo');
    await app.bajarHasta('Valoración');
    await app.tocar('Valoración');
    await app.bajarHasta('Fotos y facturas');
    await app.tocar('Fotos y facturas');
    await app.bajarHasta('Elegir todas');
    await app.tocar('Elegir todas');
    await app.bajarHasta('Exportar PDF');
    expect(find.text('Vista previa'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}
