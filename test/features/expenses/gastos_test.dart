import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/expenses/data/gastos_drift.dart';
import 'package:rodaje/features/expenses/domain/gasto.dart';
import 'package:rodaje/features/expenses/domain/resumen_gastos.dart';
import 'package:rodaje/features/expenses/domain/revisar_gasto.dart';
import 'package:rodaje/features/garage/data/motos_drift.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';

import '../../apoyo/base_de_prueba.dart';

void main() {
  late BaseDePrueba p;
  late GastosDrift gastos;
  late BitacoraDrift bitacora;
  late MotosDrift motos;

  setUp(() async {
    p = await BaseDePrueba.abrir();
    await p.conMoto();
    gastos = GastosDrift(p.base, p.escritor);
    bitacora = BitacoraDrift(p.base, p.escritor);
    motos = MotosDrift(p.base, p.escritor);
  });

  Future<RevisionGasto> revisar(BorradorGasto b) async => revisarGasto(
    b,
    hoy: Fecha(2026, 12, 21),
    linea: await bitacora.observar('v1').first,
    tableros: await motos.observarTableros('v1').first,
  );

  BorradorGasto gasto(
    int mes,
    int dia,
    num? pesos, {
    DetalleGasto detalle = const GastoGeneral('parking'),
    int? km,
    bool reembolso = false,
    bool recurrente = true,
    Periodo? cubre,
  }) => BorradorGasto(
    fecha: Fecha(2026, mes, dia),
    detalle: detalle,
    importe: pesos == null ? null : aCentesimas(pesos),
    lecturaM: km == null ? null : kmAMetros(km),
    esReembolso: reembolso,
    recurrente: recurrente,
    cubre: cubre,
  );

  Future<String> guardar(BorradorGasto b) async =>
      gastos.guardar('v1', b, await revisar(b));

  test('gasto, lavada y aditivo guardan su detalle y una sola línea', () async {
    await guardar(gasto(3, 2, 5000));
    await guardar(gasto(3, 3, 12000, detalle: const Lavada('General')));
    await guardar(
      gasto(
        3,
        4,
        18000,
        km: 10050,
        detalle: const Aditivo(
          'Limpiador ficticio',
          AplicadoA.combustible,
          cantidadMl: 100,
        ),
      ),
    );
    final lineas = await gastos.observarLineas('v1').first;
    expect(lineas.map((l) => l.categoria), ['parking', 'wash', 'additive']);
    final lavada = await p.base.select(p.base.washDetails).getSingle();
    expect(lavada.washType, 'General');
    final aditivo = await p.base.select(p.base.additiveDetails).getSingle();
    expect((aditivo.appliedTo, aditivo.quantityMl), ('fuel', 100));
  });

  test('lo que cubre un año se reparte sin tocar la caja', () async {
    final cubre = Periodo(Fecha(2026, 3, 15), Fecha(2027, 3, 15));
    await guardar(
      gasto(
        3,
        15,
        365000,
        detalle: const GastoGeneral('insurance'),
        cubre: cubre,
      ),
    );
    Future<ResumenGastos> mes(int m) async => resumirGastos(
      lineas: await gastos.observarLineas('v1').first,
      linea: await bitacora.observar('v1').first,
      periodo: Periodo.mes(2026, m),
    );
    final marzo = await mes(3), abril = await mes(4);
    expect(marzo.caja.total, aCentesimas(365000));
    expect(marzo.causado.total, aCentesimas(17000));
    expect(abril.caja.total, 0);
    expect(abril.causado.total, aCentesimas(30000));
    expect(abril.acumulado, aCentesimas(365000));
  });

  test('costo por km del mes con su calidad', () async {
    await guardar(gasto(3, 1, 0, km: 10000));
    await guardar(gasto(3, 20, 60000, detalle: const Lavada('x'), km: 10300));
    final r = resumirGastos(
      lineas: await gastos.observarLineas('v1').first,
      linea: await bitacora.observar('v1').first,
      periodo: Periodo.mes(2026, 3),
    );
    expect(r.costoPorKm.valor, aCentesimas(200));
    expect(r.costoPorKm.calidad, Calidad.estimada, reason: 'mes a medias');
  });

  test('un reembolso resta y exige marcarse', () async {
    await guardar(gasto(3, 2, 5000));
    await guardar(gasto(3, 3, 2000, reembolso: true));
    final l = await gastos.observarLineas('v1').first;
    expect(l.fold(0, (s, x) => s + x.importe), aCentesimas(3000));
    final r = await revisar(gasto(3, 4, -5));
    expect(r.hallazgos.single.codigo, Codigo.v3);
  });

  group('revisión', () {
    test('señala lo que falta', () async {
      expect((await revisar(gasto(3, 1, null))).faltan, {FaltaEnGasto.importe});
      expect(
        (await revisar(gasto(3, 1, 1, detalle: const Lavada(' ')))).faltan,
        {FaltaEnGasto.tipoDeLavado},
      );
      expect(
        (await revisar(
          gasto(3, 1, 1, detalle: const Aditivo('', AplicadoA.aceite)),
        )).faltan,
        {FaltaEnGasto.producto},
      );
    });

    test('el combustible no se puede anotar como gasto suelto', () async {
      final b = gasto(3, 1, 1, detalle: const GastoGeneral('fuel'));
      expect((await revisar(b)).faltan, {FaltaEnGasto.categoria});
      await expectLater(guardar(b), throwsArgumentError);
      final categorias = await gastos.observarCategorias().first;
      expect(
        categorias.map((c) => c.codigo),
        isNot(anyElement(isIn(categoriasReservadas))),
      );
    });

    test('dos gastos distintos en la misma parada no son duplicado', () async {
      await guardar(gasto(3, 2, 5000, km: 10050));
      expect((await revisar(gasto(3, 2, 7000, km: 10050))).hallazgos, isEmpty);
      final r = await revisar(gasto(3, 2, 5000));
      expect(r.advertencias.single.codigo, Codigo.l6);
    });
  });

  test('borrar el registro quita su dinero', () async {
    final id = await guardar(gasto(3, 2, 5000));
    await bitacora.borrar(id);
    expect(await gastos.observarLineas('v1').first, isEmpty);
    await bitacora.restaurar(id);
    expect(await gastos.observarLineas('v1').first, hasLength(1));
  });
}
