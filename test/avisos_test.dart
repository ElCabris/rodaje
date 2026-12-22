import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/avisos.dart';
import 'package:rodaje/composicion.dart';
import 'package:rodaje/core/avisos.dart';
import 'package:rodaje/features/documents/domain/documentos.dart';
import 'package:rodaje/rutas.dart';

import 'apoyo/base_de_prueba.dart';

void main() {
  final hoy = Fecha(2026, 12, 21);

  test(
    'los documentos compiten por el límite y van los más próximos',
    () async {
      final p = await BaseDePrueba.abrir();
      addTearDown(p.base.close);
      await p.conMoto();
      final entorno = await Entorno.abrir(p.base);
      for (var i = 1; i <= 20; i++) {
        await entorno.documentos.guardar(
          'v1',
          BorradorDocumento(
            tipo: codigoDocumentoPropio,
            nombrePropio: 'Permiso $i',
            vence: hoy.masDias(40 + i),
          ),
        );
      }
      await entorno.avisos.activarEnTelefono(true);
      final c = ProviderContainer(
        overrides: [
          entornoProvider.overrideWith((_) => entorno),
          hoyProvider.overrideWithValue(() => hoy),
        ],
      );
      addTearDown(c.dispose);

      final listos = Completer<List<Aviso>>();
      c.listen(avisosProvider, (_, v) {
        if (v != null && !listos.isCompleted) listos.complete(v);
      }, fireImmediately: true);
      final avisos = await listos.future.timeout(const Duration(seconds: 5));

      final deMotos = [
        for (final a in avisos)
          if (a.ruta != Rutas.respaldo) a,
      ];
      // 20 documentos darían 60 avisos: se programan los 40 más próximos. Los
      // 20 «se acerca» van del día 11 al 30; luego «vence» y «venció» se
      // intercalan y el 40.º cae el día 51.
      expect(deMotos, hasLength(40));
      final fechas = [for (final a in deMotos) a.fecha];
      expect(fechas, [...fechas]..sort());
      expect(fechas.first, hoy.masDias(11));
      expect(fechas.last, hoy.masDias(51));
      expect(deMotos.first.titulo, 'Prueba: Permiso 1');
      expect(deMotos.first.ruta, Rutas.deMoto(Rutas.documentos, 'v1'));
      expect({for (final a in avisos) a.id}, hasLength(avisos.length));
    },
  );
}
