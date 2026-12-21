import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/fuel/data/combustible_drift.dart';
import 'package:rodaje/features/fuel/domain/consumo_de_moto.dart';
import 'package:rodaje/features/fuel/domain/revisar.dart';
import 'package:rodaje/features/fuel/domain/tanqueada.dart';
import 'package:rodaje/features/garage/data/motos_drift.dart';
import 'package:rodaje/features/garage/domain/cambio_tablero.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';

import '../../apoyo/base_de_prueba.dart';

void main() {
  late BaseDePrueba p;
  late CombustibleDrift combustible;
  late BitacoraDrift bitacora;
  late MotosDrift motos;

  setUp(() async {
    p = await BaseDePrueba.abrir();
    await p.conMoto();
    combustible = CombustibleDrift(p.base, p.escritor);
    bitacora = BitacoraDrift(p.base, p.escritor);
    motos = MotosDrift(p.base, p.escritor);
  });

  Future<RevisionTanqueada> revisar(BorradorTanqueada b) async =>
      revisarTanqueada(
        b,
        hoy: Fecha(2026, 12, 21),
        linea: await bitacora.observar('v1').first,
        tableros: await motos.observarTableros('v1').first,
        previas: await combustible.observar('v1').first,
        capacidadMl: 12000,
      );

  BorradorTanqueada borrador(
    int mes,
    int dia,
    int? km,
    double galones, {
    bool completa = true,
    bool falta = false,
    int precio = 16000,
    String? estacion,
  }) => BorradorTanqueada(
    fecha: Fecha(2026, mes, dia),
    lecturaM: km == null ? null : kmAMetros(km),
    ml: galonesAMl(galones),
    precioUnitario: aCentesimas(precio),
    completa: completa,
    faltaAnterior: falta,
    estacion: estacion,
  );

  Future<String> guardar(BorradorTanqueada b) async =>
      combustible.guardar('v1', b, await revisar(b));

  Future<ConsumoDeMoto> consumo() async => analizarConsumo(
    tanqueadas: await combustible.observar('v1').first,
    tableros: await motos.observarTableros('v1').first,
    capacidadMl: 12000,
    reservaMl: 2000,
  );

  Future<void> cambiarTablero(EstadoSalto salto) async => motos.cambiarTablero(
    'v1',
    planearCambioDeTablero(
      cambio: CambioTablero(
        fecha: Fecha(2026, 3, 28),
        lecturaFinalM: kmAMetros(10560),
        lecturaInicialM: 0,
        salto: salto,
      ),
      linea: await bitacora.observar('v1').first,
      tableros: await motos.observarTableros('v1').first,
    ),
  );

  /// Ejemplo de docs/04-matematica.md, con el cambio de tablero incluido.
  Future<List<String>> ejemplo({
    EstadoSalto salto = EstadoSalto.ninguno,
  }) async {
    final ids = [
      await guardar(borrador(3, 1, 10000, 2.1)),
      await guardar(borrador(3, 8, 10120, 1, completa: false)),
      await guardar(borrador(3, 15, 10290, 1.5)),
      await guardar(borrador(3, 24, 10500, 1.8)),
    ];
    await cambiarTablero(salto);
    return [
      ...ids,
      await guardar(borrador(4, 2, 145, 1.8)),
      await guardar(borrador(4, 10, 330, 1.1, falta: true)),
      await guardar(borrador(4, 18, 430, 1, completa: false)),
    ];
  }

  String kmGal(Ventana v) => v.rendimiento!.kmPorGalon.toStringAsFixed(1);

  test('el ejemplo de la especificación, guardado y leído', () async {
    await ejemplo();
    final c = await consumo();
    expect(c.ventanas.map((v) => v.calidad), [
      Calidad.definitiva,
      Calidad.definitiva,
      Calidad.definitiva,
      Calidad.invalida,
    ]);
    expect(c.ventanas.take(3).map(kmGal), ['116.0', '116.7', '113.9']);
    expect(c.promedio.valor!.kmPorGalon.toStringAsFixed(1), '115.6');
    expect(c.promedio.n, 3);
    expect(c.autonomia!.valor!.llenoKm.round(), 366);
    expect(c.abierta.registros, hasLength(1));
    expect(c.falta, isNull);
  });

  test('un salto desconocido invalida solo la ventana que lo cruza', () async {
    await ejemplo(salto: EstadoSalto.desconocido);
    final c = await consumo();
    expect(c.ventanas[2].marcas, contains(Marca.saltoDesconocido));
    expect(c.promedio.n, 2);
  });

  test('guarda el costo una sola vez y en la categoría combustible', () async {
    await guardar(borrador(3, 1, 10000, 1.75));
    final linea = await p.base.select(p.base.costLines).getSingle();
    expect(
      (linea.categoryCode, linea.amountMinor),
      ('fuel', aCentesimas(28000)),
    );
    final r = (await bitacora.observar('v1').first).single;
    expect(r.importe, aCentesimas(28000));
  });

  test('reutiliza la estación escrita con otras mayúsculas', () async {
    await guardar(borrador(3, 1, 10000, 1, estacion: 'La Ficticia '));
    await guardar(borrador(3, 9, 10100, 1, estacion: 'la ficticia'));
    expect(await p.base.select(p.base.places).get(), hasLength(1));
    final t = await combustible.observar('v1').first;
    expect(t.map((x) => x.estacion).toSet(), {'La Ficticia'});
  });

  test('indica qué falta para la primera cifra', () async {
    expect((await consumo()).falta, FaltaParaConsumo.primerTanqueLleno);
    await guardar(borrador(3, 1, 10000, 1, completa: false));
    expect((await consumo()).falta, FaltaParaConsumo.primerTanqueLleno);
    await guardar(borrador(3, 5, 10100, 1));
    expect((await consumo()).falta, FaltaParaConsumo.otroTanqueLleno);
    await guardar(borrador(3, 6, 10130, .3));
    expect((await consumo()).falta, FaltaParaConsumo.ventanaConfiable);
  });

  group('revisión', () {
    Future<List<Codigo>> codigos(BorradorTanqueada b) async => [
      for (final h in (await revisar(b)).hallazgos) h.codigo,
    ];

    test('bloquea fechas futuras y odómetros que retroceden', () async {
      await guardar(borrador(3, 10, 10200, 1));
      expect(await codigos(borrador(12, 22, 10300, 1)), [Codigo.v2]);
      final b = borrador(3, 12, 10100, 1);
      expect(await codigos(b), [Codigo.l1]);
      await expectLater(guardar(b), throwsArgumentError);
      expect(await combustible.observar('v1').first, hasLength(1));
    });

    test('advierte sin bloquear: tanque excedido y repetida', () async {
      expect(await codigos(borrador(3, 1, 10000, 3.6)), [Codigo.v6]);
      await guardar(borrador(3, 1, 10000, 1));
      final r = await revisar(borrador(3, 1, 10010, 1));
      expect(r.advertencias.single.codigo, Codigo.l6);
      expect(r.sePuedeGuardar, isTrue);
    });

    test('con un solo valor no se puede guardar', () async {
      final r = await revisar(
        BorradorTanqueada(
          fecha: Fecha(2026, 3, 1),
          completa: true,
          total: aCentesimas(20000),
        ),
      );
      expect(r.valores, isNull);
      expect(r.sePuedeGuardar, isFalse);
    });
  });

  group('borrar', () {
    test('si nunca ocurrió, la ventana se recalcula', () async {
      final ids = await ejemplo();
      final marcada = await combustible.borrar(ids[1], seOlvidoElDato: false);
      expect(marcada, isNull);
      expect(kmGal((await consumo()).ventanas.first), '193.3');
    });

    test('si se perdió el dato, la ventana no da una cifra falsa', () async {
      final ids = await ejemplo();
      final marcada = await combustible.borrar(ids[1], seOlvidoElDato: true);
      expect(marcada, ids[2]);
      expect((await consumo()).ventanas.first.calidad, Calidad.invalida);

      await combustible.restaurar(ids[1], desmarcar: marcada);
      expect(kmGal((await consumo()).ventanas.first), '116.0');
    });

    test('deshacer no quita una marca que puso el usuario', () async {
      final ids = await ejemplo();
      final marcada = await combustible.borrar(ids[4], seOlvidoElDato: true);
      expect(marcada, isNull, reason: 'la siguiente ya estaba marcada');
      await combustible.restaurar(ids[4], desmarcar: marcada);
      expect((await consumo()).ventanas.last.calidad, Calidad.invalida);
    });
  });
}
