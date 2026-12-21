import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';
import 'package:rodaje/features/timeline/domain/ubicar.dart';

/// Marzo de 2026: tablero viejo hasta 10.560 km y uno nuevo desde el 28.
final _tableros = [
  Tablero(
    TramoOdometro(
      id: 'viejo',
      seq: 1,
      lecturaInicialM: kmAMetros(10000),
      lecturaFinalM: kmAMetros(10560),
      aperturaM: kmAMetros(10000),
    ),
    Fecha(2026, 3, 1),
  ),
  Tablero(
    const TramoOdometro(id: 'nuevo', seq: 2, lecturaInicialM: 0),
    Fecha(2026, 3, 28),
  ),
];

Registro _r(
  String id,
  int dia,
  int? total, {
  int orden = 0,
  TipoRegistro tipo = TipoRegistro.gasto,
}) {
  final esNuevo = total != null && total > 10560;
  return Registro(
    id: id,
    tipo: tipo,
    fecha: Fecha(2026, 3, dia),
    orden: orden,
    tableroId: total == null ? null : (esNuevo ? 'nuevo' : 'viejo'),
    lecturaM: total == null ? null : kmAMetros(esNuevo ? total - 10560 : total),
    totalM: total == null ? null : kmAMetros(total),
  );
}

void main() {
  Ubicacion en(int dia, int? km, List<Registro> linea, {bool lleno = false}) =>
      ubicar(
        fecha: Fecha(2026, 3, dia),
        lecturaM: km == null ? null : kmAMetros(km),
        linea: linea,
        tableros: _tableros,
        esTanqueadaCompleta: lleno,
      );

  test('usa el tablero de la fecha y calcula la distancia real', () {
    final antes = en(20, 10400, [_r('a', 10, 10200)]);
    expect((antes.tableroId, antes.totalM), ('viejo', kmAMetros(10400)));
    expect(antes.anteriorTotalM, kmAMetros(10200));
    final despues = en(30, 145, [_r('a', 10, 10200)]);
    expect((despues.tableroId, despues.totalM), ('nuevo', kmAMetros(10705)));
    expect(despues.hallazgos, isEmpty);
  });

  test('el día del cambio acepta lecturas de ambos tableros', () {
    final linea = [_r('a', 27, 10500)];
    expect(en(28, 10550, linea).tableroId, 'viejo');
    expect(en(28, 12, linea).tableroId, 'nuevo');
  });

  test('una lectura fuera de su tablero se rechaza', () {
    expect(en(20, 10900, []).bloqueada, isTrue, reason: 'pasa de 10.560');
  });

  test('retroceder respecto a otro tipo de registro se rechaza', () {
    final u = en(20, 10100, [_r('lavada', 10, 10200)]);
    expect(u.hallazgos.single.codigo, Codigo.l1);
  });

  test('un registro antiguo no puede superar al siguiente', () {
    final linea = [_r('a', 5, 10100), _r('b', 15, 10300)];
    expect(en(10, 10200, linea).hallazgos, isEmpty);
    expect(en(10, 10400, linea).bloqueada, isTrue);
  });

  test('admite registros anteriores al alta de la moto', () {
    final u = ubicar(
      fecha: Fecha(2026, 1, 5),
      lecturaM: kmAMetros(9000),
      linea: [_r('alta', 1, 10000)],
      tableros: _tableros,
    );
    expect(u.hallazgos, isEmpty);
    expect(u.totalM, kmAMetros(9000));
  });

  group('orden dentro del día', () {
    final dia = [
      _r('a', 10, 10100),
      _r('b', 10, 10200, orden: 1000),
      _r('c', 10, 10300, orden: 2000),
    ];

    test('se deduce del odómetro', () {
      expect(en(10, 10150, dia).orden, 500);
      expect(en(10, 10050, dia).orden, -1000);
      expect(en(10, 10350, dia).orden, 3000);
      expect(en(11, 10350, dia).orden, 0);
    });

    test('sin odómetro va al final y no se valida', () {
      final u = en(10, null, dia);
      expect(u.orden, 3000);
      expect(u.totalM, isNull);
      expect(u.hallazgos, isEmpty);
    });

    test('al agotarse los huecos renumera sin cambiar el orden relativo', () {
      final junto = [
        _r('a', 10, 10100, orden: 5),
        _r('b', 10, 10200, orden: 6),
      ];
      final u = en(10, 10150, junto);
      final a = u.renumerar['a']!, b = u.renumerar['b']!;
      expect([a, u.orden, b], [0, 1000, 2000]);
    });
  });

  test('una tanqueada completa solo se advierte si repite otra', () {
    Codigo? codigo(TipoRegistro tipo, {bool lleno = true}) => en(11, 10200, [
      _r('a', 10, 10200, tipo: tipo),
    ], lleno: lleno).hallazgos.firstOrNull?.codigo;
    expect(codigo(TipoRegistro.tanqueada), Codigo.l2);
    expect(codigo(TipoRegistro.tanqueada, lleno: false), isNull);
    expect(codigo(TipoRegistro.lectura), isNull, reason: 'el alta de la moto');
  });
}
