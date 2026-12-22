import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:rodaje/data/db/apertura.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/db/cifrado.dart';
import 'package:rodaje/data/db/escritura.dart';
import 'package:rodaje/data/db/llavero.dart';
import 'package:rodaje/features/settings/data/cifrado_en_archivo.dart';

/// Lo que las pruebas de escritorio no pueden asegurar: que el Android
/// Keystore guarda y devuelve la clave, y que con ella se cifra y descifra la
/// base en el teléfono.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('cifrar y descifrar con la clave del Keystore', (_) async {
    const llavero = LlaveroDelSistema();
    expect(llavero.disponible, isTrue);
    // La clave es la de la app: en un teléfono con datos cifrados se perdería.
    if (await llavero.leer() != null) {
      fail('Ya hay una clave guardada: no se corre donde hay datos cifrados');
    }

    final soporte = await getApplicationSupportDirectory();
    final carpeta = Directory(p.join(soporte.path, 'prueba-cifrado'))
      ..createSync(recursive: true);
    addTearDown(() => carpeta.deleteSync(recursive: true));
    final archivo = File(p.join(carpeta.path, 'rodaje.db'));
    const secreto = 'APODO-FICTICIO-RECONOCIBLE';

    var base = await abrirBase(archivo);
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

    final cifrado = CifradoEnArchivo(
      archivo: () async => archivo,
      llavero: llavero,
      cerrar: () async {},
      alCambiar: () {},
    );
    await cifrado.activar();
    final clave = await llavero.leer();
    expect(clave, isNotNull);
    expect(estaCifrada(archivo), isTrue);
    expect(
      String.fromCharCodes(archivo.readAsBytesSync()),
      isNot(contains(secreto)),
    );
    // La misma clave en otra lectura, y la base abre con ella.
    expect((await llavero.leer())!.hex, clave!.hex);
    base = await abrirBase(archivo, clave: clave);
    expect((await base.select(base.vehicles).getSingle()).nickname, secreto);
    await base.close();

    await cifrado.desactivar();
    expect(await llavero.leer(), isNull);
    expect(estaCifrada(archivo), isFalse);
    base = await abrirBase(archivo);
    expect((await base.select(base.vehicles).getSingle()).nickname, secreto);
    await base.close();
  });
}
