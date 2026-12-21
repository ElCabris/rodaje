import 'dart:math';

import 'package:motor/motor.dart';
import 'package:test/test.dart';

import 'vectores.dart';

const _marcas = {
  'falta_tanqueada': Marca.faltaTanqueada,
  'salto_estimated': Marca.saltoEstimado,
  'salto_unknown': Marca.saltoDesconocido,
  'lleno_sin_odometro': Marca.llenoSinOdometro,
};

Tanqueada _t(
  String id,
  int? km,
  double galones, {
  bool completa = true,
  bool falta = false,
  EstadoSalto salto = EstadoSalto.ninguno,
  int? nivel,
  int costo = 0,
}) => Tanqueada(
  id: id,
  totalM: km == null ? null : kmAMetros(km),
  ml: galonesAMl(galones),
  completa: completa,
  faltaAnterior: falta,
  salto: salto,
  nivelDespuesPct: nivel,
  costo: costo,
);

void main() {
  final v = mapa(vectores['combustible']);
  final tanque = v['tanque_ml']! as int;
  final tanqueadas = [
    for (final f in mapas(v['tanqueadas']))
      Tanqueada(
        id: f['id']! as String,
        totalM: f['total_m'] as int?,
        ml: f['ml']! as int,
        completa: f['full']! as bool,
        faltaAnterior: f['missed'] as bool? ?? false,
        salto: saltos[f['gap'] ?? 'none']!,
      ),
  ];

  group('vectores de la especificación', () {
    final r = calcularVentanas(tanqueadas, capacidadMl: tanque);

    test('ventanas', () {
      final esperadas = mapas(v['ventanas']);
      expect(r.cerradas, hasLength(esperadas.length));
      for (final (i, e) in esperadas.indexed) {
        final w = r.cerradas[i];
        expect(w.id, e['id']);
        expect(w.distanciaM, e['d_m']);
        expect(w.ml, e['ml']);
        expect(w.calidad.name, e['calidad']);
        final marcas = (e['marcas']! as List<Object?>).map((m) => _marcas[m]);
        expect(w.marcas, containsAll(marcas));
      }
    });

    test('cola abierta', () {
      final cola = mapa(v['cola']);
      expect(r.abierta.desdeId, cola['desde']);
      expect(r.abierta.ml, cola['ml']);
    });

    test('promedio', () {
      final p = rendimientoPromedio(r.cerradas);
      expect(p.valor!.kmPorGalon, closeTo(v['promedio_km_gal']! as num, 5e-5));
      expect(p.n, 3);
      expect(p.registros, ['T3', 'T4', 'T5']);
    });
  });

  test('el promedio suma distancias y volúmenes, no promedia rendimientos', () {
    final r = calcularVentanas([
      _t('a', 0, 1),
      _t('b', 100, 1),
      _t('c', 400, 2),
    ], capacidadMl: tanque);
    final p = rendimientoPromedio(r.cerradas).valor!;
    expect(p.kmPorGalon, closeTo(400 / 3, 0.01));
  });

  test('borrar una parcial cambia la ventana sin romperla', () {
    final sin = [...tanqueadas]..removeAt(1);
    final w = calcularVentanas(sin, capacidadMl: tanque).cerradas.first;
    expect(w.rendimiento!.kmPorGalon.toStringAsFixed(1), '193.3');
  });

  test('borrar una completa intermedia une sus dos ventanas', () {
    final antes = calcularVentanas(tanqueadas, capacidadMl: tanque).cerradas;
    final sin = [...tanqueadas]..removeAt(2);
    final w = calcularVentanas(sin, capacidadMl: tanque).cerradas.first;
    expect(w.distanciaM, antes[0].distanciaM + antes[1].distanciaM);
    expect(w.ml, antes[0].ml + antes[1].ml - tanqueadas[2].ml);
  });

  group('calidad', () {
    Ventana unica(List<Tanqueada> t, {int? capacidad = 12000}) =>
        calcularVentanas(t, capacidadMl: capacidad).cerradas.single;

    test('corta o con poco volumen es baja', () {
      expect(unica([_t('a', 0, 1), _t('b', 79, 1)]).calidad, Calidad.baja);
      expect(unica([_t('a', 0, 1), _t('b', 200, .5)]).calidad, Calidad.baja);
      expect(
        unica([_t('a', 0, 1), _t('b', 80, 1)]).calidad,
        Calidad.definitiva,
      );
    });

    test('sin capacidad conocida no puede ser definitiva', () {
      final w = unica([_t('a', 0, 1), _t('b', 200, 2)], capacidad: null);
      expect(w.calidad, Calidad.baja);
    });

    test('salto estimado degrada y desconocido invalida', () {
      Ventana con(EstadoSalto s) =>
          unica([_t('a', 0, 1), _t('b', 200, 2, salto: s)]);
      expect(con(EstadoSalto.estimado).calidad, Calidad.baja);
      expect(con(EstadoSalto.desconocido).calidad, Calidad.invalida);
      expect(con(EstadoSalto.desconocido).rendimiento, isNull);
    });

    test('distancia nula no produce infinito', () {
      final w = unica([_t('a', 100, 1), _t('b', 100, 1)]);
      expect(w.calidad, Calidad.invalida);
      expect(w.rendimiento, isNull);
    });

    test('un lleno sin odómetro acumula su volumen', () {
      final w = unica([_t('a', 0, 1), _t('x', null, 1), _t('b', 290, 1.5)]);
      expect(w.ml, galonesAMl(1) + galonesAMl(1.5));
      expect(w.marcas, contains(Marca.llenoSinOdometro));
    });
  });

  test('sin llenados completos no hay ventanas ni cifra', () {
    final r = calcularVentanas([_t('a', 0, 1, completa: false)]);
    expect(r.cerradas, isEmpty);
    expect(r.abierta.desdeId, isNull);
    expect(rendimientoPromedio(r.cerradas).hayCifra, isFalse);
  });

  test('autonomía hasta vacío y hasta reserva', () {
    final w = calcularVentanas(tanqueadas, capacidadMl: tanque).cerradas;
    final a = autonomia(w, capacidadMl: 12000, reservaMl: 2000).valor!;
    expect(a.llenoKm.round(), 366);
    expect(a.hastaReservaKm!.round(), 305);
    expect(a.peorCasoKm, isNull, reason: 'solo hay tres ventanas');
  });

  test('costo de combustible por km según lo consumido', () {
    final r = calcularVentanas([
      _t('a', 0, 2, costo: 99999999),
      _t('b', 200, 2, costo: aCentesimas(32000)),
    ], capacidadMl: tanque);
    expect(combustiblePorKm(r.cerradas).valor, aCentesimas(160));
  });

  group('ventana abierta', () {
    test('con nivel declarado se estima', () {
      final r = estimarVentanaAbierta([
        _t('a', 0, 1),
        Tanqueada(
          id: 'b',
          totalM: 150000,
          ml: 2000,
          completa: false,
          nivelDespuesPct: 75,
        ),
      ], capacidadMl: 12000);
      expect(r.calidad, Calidad.estimada);
      expect(r.valor!.kmPorLitro, 30, reason: '150 km / (2 L + 3 L faltantes)');
    });

    test('sin nivel no se inventa una cifra', () {
      final r = estimarVentanaAbierta(tanqueadas, capacidadMl: tanque);
      expect(r.motivo, Motivo.ventanaAbierta);
    });
  });

  test(
    'propiedad: las ventanas no pierden ni duplican volumen o distancia',
    () {
      final azar = Random(7);
      var conVentanas = 0;
      for (var caso = 0; caso < 500; caso++) {
        var km = 0;
        final lista = [
          for (var i = 0; i < 12; i++)
            _t(
              '$i',
              azar.nextInt(10) == 0 ? null : km += azar.nextInt(250),
              .3 + azar.nextDouble() * 2,
              completa: azar.nextBool(),
              falta: azar.nextInt(12) == 0,
            ),
        ];
        final r = calcularVentanas(lista, capacidadMl: tanque);
        if (r.cerradas.isEmpty) continue;
        conVentanas++;
        final inicio = lista.indexWhere(
          (t) => t.id == r.cerradas.first.desdeId,
        );
        final ultimo = lista.firstWhere((t) => t.id == r.cerradas.last.id);

        final ml = r.cerradas.fold(0, (s, w) => s + w.ml) + r.abierta.ml;
        expect(ml, lista.skip(inicio + 1).fold(0, (s, t) => s + t.ml));

        final metros = r.cerradas.fold(0, (s, w) => s + w.distanciaM);
        expect(metros, ultimo.totalM! - lista[inicio].totalM!);

        for (final rendimiento
            in r.cerradas.map((w) => w.rendimiento).nonNulls) {
          expect(rendimiento.kmPorGalon, allOf(greaterThan(0), lessThan(1e6)));
        }
      }
      expect(conVentanas, greaterThan(300));
    },
  );
}
