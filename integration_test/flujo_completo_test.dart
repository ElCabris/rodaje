import 'dart:convert';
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
import 'package:rodaje/core/fotos.dart';
import 'package:rodaje/core/widgets/miniatura.dart';
import 'package:rodaje/data/adjuntos/almacen.dart';
import 'package:rodaje/features/settings/data/respaldos_en_archivo.dart';

import '../test/apoyo/app_de_prueba.dart';

/// En el teléfono el teclado es el de verdad: tarda en abrirse y puede tapar el
/// botón justo antes de tocarlo. Se cierra primero, como haría una persona.
final class _ManejoConTeclado extends Manejo {
  _ManejoConTeclado(super.tester);

  @override
  Future<void> tocar(Object que) async {
    final foco = FocusManager.instance.primaryFocus;
    if (foco?.context?.findAncestorWidgetOfExactType<EditableText>() != null) {
      foco!.unfocus();
      await tester.pump(const Duration(milliseconds: 700));
    }
    await super.tocar(que);
  }
}

/// Entrega siempre la misma foto, con ubicación y datos ficticios, y la guarda
/// como si viniera de la galería.
final class _Galeria implements Fotos {
  _Galeria(this._almacen);
  final AlmacenDeAdjuntos _almacen;

  @override
  Future<Foto?> tomar() async => (await elegir()).single;

  @override
  Future<List<Foto>> elegir() async {
    final original = File('${_almacen.carpeta.path}.jpg')
      ..writeAsBytesSync(base64Decode(_foto));
    final f = await _almacen.guardarFoto(original);
    original.deleteSync();
    return [Foto(sha256: f.sha256, mime: f.mime, bytes: f.bytes)];
  }

  @override
  Future<String> ruta(String sha256) async => _almacen.archivo(sha256).path;
}

/// `test/data/adjuntos/foto_con_datos.jpg`: en el teléfono no se puede leer.
const _foto =
    '/9j/4AAQSkZJRgABAQAAAQABAAD/4QEIRXhpZgAATU0AKgAAAAgABQEPAAIAAAATAAAASg'
    'EQAAIAAAAPAAAAXgESAAMAAAABAAYAAAEyAAIAAAAUAAAAboglAAQAAAABAAAAggAAAABG'
    'QUJSSUNBTlRFLVNFQ1JFVE8AAE1PREVMTy1TRUNSRVRPAAAyMDI2OjEyOjIxIDEwOjAwOj'
    'AwAAAFAAEAAgAAAAJOAAAAAAIABQAAAAMAAADEAAMAAgAAAAJXAAAAAAQABQAAAAMAAADc'
    'AB0AAgAAAAsAAAD0AAAAAAAAAAYAAAABAAAADgAAAAEAAABNAAAAAgAAAEsAAAABAAAAIg'
    'AAAAEAAAAvAAAABTIwMjY6MTI6MjEAAP/hAEFodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8x'
    'LjAvADx4OnhtcG1ldGE+WE1QLVNFQ1JFVE88L3g6eG1wbWV0YT7//gAUQ09NRU5UQVJJTy'
    '1TRUNSRVRP/9sAQwADAgIDAgIDAwMDBAMDBAUIBQUEBAUKBwcGCAwKDAwLCgsLDQ4SEA0O'
    'EQ4LCxAWEBETFBUVFQwPFxgWFBgSFBUU/9sAQwEDBAQFBAUJBQUJFA0LDRQUFBQUFBQUFB'
    'QUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQU/8IAEQgAIAAwAwEi'
    'AAIRAQMRAf/EABcAAQEBAQAAAAAAAAAAAAAAAAUEBgj/xAAYAQADAQEAAAAAAAAAAAAAAA'
    'ADBQYECP/aAAwDAQACEAMQAAAB5wUceNkzSmlqZWAVz6K+1yTySi/lYNFxEFmCk3ettv/E'
    'AB0QAAMBAQADAQEAAAAAAAAAAAACBAMBBRETEhT/2gAIAQEAAQUCzlM4zOEz8eL4/nBYs+'
    'GMpjGcx5mJO7iRKhnOTynx+azxCY9YSRcxJ2JZRZv3r/N+mWf0JL8xJfXf/8QAHBEAAgID'
    'AQEAAAAAAAAAAAAAAAQBEQIFIVFh/9oACAEDAQE/AV9hQpsMp7Yo/Pos7eXRR2+yKO/T/8'
    'QAJhEAAQIEBgEFAAAAAAAAAAAAAQIDAAQhURITMTJBYREUcZGh8P/aAAgBAgEBPwGSZ9VD'
    'rUiwrKIxrsOPcw6WEULSUm1VH4HiJObUxIgtb10HVzCplLKcpo4UpoSNVGw/fUKmS2MG0D'
    'gaDonVR6Ef/8QAIRAAAQMEAgMBAAAAAAAAAAAAAAEhMQIQEVESIkFhcZH/2gAIAQEABj8C'
    'IIIHYm+MZU18HYaj9smJW2KGTZGV0P0Sy+mOCQcaZ8qIiJmoftVo/8QAHhAAAwACAgMBAA'
    'AAAAAAAAAAAAERIWExQVFxsYH/2gAIAQEAAT8hp0UFRULU4TY4SafmS0wWmBmvTo7qPGBO'
    'x0Ed72LTAnmeITK1EMIellmIeiGlWWktMHCsYCug87ZwP4BcD8BOKzf/2gAMAwEAAgADAA'
    'AAEPROqu3v/8QAGxEBAAMBAAMAAAAAAAAAAAAAAQARIaFhsfD/2gAIAQMBAT8Qy7CjAjKR'
    'vPcAbYRUJa88stp19yf/xAAcEQEAAgIDAQAAAAAAAAAAAAABESEAYTFBgXH/2gAIAQIBAT'
    '8Qr1M5LwFIzLZAbCUeQxDep9QonqQMXyEGOZE+AQJYo9Y7Qj4F1h21MKoLdAKCiaCVeY5s'
    'gaz/xAAkEAEAAQMCBgMBAAAAAAAAAAABEQAhMWFxQVGBkbHBoeHwEP/aAAgBAQABPxC29a'
    't/SrT0q19aOFzEsCetMwqTajuDX0mvptSwQjiDd4U+SphBs65+auujEQl3gvFs02CYLWId'
    'iZOtfSahJniRg4vjvQgECVbAVyfT8EHzSYyPBi1peHm+K4JhCx55yu2Yx/HqyckCYjPzNA'
    'A4bToTyPM1b8hA7DXxviRZwoljrrp+QLYOwb5wGmtf/9kAAAAYZnR5cG1wNDJWSURFTy1T'
    'RUNSRVRP';

/// Del alta a la restauración, con la base en disco y el cifrado reales. Solo
/// se sustituye el selector de archivos, que es una pantalla del sistema.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('registrar, respaldar, perder los datos y recuperarlos', (
    tester,
  ) async {
    WidgetController.hitTestWarningShouldBeFatal = true;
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
        fotosProvider.overrideWithValue(
          _Galeria(AlmacenDeAdjuntos.junto(archivo)),
        ),
        respaldosProvider.overrideWith(
          (ref) => RespaldosEnArchivo(
            base: () async => (await ref.read(entornoProvider.future)).base,
            archivo: () async => archivo,
            clave: () => ref.read(claveBaseProvider.future),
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

    final m = _ManejoConTeclado(tester);
    Future<void> esperar(Object que) async {
      final f = que is Finder ? que : find.textContaining('$que');
      final limite = DateTime.now().add(const Duration(seconds: 40));
      while (f.evaluate().isEmpty) {
        if (DateTime.now().isAfter(limite)) fail('No apareció «$que»');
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
    await esperar('Tablero cambiado');
    await m.bajarHasta('Tableros');
    await esperar('Tablero 2');

    // 60 km en el tablero viejo y 145 en el nuevo.
    await tanquear(15, '145', '28.800');
    await esperar('113,9 km/gal en 205 km');

    await m.tocar('Registrar');
    await m.tocar('Lavada');
    await m.escribir('¿Cuánto fue?', '12.000');
    await m.escribir('Tipo de lavado', 'General');
    await m.tocar('Guardar');
    await m.tocar('Registrar');
    await m.tocar('Mantenimiento');
    await m.escribir('Descripción', 'Revisión ficticia');
    await m.tocar('Elegir fotos');
    await esperar(find.byType(Miniatura));
    await m.tocar('Guardar');
    await m.tocar('Inicio');
    await esperar('2 tanques válidos');
    expect(find.text(r'$ 114.400'), findsNWidgets(2));

    await m.tocar('Análisis');
    await m.tocar('Costo por km');
    await esperar('/km');
    expect(find.text('Comparar con'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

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
    carpeta.deleteSync(recursive: true);
    carpeta.createSync();
    await tester.pumpWidget(app());
    await esperar('¿Qué moto tienes?');
    await m.tocar('Restaurar un respaldo');
    await m.tocar('Elegir archivo');
    await esperar('Este respaldo tiene contraseña');
    await m.escribir('Contraseña', 'clave ficticia');
    await m.tocar('Abrir');
    await esperar('Reemplazará todo');
    expect(find.textContaining('6 registros'), findsOneWidget);
    expect(find.textContaining('1 foto'), findsOneWidget);
    await m.tocar('Reemplazar');
    await esperar('2 tanques válidos');
    expect(find.text('10.495 km'), findsOneWidget);
    expect(find.text(r'$ 114.400'), findsNWidgets(2));

    await m.tocar('Historial');
    await m.tocar(find.byIcon(Icons.build_outlined));
    await esperar('Revisión ficticia');
    expect(find.byType(Miniatura), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Esta foto no está en el teléfono'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Y se puede seguir usando.
    await m.tocar('Inicio');
    await tanquear(20, '300', '24.000');
    await esperar('en 155 km');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
