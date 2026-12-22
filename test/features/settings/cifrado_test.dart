import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/composicion.dart';
import 'package:rodaje/data/adjuntos/almacen.dart';
import 'package:rodaje/data/adjuntos/igualar_cifrado.dart';
import 'package:rodaje/data/adjuntos/sobre_de_foto.dart';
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

  group('fotos', () {
    /// Una «foto» que empieza como un JPEG. Devuelve su nombre y sus bytes.
    (String, Uint8List) foto(String texto) {
      final bytes = Uint8List.fromList([
        0xFF,
        0xD8,
        0xFF,
        ...utf8.encode('JFIF Exif $texto ' * 50),
      ]);
      return (AlmacenDeAdjuntos.junto(archivo).guardar(bytes), bytes);
    }

    Uint8List enDisco(String sha) =>
        AlmacenDeAdjuntos.junto(archivo).archivo(sha).readAsBytesSync();

    test(
      'activar las cifra con la base y desactivar las deja idénticas',
      () async {
        final (a, bytesA) = foto('a');
        final (b, bytesB) = foto('b');
        final c = cifrado();
        await c.activar();
        for (final (sha, bytes) in [(a, bytesA), (b, bytesB)]) {
          expect(enDisco(sha).take(3), isNot([0xFF, 0xD8, 0xFF]));
          expect(esFotoCifrada(enDisco(sha)), isTrue);
          expect(
            AlmacenDeAdjuntos.junto(archivo, clave: llavero.guardada).leer(sha),
            bytes,
          );
        }
        final abiertaCifrada = await abrirBase(
          archivo,
          clave: llavero.guardada,
        );
        abierta = abiertaCifrada;

        await c.desactivar();
        expect(llavero.guardada, isNull);
        expect(enDisco(a), bytesA);
        expect(enDisco(b), bytesB);
      },
    );

    test(
      'si se interrumpe al activar, al abrir vuelven a quedar en claro',
      () async {
        final (a, bytes) = foto('a');
        final falla = cifrado(cerrar: () async => throw StateError('ocupada'));
        await expectLater(falla.activar(), throwsStateError);
        expect(estaCifrada(archivo), isFalse);
        expect(esFotoCifrada(enDisco(a)), isTrue, reason: 'ya iban cifradas');
        expect(eventos, contains('abrir de nuevo'));

        // Lo que hace la app al abrir la base, todavía en claro.
        await igualarCifradoDeFotos(archivo, clave: null, llavero: llavero);
        expect(enDisco(a), bytes);
      },
    );

    test(
      'si se interrumpe al desactivar, al abrir vuelven a quedar cifradas',
      () async {
        final (a, bytes) = foto('a');
        await cifrado().activar();
        abierta = await abrirBase(archivo, clave: llavero.guardada);
        final falla = cifrado(cerrar: () async => throw StateError('ocupada'));
        await expectLater(falla.desactivar(), throwsStateError);
        expect(estaCifrada(archivo), isTrue);
        expect(llavero.guardada, isNotNull, reason: 'no se borró la clave');
        expect(enDisco(a), bytes, reason: 'ya iban en claro');

        await igualarCifradoDeFotos(
          archivo,
          clave: llavero.guardada,
          llavero: llavero,
        );
        expect(esFotoCifrada(enDisco(a)), isTrue);
        expect(
          AlmacenDeAdjuntos.junto(archivo, clave: llavero.guardada).leer(a),
          bytes,
        );
      },
    );
  });

  test('en la app, una foto de un registro se ve igual cifrada o no', () async {
    final bytes = Uint8List.fromList([
      0xFF,
      0xD8,
      0xFF,
      ...utf8.encode('foto ficticia ' * 50),
    ]);
    final sha = AlmacenDeAdjuntos.junto(archivo).guardar(bytes);
    final escritor = await Escritor.crear(abierta!, dispositivo: 'prueba');
    await escritor.transaccion((e) async {
      await e.insertar(
        abierta!.entries,
        EntriesCompanion.insert(
          id: 'r1',
          vehicleId: 'v1',
          kind: 'wash',
          occurredOn: '2026-04-20',
          createdAt: 0,
          updatedAt: 0,
          hlc: '',
          deviceId: '',
        ),
      );
      await e.insertar(
        abierta!.attachments,
        AttachmentsCompanion.insert(
          id: 'f1',
          entryId: const Value('r1'),
          sha256: sha,
          mime: 'image/jpeg',
          bytes: bytes.length,
          kind: 'photo',
          createdAt: 0,
          updatedAt: 0,
          hlc: '',
          deviceId: '',
        ),
      );
    });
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
    final enDisco = AlmacenDeAdjuntos.junto(archivo).archivo(sha);
    expect(await c.read(fotosProvider).leer(sha), bytes);

    await c.read(cifradoProvider).activar();
    await c.read(entornoProvider.future);
    expect(esFotoCifrada(enDisco.readAsBytesSync()), isTrue);
    expect(await c.read(fotosProvider).leer(sha), bytes);

    await c.read(cifradoProvider).desactivar();
    await c.read(entornoProvider.future);
    expect(enDisco.readAsBytesSync(), bytes);
    expect(await c.read(fotosProvider).leer(sha), bytes);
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
