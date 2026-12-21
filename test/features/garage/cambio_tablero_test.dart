import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/garage/domain/cambio_tablero.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';

import '../../apoyo/base_de_prueba.dart';

Registro _r(String id, int mes, int dia, int lecturaKm, {int? totalKm}) =>
    Registro(
      id: id,
      tipo: TipoRegistro.gasto,
      fecha: Fecha(2026, mes, dia),
      orden: 0,
      tableroId: 's1',
      lecturaM: kmAMetros(lecturaKm),
      totalM: kmAMetros(totalKm ?? lecturaKm),
    );

void main() {
  PlanCambioTablero planear(
    List<Registro> linea, {
    Fecha? fecha,
    int fin = 10560,
    int inicio = 0,
    EstadoSalto salto = EstadoSalto.ninguno,
    int saltoKm = 0,
  }) => planearCambioDeTablero(
    cambio: CambioTablero(
      fecha: fecha ?? Fecha(2026, 3, 28),
      lecturaFinalM: kmAMetros(fin),
      lecturaInicialM: kmAMetros(inicio),
      salto: salto,
      saltoM: kmAMetros(saltoKm),
    ),
    linea: linea,
    tableros: [Tablero(tableroInicial, Fecha(2026, 3, 1))],
  );

  test('la distancia real continúa donde terminó el tablero viejo', () {
    final p = planear([_r('a', 3, 24, 10500)]);
    expect(p.aplicable, isTrue);
    expect(p.totalAlInstalarM, kmAMetros(10560));
    expect(p.secuencia, 2);
    expect(p.afectados, isEmpty);
  });

  test('un tablero usado y un tramo sin tablero', () {
    final p = planear(
      [],
      inicio: 4300,
      salto: EstadoSalto.estimado,
      saltoKm: 40,
    );
    expect(p.totalAlInstalarM, kmAMetros(10600));
  });

  test('anotado meses después, los registros posteriores pasan al nuevo', () {
    final p = planear([
      _r('antes', 3, 24, 10500),
      _r('despues', 4, 2, 145),
      _r('mas', 5, 2, 900),
    ]);
    expect(p.aplicable, isTrue);
    expect(p.pasanAlNuevo.map((r) => r.id), ['despues', 'mas']);
    expect(
      {for (final a in p.afectados) a.registro.id: a.totalDespuesM ~/ 1000},
      {'despues': 10705, 'mas': 11460},
    );
  });

  group('conflictos', () {
    test('un registro previo supera la lectura final', () {
      final p = planear([_r('a', 3, 20, 10700)]);
      expect(
        p.conflictos[ConflictoTablero.registrosSuperanLaFinal]!.single.id,
        'a',
      );
    });

    test('un registro posterior no llega a la lectura inicial', () {
      final p = planear([_r('a', 4, 2, 100)], inicio: 500);
      expect(
        p.conflictos.keys,
        contains(ConflictoTablero.registrosMenoresQueLaInicial),
      );
    });

    test('fecha anterior al tablero actual y final menor que la inicial', () {
      final p = planear([], fecha: Fecha(2026, 2, 1), fin: 9000);
      expect(p.conflictos.keys, {
        ConflictoTablero.fechaAnteriorAlTableroActual,
        ConflictoTablero.finalMenorQueInicial,
      });
    });

    test('los registros posteriores retroceden entre sí', () {
      final p = planear([_r('a', 4, 2, 900), _r('b', 5, 2, 145)]);
      expect(p.conflictos[ConflictoTablero.lineaRetrocede]!.single.id, 'b');
      expect(p.aplicable, isFalse);
    });
  });
}
