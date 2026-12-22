import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/composicion.dart';
import 'package:rodaje/data/db/apertura.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/db/cifrado.dart';
import 'package:rodaje/data/db/escritura.dart';
import 'package:rodaje/features/settings/data/cifrado_en_archivo.dart';
import 'package:rodaje/features/settings/domain/cifrado.dart';

import '../../apoyo/llavero_de_prueba.dart';

void main() {
  late Directory carpeta;
  late File archivo;
  late LlaveroDePrueba llavero;
  late List<String> eventos;
  BaseRodaje? abierta;

  setUp(() async {
    carpeta = Directory.systemTemp.createTempSync('rodaje');
    archivo = File('${carpeta.path}/rodaje.db');
    addTearDown(() => carpeta.deleteSync(recursive: true));
    llavero = LlaveroDePrueba();
    eventos = [];
    final base = await abrirBase(archivo);
    final escritor = await Escritor.crear(base, dispositivo: 'prueba');
    await escritor.transaccion(
      (e) => e.insertar(
        base.vehicles,
        const VehiclesCompanion(
          id: Value('v1'),
          nickname: Value('Ficticia'),
          make: Value('Ficticia'),
          model: Value('Uno'),
        ),
      ),
    );
    abierta = base;
    addTearDown(() => abierta?.close());
  });

  CifradoEnArchivo cifrado({Future<void> Function()? cerrar}) =>
      CifradoEnArchivo(
        archivo: () async => archivo,
        llavero: llavero,
        cerrar:
            cerrar ??
            () async {
              eventos.add('cerrar');
              await abierta?.close();
              abierta = null;
            },
        alCambiar: () => eventos.add('abrir de nuevo'),
      );

  test('sin almacén seguro no está disponible', () async {
    llavero = LlaveroDePrueba(disponible: false);
    expect(await cifrado().estado(), EstadoCifrado.noDisponible);
  });

  test('activar y desactivar, con la clave en el almacén', () async {
    final c = cifrado();
    expect(await c.estado(), EstadoCifrado.enClaro);
    await c.activar();
    expect(await c.estado(), EstadoCifrado.cifrada);
    expect(estaCifrada(archivo), isTrue);
    expect(llavero.guardada, isNotNull);
    expect(eventos, ['cerrar', 'abrir de nuevo']);
    var base = await abrirBase(archivo, clave: llavero.guardada);
    expect((await base.select(base.vehicles).getSingle()).model, 'Uno');
    abierta = base;

    await c.activar();
    expect(eventos, hasLength(2), reason: 'ya estaba cifrada');

    await c.desactivar();
    expect(await c.estado(), EstadoCifrado.enClaro);
    expect(llavero.guardada, isNull);
    base = await abrirBase(archivo);
    expect((await base.select(base.vehicles).getSingle()).model, 'Uno');
    abierta = base;
  });

  test('la clave se guarda antes y sirve para reintentar', () async {
    final falla = cifrado(cerrar: () async => throw StateError('ocupada'));
    await expectLater(falla.activar(), throwsStateError);
    expect(estaCifrada(archivo), isFalse);
    final primera = llavero.guardada!;
    expect(carpeta.listSync().where((f) => f.path.endsWith('.tmp')), isEmpty);

    await cifrado().activar();
    expect(llavero.guardada!.hex, primera.hex);
    expect(estaCifrada(archivo), isTrue);
  });

  test('lo que se escribe mientras se prepara no se pierde', () async {
    final c = cifrado(
      cerrar: () async {
        await abierta!.customStatement(
          "UPDATE vehicles SET model = 'Dos' WHERE id = 'v1'",
        );
        await abierta!.close();
        abierta = null;
      },
    );
    await c.activar();
    final base = await abrirBase(archivo, clave: llavero.guardada);
    abierta = base;
    expect((await base.select(base.vehicles).getSingle()).model, 'Dos');
    expect(carpeta.listSync().where((f) => f.path.endsWith('.tmp')), isEmpty);
  });

  test('sin la clave no descifra ni toca el archivo', () async {
    await cifrado().activar();
    llavero.guardada = null;
    await expectLater(cifrado().desactivar(), throwsA(isA<BaseIlegible>()));
    expect(estaCifrada(archivo), isTrue);
  });

  test('la app abre la base con la clave que diga el archivo', () async {
    await abierta!.close();
    abierta = null;
    final c = ProviderContainer(
      overrides: [
        archivoBaseProvider.overrideWith((_) => archivo),
        llaveroProvider.overrideWithValue(llavero),
      ],
    );
    addTearDown(c.dispose);
    c.listen(entornoProvider, (_, _) {});
    await c.read(entornoProvider.future);
    expect(await c.read(estadoCifradoProvider.future), EstadoCifrado.enClaro);

    await c.read(cifradoProvider).activar();
    expect(await c.read(claveBaseProvider.future), isNotNull);
    expect(await c.read(estadoCifradoProvider.future), EstadoCifrado.cifrada);
    final entorno = await c.read(entornoProvider.future);
    expect(
      (await entorno.base.select(entorno.base.vehicles).getSingle()).model,
      'Uno',
    );

    await c.read(cifradoProvider).desactivar();
    expect(await c.read(claveBaseProvider.future), isNull);
    expect(estaCifrada(archivo), isFalse);
  });
}
