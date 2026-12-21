import 'package:motor/motor.dart';
import 'package:test/test.dart';

void main() {
  final hoy = Fecha(2026, 12, 21);

  test('V2: una fecha futura bloquea', () {
    expect(validarFecha(hoy, hoy: hoy), isNull);
    expect(validarFecha(hoy.masDias(1), hoy: hoy)!.bloquea, isTrue);
  });

  test('V3 y V4: signo del importe', () {
    expect(validarImporte(0), isNull);
    expect(validarImporte(-1)!.codigo, Codigo.v3);
    expect(validarImporte(-1, esReembolso: true), isNull);
    expect(validarImporte(100, esReembolso: true)!.codigo, Codigo.v3);
  });

  group('tanqueada', () {
    List<Codigo> codigos({
      double galones = 1.75,
      num total = 28000,
      num? precio = 16000,
      int capacidad = 12000,
      List<num> previos = const [],
      UnidadVolumen unidad = UnidadVolumen.galon,
    }) => [
      for (final h in validarTanqueada(
        ml: galonesAMl(galones),
        total: aCentesimas(total),
        precioUnitario: precio == null ? null : aCentesimas(precio),
        unidad: unidad,
        capacidadMl: capacidad,
        preciosPrevios: previos.map(aCentesimas).toList(),
      ))
        h.codigo,
    ];

    test('una normal no produce hallazgos', () {
      expect(codigos(previos: [15900, 16000, 16100]), isEmpty);
    });
    test(
      'V5: volumen nulo bloquea',
      () => expect(codigos(galones: 0), [Codigo.v5]),
    );
    test('V6: más de 110 % del tanque', () {
      expect(codigos(galones: 3.4, total: 54400), isEmpty);
      expect(codigos(galones: 3.6, total: 57600), [Codigo.v6]);
    });
    test('V7: tolera el redondeo del surtidor, no un error', () {
      expect(codigos(total: 28100), isEmpty);
      expect(codigos(total: 28500), [Codigo.v7]);
    });
    test('V8: precio por litro escrito como si fuera por galón', () {
      final previos = [16000, 16000, 16000];
      expect(codigos(precio: 4227, total: 7397, previos: previos), [Codigo.v8]);
      expect(codigos(precio: 4227, total: 7397), isEmpty);
    });
  });

  group('línea de tiempo', () {
    Posicion p(int dia, int km) => Posicion(
      fecha: Fecha(2026, 3, dia),
      totalM: kmAMetros(km),
      lecturaM: kmAMetros(km),
    );

    test('L1: retroceder bloquea y ofrece el cambio de tablero', () {
      final h = validarPosicion(p(10, 900), anterior: p(5, 1000)).single;
      expect(h.codigo, Codigo.l1);
      expect(h.bloquea, isTrue);
      expect(h.arreglos, contains(Arreglo.registrarCambioDeTablero));
      expect(h.arreglos, isNot(contains(Arreglo.reordenarDia)));
    });

    test(
      'L1: superar al siguiente bloquea, y el mismo día permite reordenar',
      () {
        final h = validarPosicion(p(10, 1200), siguiente: p(10, 1100)).single;
        expect(h.arreglos, contains(Arreglo.reordenarDia));
        expect(h.arreglos, isNot(contains(Arreglo.registrarCambioDeTablero)));
      },
    );

    test('L2: la misma lectura solo extraña en una tanqueada completa', () {
      final a = p(10, 1000);
      expect(validarPosicion(a, anterior: a), isEmpty);
      final h = validarPosicion(a, anterior: a, esTanqueadaCompleta: true);
      expect(h.single.codigo, Codigo.l2);
      expect(h.single.bloquea, isFalse);
    });

    test('L3: más de 1.000 km por día', () {
      expect(validarPosicion(p(11, 2000), anterior: p(10, 1000)), isEmpty);
      final h = validarPosicion(p(11, 10900), anterior: p(10, 1090));
      expect(h.single.codigo, Codigo.l3);
      expect(validarPosicion(p(1, 1), siguiente: p(2, 9000)), hasLength(1));
    });

    test('L3: una lectura mínima el mismo día sugiere un tablero nuevo', () {
      final h = validarPosicion(p(10, 145), siguiente: p(10, 10000)).single;
      expect(h.codigo, Codigo.l3);
      expect(h.arreglos, contains(Arreglo.registrarCambioDeTablero));
      final otroDia = validarPosicion(p(9, 145), siguiente: p(10, 10000));
      expect(
        otroDia.single.arreglos,
        isNot(contains(Arreglo.registrarCambioDeTablero)),
      );
    });

    test('T3: cerca del máximo se ofrece la vuelta del contador', () {
      final h = validarPosicion(
        p(10, 40),
        anterior: p(9, 99950),
        maximoContadorM: 99999000,
      ).single;
      expect(h.codigo, Codigo.t3);
      expect(h.arreglos.first, Arreglo.registrarVueltaDelContador);
    });

    test('L6: posible duplicado', () {
      final a = (tipo: 'fuel', fecha: hoy, total: 100, lecturaM: null);
      expect(validarDuplicado(a, [a])!.codigo, Codigo.l6);
      expect(
        validarDuplicado(a, [
          (tipo: 'wash', fecha: hoy, total: 100, lecturaM: null),
          (tipo: 'fuel', fecha: hoy, total: 200, lecturaM: null),
        ]),
        isNull,
        reason: 'dos odómetros vacíos no son coincidencia',
      );
    });
  });
}
