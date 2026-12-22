import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';
import 'package:rodaje/features/timeline/domain/ubicar.dart';

import '../../apoyo/base_de_prueba.dart';

void main() {
  late BaseDePrueba p;
  late BitacoraDrift bitacora;

  setUp(() async {
    p = await BaseDePrueba.abrir();
    await p.conMoto();
    bitacora = BitacoraDrift(p.base, p.escritor);
  });

  Future<String> leer(int dia, int km) async {
    final fecha = Fecha(2026, 3, dia);
    return bitacora.guardarLectura(
      motoId: 'v1',
      fecha: fecha,
      ubicacion: ubicar(
        fecha: fecha,
        lecturaM: kmAMetros(km),
        linea: await bitacora.observar('v1').first,
        tableros: [Tablero(tableroInicial, Fecha(2026, 3, 1))],
      ),
    );
  }

  Future<List<int?>> totales() async => [
    for (final r in await bitacora.observar('v1').first)
      r.totalM == null ? null : r.totalM! ~/ 1000,
  ];

  test('conserva el orden aunque se guarde desordenado', () async {
    await leer(20, 10400);
    await leer(10, 10200);
    await leer(10, 10100);
    await leer(10, 10150);
    expect(await totales(), [10100, 10150, 10200, 10400]);
  });

  test('al renumerar un día sin huecos el orden queda guardado', () async {
    await leer(10, 10000);
    await leer(10, 10128);
    // Doce inserciones por la mitad agotan los 1.000 huecos iniciales.
    for (var i = 1; i <= 12; i++) {
      await leer(10, 10000 + i);
    }
    final t = await totales();
    expect(t, [10000, for (var i = 1; i <= 12; i++) 10000 + i, 10128]);
  });

  test('guarda con el id que se le pida', () async {
    const id = '0190d3f0-0000-7000-8000-000000000001';
    final fecha = Fecha(2026, 3, 10);
    final guardado = await bitacora.guardarLectura(
      motoId: 'v1',
      fecha: fecha,
      ubicacion: ubicar(
        fecha: fecha,
        lecturaM: kmAMetros(10100),
        linea: const [],
        tableros: [Tablero(tableroInicial, Fecha(2026, 3, 1))],
      ),
      id: id,
    );
    expect(guardado, id);
    expect((await bitacora.observar('v1').first).single.id, id);
  });

  test('borrar saca de la línea y restaurar devuelve', () async {
    final id = await leer(10, 10100);
    await bitacora.borrar(id, motivo: 'prueba');
    expect(await totales(), isEmpty);
    await bitacora.restaurar(id);
    expect(await totales(), [10100]);
  });

  test('observar emite al cambiar los datos', () async {
    final cuentas = bitacora.observar('v1').map((l) => l.length);
    final espera = expectLater(cuentas, emitsInOrder([0, 1]));
    await pumpEventQueue();
    await leer(10, 10100);
    await espera;
  });
}
