import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/data/db/apertura.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/db/cifrado.dart';
import 'package:rodaje/data/db/escritura.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory carpeta;
  late File archivo;
  final clave = ClaveBase('0123456789abcdef' * 4);
  const secreto = 'APODO-FICTICIO-RECONOCIBLE';

  setUp(() {
    carpeta = Directory.systemTemp.createTempSync('rodaje');
    archivo = File('${carpeta.path}/rodaje.db');
    addTearDown(() => carpeta.deleteSync(recursive: true));
  });

  Future<void> crear({ClaveBase? clave, String apodo = secreto}) async {
    final base = await abrirBase(archivo, clave: clave);
    final escritor = await Escritor.crear(base, dispositivo: 'prueba');
    await escritor.transaccion(
      (e) => e.insertar(
        base.vehicles,
        VehiclesCompanion(
          id: const Value('v1'),
          nickname: Value(apodo),
          make: const Value('Ficticia'),
          model: const Value('Uno'),
        ),
      ),
    );
    await base.close();
  }

  bool legible(File f) =>
      String.fromCharCodes(f.readAsBytesSync()).contains(secreto);

  String huella(File f, [ClaveBase? clave]) {
    final db = sqlite3.open(f.path);
    try {
      configurarConexion(db, clave?.hex);
      return huellaDeDatos(db);
    } finally {
      db.close();
    }
  }

  List<String> temporales() => [
    for (final f in carpeta.listSync())
      if (f.path.endsWith('.tmp')) f.path,
  ];

  test('la cabecera dice si está cifrada', () async {
    expect(estaCifrada(archivo), isFalse, reason: 'no existe');
    archivo.writeAsBytesSync([]);
    expect(estaCifrada(archivo), isFalse, reason: 'vacía');
    archivo.deleteSync();
    await crear();
    expect(estaCifrada(archivo), isFalse);
    archivo.deleteSync();
    await crear(clave: clave);
    expect(estaCifrada(archivo), isTrue);
  });

  test(
    'de en claro a cifrada y de vuelta, con los mismos datos y copias',
    () async {
      await crear();
      final original = huella(archivo);
      archivo.copySync('${archivo.path}.v1.copia');
      archivo.copySync('${archivo.path}.antes-de-restaurar');
      expect(copiasDeLaBase(archivo), hasLength(2));

      aplicarCambioDeCifrado(prepararCambioDeCifrado(archivo, nueva: clave));
      for (final f in [archivo, ...copiasDeLaBase(archivo)]) {
        expect(estaCifrada(f), isTrue, reason: f.path);
        expect(legible(f), isFalse, reason: f.path);
        expect(huella(f, clave), original, reason: f.path);
      }
      expect(temporales(), isEmpty);
      await expectLater(abrirBase(archivo), throwsA(isA<BaseIlegible>()));
      final base = await abrirBase(archivo, clave: clave);
      expect((await base.select(base.vehicles).getSingle()).nickname, secreto);
      await base.close();

      aplicarCambioDeCifrado(
        prepararCambioDeCifrado(archivo, actual: clave),
        actual: clave,
      );
      for (final f in [archivo, ...copiasDeLaBase(archivo)]) {
        expect(estaCifrada(f), isFalse, reason: f.path);
        expect(huella(f), original, reason: f.path);
      }
      expect(temporales(), isEmpty);
    },
  );

  test('se prepara con la base abierta en la app', () async {
    await crear();
    final base = await abrirBase(archivo);
    addTearDown(base.close);
    await base.select(base.vehicles).get();
    final cambio = prepararCambioDeCifrado(archivo, nueva: clave);
    await base.close();
    aplicarCambioDeCifrado(cambio);
    expect(estaCifrada(archivo), isTrue);
  });

  test('si la base cambió mientras tanto no se reemplaza nada', () async {
    await crear();
    final cambio = prepararCambioDeCifrado(archivo, nueva: clave);
    final base = await abrirBase(archivo);
    await base.customStatement(
      "UPDATE vehicles SET model = 'Dos' WHERE id = 'v1'",
    );
    await base.close();
    final antes = huella(archivo);
    expect(() => aplicarCambioDeCifrado(cambio), throwsA(isA<BaseCambiada>()));
    expect(estaCifrada(archivo), isFalse);
    expect(huella(archivo), antes);
    expect(temporales(), isEmpty);
  });

  test('con un diario pendiente no se reemplaza', () async {
    await crear();
    final cambio = prepararCambioDeCifrado(archivo, nueva: clave);
    File('${archivo.path}-journal').writeAsStringSync('pendiente');
    expect(() => aplicarCambioDeCifrado(cambio), throwsStateError);
    expect(estaCifrada(archivo), isFalse);
    expect(temporales(), isEmpty);
  });

  test('con la clave equivocada no prepara nada', () async {
    await crear(clave: clave);
    expect(
      () => prepararCambioDeCifrado(archivo, actual: ClaveBase('f' * 64)),
      throwsA(isA<BaseIlegible>()),
    );
    expect(temporales(), isEmpty);
  });

  test('un intento interrumpido se puede terminar', () async {
    await crear();
    final original = huella(archivo);
    // Una copia alcanzó a cifrarse y la base no.
    archivo.copySync('${archivo.path}.v1.copia');
    final previo = prepararCambioDeCifrado(archivo, nueva: clave);
    File(
      previo.reemplazos['${archivo.path}.v1.copia']!,
    ).renameSync('${archivo.path}.v1.copia');
    File('${archivo.path}.cifrado.tmp').writeAsStringSync('quedó a medias');
    borrarCambiosInterrumpidos(archivo);
    expect(temporales(), isEmpty);

    final cambio = prepararCambioDeCifrado(archivo, nueva: clave);
    expect(cambio.reemplazos.keys, [archivo.path]);
    aplicarCambioDeCifrado(cambio);
    for (final f in [archivo, ...copiasDeLaBase(archivo)]) {
      expect(huella(f, clave), original, reason: f.path);
    }
  });

  test('cada clave aleatoria es distinta y válida', () {
    final a = ClaveBase.aleatoria(), b = ClaveBase.aleatoria();
    expect(a.hex, hasLength(64));
    expect(a.hex, isNot(b.hex));
  });
}
