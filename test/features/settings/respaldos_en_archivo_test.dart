import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/data/db/apertura.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/db/cifrado.dart';
import 'package:rodaje/data/db/escritura.dart';
import 'package:rodaje/features/settings/data/respaldos_en_archivo.dart';

void main() {
  test(
    'restaurar sobre la base cifrada la deja cifrada, copia incluida',
    () async {
      final carpeta = Directory.systemTemp.createTempSync('rodaje');
      addTearDown(() => carpeta.deleteSync(recursive: true));
      final archivo = File('${carpeta.path}/rodaje.db');
      final clave = ClaveBase.aleatoria();

      var base = await abrirBase(archivo, clave: clave);
      final escritor = await Escritor.crear(base, dispositivo: 'prueba');
      await escritor.transaccion(
        (e) => e.insertar(
          base.vehicles,
          const VehiclesCompanion(
            id: Value('v1'),
            nickname: Value('Antes'),
            make: Value('Ficticia'),
            model: Value('Uno'),
          ),
        ),
      );

      Uint8List? guardado;
      var reabrir = 0;
      final respaldos = RespaldosEnArchivo(
        base: () async => base,
        archivo: () async => archivo,
        clave: () async => clave,
        alReemplazar: () => reabrir++,
        guardar: (_, bytes) async {
          guardado = bytes;
          return true;
        },
        elegir: () async => guardado,
      );
      expect(await respaldos.exportar(), isTrue);
      await base.customStatement("UPDATE vehicles SET nickname = 'Después'");

      await respaldos.aplicar(await respaldos.preparar(guardado!));
      expect(reabrir, 1);
      expect(estaCifrada(archivo), isTrue);
      expect(estaCifrada(File('${archivo.path}.antes-de-restaurar')), isTrue);
      base = await abrirBase(archivo, clave: clave);
      addTearDown(base.close);
      expect((await base.select(base.vehicles).getSingle()).nickname, 'Antes');
    },
  );
}
