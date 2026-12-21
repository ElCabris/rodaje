import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:rodaje/data/db/apertura.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/db/escritura.dart';

/// Lo que las pruebas de escritorio no pueden asegurar: que el teléfono carga
/// sqlite3mc y no el SQLite del sistema, y que el disco queda cifrado.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('la base cifrada funciona en el dispositivo', (_) async {
    final soporte = await getApplicationSupportDirectory();
    final carpeta = Directory(p.join(soporte.path, 'prueba'))
      ..createSync(recursive: true);
    addTearDown(() => carpeta.deleteSync(recursive: true));
    final archivo = File(p.join(carpeta.path, 'rodaje.db'));
    final clave = ClaveBase('0123456789abcdef' * 4);
    const secreto = 'APODO-FICTICIO-RECONOCIBLE';

    var base = await abrirBase(archivo, clave: clave);
    final escritor = await Escritor.crear(base, dispositivo: 'emulador');
    await escritor.transaccion(
      (e) => e.insertar(
        base.vehicles,
        const VehiclesCompanion(
          id: Value('v1'),
          nickname: Value(secreto),
          make: Value('Ficticia'),
          model: Value('Uno'),
        ),
      ),
    );
    await base.close();

    base = await abrirBase(archivo, clave: clave);
    expect((await base.select(base.vehicles).getSingle()).nickname, secreto);
    expect(await base.select(base.changeLog).get(), hasLength(1));
    await base.close();

    final copia = prepararArchivo(
      archivo,
      clave: clave,
      versionApp: versionEsquema + 1,
    )!;
    for (final f in [archivo, copia]) {
      final texto = String.fromCharCodes(f.readAsBytesSync());
      expect(texto, isNot(contains(secreto)), reason: f.path);
    }
    await expectLater(abrirBase(archivo), throwsA(isA<BaseIlegible>()));
  });
}
