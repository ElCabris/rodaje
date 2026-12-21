import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/analysis/domain/alertas.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';

Alerta _alerta(
  String huella, {
  Nivel nivel = Nivel.advertencia,
  List<String> observados = const ['t5'],
  List<String> base = const ['t1', 't2'],
  String regla = 'consumo.pico',
}) => Alerta(
  regla: regla,
  version: 1,
  nivel: nivel,
  huella: huella,
  observados: observados,
  base: base,
  calculo: const {'z': 3},
);

AlertaGuardada _guardada(
  Alerta a,
  EstadoAlerta estado, {
  Map<String, String>? firmas,
}) => AlertaGuardada(
  id: 'id-${a.huella}',
  alerta: a,
  estado: estado,
  detectadaEl: Fecha(2026, 5, 1),
  firmas:
      firmas ??
      {
        for (final id in [...a.observados, ...a.base]) id: 'f',
      },
);

const _firmas = {'t1': 'f', 't2': 'f', 't5': 'f', 't6': 'f'};

void main() {
  group('conciliar', () {
    List<CambioDeAlerta> conciliar(
      List<AlertaGuardada> guardadas,
      List<Alerta> detectadas, [
      Map<String, String> firmas = _firmas,
    ]) => conciliarAlertas(guardadas, Deteccion(detectadas, firmas));

    test('lo nuevo entra como nueva, con las firmas de lo que cita', () {
      final [c] = conciliar(const [], [_alerta('a')]);
      expect((c.id, c.estado), (null, EstadoAlerta.nueva));
      expect(c.firmas, {'t5': 'f', 't1': 'f', 't2': 'f'});
    });

    test('si nada cambió no hay que escribir', () {
      final a = _alerta('a');
      for (final e in EstadoAlerta.values.where(
        (e) => e != EstadoAlerta.obsoleta,
      )) {
        expect(conciliar([_guardada(a, e)], [a]), isEmpty, reason: '$e');
      }
      // Los valores del cálculo de hoy no cuentan.
      final otra = Alerta(
        regla: a.regla,
        version: 1,
        nivel: a.nivel,
        huella: 'a',
        observados: a.observados,
        base: a.base,
        calculo: const {'z': 4},
      );
      expect(conciliar([_guardada(a, EstadoAlerta.nueva)], [otra]), isEmpty);
    });

    test(
      'al cambiar nivel, registros o firmas se guarda sin tocar el estado',
      () {
        final a = _alerta('a');
        final g = _guardada(a, EstadoAlerta.confirmada);
        for (final (detectada, firmas) in [
          (_alerta('a', nivel: Nivel.prioritaria), _firmas),
          (_alerta('a', observados: ['t5', 't6']), _firmas),
          (_alerta('a', base: ['t1']), _firmas),
          (a, {..._firmas, 't5': 'corregida'}),
        ]) {
          final [c] = conciliar([g], [detectada], firmas);
          expect((c.id, c.estado, c.alerta), (g.id, g.estado, detectada));
        }
      },
    );

    test('una descartada vuelve solo si empeora', () {
      final g = _guardada(_alerta('a'), EstadoAlerta.descartada);
      expect(
        conciliar(
          [g],
          [
            _alerta('a', observados: ['t5', 't6']),
          ],
        ).single.estado,
        EstadoAlerta.descartada,
      );
      expect(
        conciliar([g], [_alerta('a', nivel: Nivel.prioritaria)]).single.estado,
        EstadoAlerta.nueva,
      );
      expect(
        conciliar([g], [_alerta('a', nivel: Nivel.informativo)]).single.estado,
        EstadoAlerta.descartada,
      );
    });

    test('una resuelta vuelve si se repite en registros nuevos', () {
      final g = _guardada(_alerta('a'), EstadoAlerta.resuelta);
      expect(
        conciliar(
          [g],
          [
            _alerta('a', observados: ['t5', 't6']),
          ],
        ).single.estado,
        EstadoAlerta.nueva,
      );
      expect(
        conciliar([g], [_alerta('a', observados: [])]).single.estado,
        EstadoAlerta.resuelta,
      );
    });

    test('una obsoleta que se vuelve a cumplir es nueva otra vez', () {
      final a = _alerta('a');
      final g = _guardada(a, EstadoAlerta.obsoleta);
      expect(conciliar([g], [a]).single.estado, EstadoAlerta.nueva);
      expect(conciliar([g], const []), isEmpty);
    });

    test('lo que deja de cumplirse sin revisar queda obsoleto', () {
      final g = _guardada(_alerta('a'), EstadoAlerta.nueva);
      final [c] = conciliar([g], const []);
      expect((c.id, c.estado, c.alerta), (g.id, EstadoAlerta.obsoleta, null));
    });

    test('lo revisado se queda, salvo que cambie un registro que cita', () {
      for (final e in [
        EstadoAlerta.confirmada,
        EstadoAlerta.descartada,
        EstadoAlerta.resuelta,
      ]) {
        final g = _guardada(_alerta('a'), e);
        expect(conciliar([g], const []), isEmpty, reason: '$e');
        for (final firmas in [
          {..._firmas, 't1': 'corregida'},
          {'t1': 'f', 't5': 'f'}, // t2 se borró
        ]) {
          expect(
            conciliar([g], const [], firmas).single.estado,
            EstadoAlerta.obsoleta,
            reason: '$e',
          );
        }
      }
    });
  });

  test('solo los picos de consumo dan veredicto, y confirmar gana', () {
    final v = veredictos([
      _guardada(_alerta('p1', observados: ['a', 'b']), EstadoAlerta.descartada),
      _guardada(_alerta('p2', observados: ['b', 'c']), EstadoAlerta.resuelta),
      _guardada(_alerta('p3', observados: ['d']), EstadoAlerta.confirmada),
      _guardada(_alerta('p4', observados: ['e']), EstadoAlerta.nueva),
      _guardada(_alerta('p5', observados: ['f']), EstadoAlerta.obsoleta),
      _guardada(
        _alerta('t', observados: ['g'], regla: 'consumo.tendencia'),
        EstadoAlerta.confirmada,
      ),
    ]);
    expect(v, {
      'a': Veredicto.descartada,
      'b': Veredicto.confirmada,
      'c': Veredicto.confirmada,
      'd': Veredicto.confirmada,
    });
  });

  test('las razones de tráfico o clima son solo para el consumo', () {
    expect(RazonDescarte.para('consumo.tendencia'), RazonDescarte.values);
    expect(RazonDescarte.para('pieza.reincidente'), [
      RazonDescarte.registroErrado,
      RazonDescarte.otra,
    ]);
  });

  group('detectar', () {
    Registro registro(String id, Fecha f, int km) => Registro(
      id: id,
      tipo: TipoRegistro.mantenimiento,
      fecha: f,
      orden: 0,
      totalM: kmAMetros(km),
    );
    final linea = [
      registro('m1', Fecha(2025, 1, 15), 1000),
      registro('m2', Fecha(2025, 6, 1), 6000),
      registro('m3', Fecha(2025, 8, 1), 7000),
      registro('m4', Fecha(2025, 9, 1), 7500),
    ];
    Reemplazo cambio(
      String id,
      int km, {
      String pieza = 'brake_front',
      String? posicion,
      bool seguridad = true,
      int? intervalo,
    }) => Reemplazo(
      registroId: id,
      pieza: pieza,
      posicion: posicion,
      totalM: kmAMetros(km),
      intervaloM: intervalo,
      esDeSeguridad: seguridad,
    );
    Deteccion conTaller(List<Reemplazo> reemplazos) => detectar(
      ventanas: const [],
      guardadas: const [],
      taller: HistorialTaller(reemplazos: reemplazos),
      agenda: null,
      lineas: const [],
      linea: linea,
      hoy: Fecha(2025, 9, 2),
    );

    test('la misma pieza como trabajo y como repuesto da una sola alerta', () {
      final d = conTaller([
        for (final (id, km) in [('m1', 1000), ('m2', 6000), ('m3', 7000)]) ...[
          cambio(id, km, intervalo: kmAMetros(5000)),
          cambio(
            id,
            km,
            pieza: 'pastillas',
            posicion: 'front',
            seguridad: false,
          ),
        ],
        cambio('m4', 7500, intervalo: kmAMetros(5000)),
        cambio('m4', 7500, pieza: 'pastillas', posicion: 'front'),
      ]);
      final piezas = d.alertas.where((a) => a.regla == 'pieza.reincidente');
      expect(piezas.single.componentes, ['brake_front']);
      expect(piezas.single.nivel, Nivel.prioritaria);
      expect(d.firmas['m4'], '2025-09-01|7500000');
    });

    test('dos piezas iguales en un registro no son una que duró 0 km', () {
      final d = conTaller([
        for (final (id, km) in [('m1', 1000), ('m2', 6000), ('m3', 7000)]) ...[
          cambio(id, km, pieza: 'bombillo', seguridad: false),
          cambio(id, km, pieza: 'bombillo', seguridad: false),
        ],
      ]);
      expect(d.alertas, isEmpty);
    });

    test('una llanta sin posición no se sabe cuál es', () {
      final d = conTaller([
        for (final (id, km) in [('m1', 1000), ('m2', 6000), ('m3', 6500)])
          cambio(id, km, pieza: 'llanta', intervalo: kmAMetros(10000)),
      ]);
      expect(d.alertas, isEmpty);
    });

    test('el gasto por mes toma solo meses completos, en costo causado', () {
      LineaCosto linea(Fecha f, int pesos, {bool recurrente = true}) =>
          LineaCosto(
            id: '$f',
            fecha: f,
            categoria: 'insurance',
            grupo: GrupoCosto.propiedad,
            importe: aCentesimas(pesos),
            recurrente: recurrente,
            reparto: RepartoTiempo(f, f.masMeses(2)),
          );
      final meses = gastoPorMes(
        [
          linea(Fecha(2025, 1, 20), 1000),
          linea(Fecha(2025, 6, 1), 6100),
          linea(Fecha(2025, 7, 1), 99999, recurrente: false),
        ],
        [registro('m1', Fecha(2025, 1, 20), 1000)],
        Fecha(2025, 9, 2),
      );
      expect(
        [for (final m in meses) m.mes],
        [
          '2025-02',
          '2025-03',
          '2025-04',
          '2025-05',
          '2025-06',
          '2025-07',
          '2025-08',
        ],
      );
      expect(meses[5].importe, aCentesimas(3100));
      expect(meses.last.importe, 0);
      expect(
        gastoPorMes(const [], [
          registro('m', Fecha(2020, 1, 1), 0),
        ], Fecha(2025, 9, 2)),
        hasLength(GastoMensualAlto.baseMaxima + 1),
      );
    });
  });

  test('las abiertas van primero y por nivel; lo de hoy manda', () {
    final hoy = _alerta('b', nivel: Nivel.prioritaria);
    final unidas = unirAlertas([
      _guardada(_alerta('a', nivel: Nivel.informativo), EstadoAlerta.nueva),
      _guardada(_alerta('b'), EstadoAlerta.nueva),
      _guardada(_alerta('c'), EstadoAlerta.confirmada),
      _guardada(_alerta('d'), EstadoAlerta.confirmada),
      _guardada(_alerta('e'), EstadoAlerta.obsoleta),
    ], Deteccion([hoy, _alerta('c'), _alerta('e')], _firmas));
    expect(
      [for (final a in unidas) a.alerta.huella],
      ['b', 'a', 'c', 'd', 'e'],
    );
    expect(unidas.first.alerta.nivel, Nivel.prioritaria);
    expect(
      [for (final a in unidas) a.abierta],
      [true, true, true, false, false],
    );
    expect(unidas.last.vigente, isFalse, reason: 'una obsoleta no revive sola');
  });
}
