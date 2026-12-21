import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:motor/motor.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:rodaje/app.dart';
import 'package:rodaje/composicion.dart';
import 'package:rodaje/features/settings/data/respaldos_en_archivo.dart';

import '../test/apoyo/app_de_prueba.dart';

/// Del alta a la restauración, con la base en disco y el cifrado reales. Solo
/// se sustituye el selector de archivos, que es una pantalla del sistema.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('registrar, respaldar, perder los datos y recuperarlos', (
    tester,
  ) async {
    final soporte = await getApplicationSupportDirectory();
    final carpeta = Directory(p.join(soporte.path, 'prueba'))
      ..createSync(recursive: true);
    addTearDown(() => carpeta.deleteSync(recursive: true));
    final archivo = File(p.join(carpeta.path, 'rodaje.db'));

    var hoy = Fecha(2026, 4, 1);
    (String, Uint8List)? guardado;
    Widget app() => ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [
        archivoBaseProvider.overrideWith((_) => archivo),
        hoyProvider.overrideWithValue(() => hoy),
        respaldosProvider.overrideWith(
          (ref) => RespaldosEnArchivo(
            base: () async => (await ref.read(entornoProvider.future)).base,
            archivo: () async => archivo,
            alReemplazar: () => ref.invalidate(entornoProvider),
            guardar: (nombre, bytes) async {
              guardado = (nombre, bytes);
              return true;
            },
            elegir: () async => guardado!.$2,
          ),
        ),
      ],
      child: const RodajeApp(),
    );

    final m = Manejo(tester);
    Future<void> esperar(String texto) async {
      final limite = DateTime.now().add(const Duration(seconds: 40));
      while (find.textContaining(texto).evaluate().isEmpty) {
        if (DateTime.now().isAfter(limite)) fail('No apareció «$texto»');
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
    }

    Future<void> tanquear(int dia, String km, String total) async {
      hoy = Fecha(2026, 4, dia);
      await m.tocar('Registrar');
      await m.tocar('Tanqueada');
      await m.escribir('Odómetro', km);
      await m.escribir('Precio', '16.000');
      await m.escribir('Pagaste', total);
      await m.tocar('Guardar');
    }

    await tester.pumpWidget(app());
    await esperar('¿Qué moto tienes?');
    await m.crearMoto(litros: '12');
    await esperar('Registra tu primera tanqueada');

    await tanquear(1, '10.000', '33.600');
    await tanquear(8, '10.290', '40.000');
    await esperar('116,0 km/gal en 290 km');

    hoy = Fecha(2026, 4, 10);
    await m.tocar('Moto');
    await m.tocar('Cambié el tablero');
    await m.escribir('Última lectura del tablero viejo', '10.350');
    await m.tocar('Continuar');
    await m.tocar('Confirmar el cambio');
    await esperar('Tablero 2');

    // 60 km en el tablero viejo y 145 en el nuevo.
    await tanquear(15, '145', '28.800');
    await esperar('113,9 km/gal en 205 km');

    await m.tocar('Registrar');
    await m.tocar('Lavada');
    await m.escribir('¿Cuánto fue?', '12.000');
    await m.escribir('Tipo de lavado', 'General');
    await m.tocar('Guardar');
    await m.tocar('Inicio');
    await esperar('2 tanques válidos');
    expect(find.text(r'$ 114.400'), findsNWidgets(2));

    await m.tocar('Moto');
    await m.tocar('Respaldo');
    await m.escribir('Contraseña', 'clave ficticia');
    await m.escribir('Repite la contraseña', 'clave ficticia');
    await m.tocar(find.text('Crear respaldo').last);
    await esperar('Respaldo comprobado y guardado');
    expect(guardado!.$1, endsWith('.bmoto'));
    expect(guardado!.$2.sublist(0, 5), 'BMOTO'.codeUnits);

    // Se pierde el teléfono: la app arranca sin nada.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    archivo.deleteSync();
    await tester.pumpWidget(app());
    await esperar('¿Qué moto tienes?');
    await m.tocar('Restaurar un respaldo');
    await m.tocar('Elegir archivo');
    await esperar('Este respaldo tiene contraseña');
    await m.escribir('Contraseña', 'clave ficticia');
    await m.tocar('Abrir');
    await esperar('Reemplazará todo');
    expect(find.textContaining('5 registros'), findsOneWidget);
    await m.tocar('Reemplazar');
    await esperar('2 tanques válidos');
    expect(find.text('10.495 km'), findsOneWidget);
    expect(find.text(r'$ 114.400'), findsNWidgets(2));

    // Y se puede seguir usando.
    await tanquear(20, '300', '24.000');
    await esperar('en 155 km');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
