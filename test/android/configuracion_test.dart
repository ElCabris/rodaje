import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// El identificador es para siempre: cambiarlo tras publicar crea otra app y
/// deja a los usuarios sin actualizaciones ni datos.
const _identificador = 'app.rodaje';

void main() {
  String leer(String ruta) => File('android/app/$ruta').readAsStringSync();

  test('el identificador es el mismo en toda la configuración', () {
    final gradle = leer('build.gradle.kts');
    expect(gradle, contains('namespace = "$_identificador"'));
    expect(gradle, contains('applicationId = "$_identificador"'));
    final carpeta = _identificador.replaceAll('.', '/');
    expect(
      leer('src/main/kotlin/$carpeta/MainActivity.kt'),
      contains('package $_identificador\n'),
    );
  });

  test('el sistema no copia los datos por su cuenta', () {
    final manifiesto = leer('src/main/AndroidManifest.xml');
    expect(manifiesto, contains('android:allowBackup="false"'));
    expect(
      manifiesto,
      contains('android:dataExtractionRules="@xml/reglas_de_extraccion"'),
    );
    final reglas = leer('src/main/res/xml/reglas_de_extraccion.xml');
    for (final seccion in ['cloud-backup', 'device-transfer']) {
      final cuerpo = RegExp(
        '<$seccion>([\\s\\S]*?)</$seccion>',
      ).firstMatch(reglas)![1]!;
      expect(cuerpo, isNot(contains('<include')));
      for (final dominio in ['root', 'file', 'database', 'sharedpref']) {
        expect(cuerpo, contains('<exclude domain="$dominio" path="."/>'));
      }
    }
  });
}
