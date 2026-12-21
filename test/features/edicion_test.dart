import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/expenses/data/gastos_drift.dart';
import 'package:rodaje/features/expenses/domain/gasto.dart';
import 'package:rodaje/features/expenses/domain/revisar_gasto.dart';
import 'package:rodaje/features/fuel/data/combustible_drift.dart';
import 'package:rodaje/features/fuel/domain/consumo_de_moto.dart';
import 'package:rodaje/features/fuel/domain/revisar.dart';
import 'package:rodaje/features/fuel/domain/tanqueada.dart';
import 'package:rodaje/features/garage/data/motos_drift.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';
import 'package:rodaje/features/timeline/domain/ubicar.dart';

import '../apoyo/base_de_prueba.dart';

void main() {
  late BaseDePrueba p;
  late CombustibleDrift combustible;
  late GastosDrift gastos;
  late BitacoraDrift bitacora;
  late MotosDrift motos;
  final hoy = Fecha(2026, 12, 21);

  setUp(() async {
    p = await BaseDePrueba.abrir();
    await p.conMoto();
    combustible = CombustibleDrift(p.base, p.escritor);
    gastos = GastosDrift(p.base, p.escritor);
    bitacora = BitacoraDrift(p.base, p.escritor);
    motos = MotosDrift(p.base, p.escritor);
  });

  Future<List<Registro>> linea() => bitacora.observar('v1').first;
  Future<List<Tablero>> tableros() => motos.observarTableros('v1').first;
  Future<List<RegistroTanqueada>> tanqueadas() =>
      combustible.observar('v1').first;
  Future<Registro> registro(String id) async =>
      (await linea()).firstWhere((r) => r.id == id);

  Future<RevisionTanqueada> revisar(
    BorradorTanqueada b, {
    String? editando,
  }) async => revisarTanqueada(
    b,
    hoy: hoy,
    linea: await linea(),
    tableros: await tableros(),
    previas: await tanqueadas(),
    capacidadMl: 12000,
    actual: editando == null
        ? null
        : (
            registro: await registro(editando),
            datos: borradorDe(
              (await tanqueadas()).firstWhere((t) => t.id == editando),
            ),
          ),
  );

  BorradorTanqueada carga(
    int dia,
    int km,
    double galones, {
    bool completa = true,
    String? nota,
    String? estacion,
  }) => BorradorTanqueada(
    fecha: Fecha(2026, 3, dia),
    lecturaM: kmAMetros(km),
    ml: galonesAMl(galones),
    precioUnitario: aCentesimas(16000),
    completa: completa,
    nota: nota,
    estacion: estacion,
  );

  Future<String> tanquear(BorradorTanqueada b) async =>
      combustible.guardar('v1', b, await revisar(b));
  Future<Deshacer> corregir(String id, BorradorTanqueada b) async =>
      combustible.editar(id, b, await revisar(b, editando: id));

  /// km/gal de cada tanque, por el número de su día. `null` si no hay cifra.
  Future<Map<int, String?>> consumo() async => {
    for (final v in analizarConsumo(
      tanqueadas: await tanqueadas(),
      tableros: await tableros(),
      capacidadMl: 12000,
    ).ventanas)
      (await registro(v.id)).fecha.dia: v.rendimiento?.kmPorGalon
          .toStringAsFixed(1),
  };

  /// Todo lo que ve el usuario, sin versiones ni auditoría.
  Future<String> estado() async {
    final datos = <String, Object?>{};
    for (final t in p.base.allTables) {
      if (t.actualTableName == 'change_log') continue;
      final filas = await p.base
          .customSelect('SELECT * FROM "${t.actualTableName}"')
          .get();
      datos[t.actualTableName] = [
        for (final f in filas)
          if (f.data['deleted_at'] == null)
            {...f.data}
              ..remove('updated_at')
              ..remove('hlc')
              ..remove('device_id'),
      ];
    }
    return jsonEncode(datos);
  }

  Future<int> renglones() async =>
      (await p.base.select(p.base.changeLog).get()).length;

  Future<({String parcial, String lleno, String ultimo})> ejemplo() async {
    await tanquear(carga(1, 10000, 2.1));
    return (
      parcial: await tanquear(carga(8, 10120, 1, completa: false)),
      lleno: await tanquear(carga(15, 10290, 1.5)),
      ultimo: await tanquear(carga(24, 10500, 1.8)),
    );
  }

  group('tanqueada', () {
    test('corregir el odómetro mueve las dos ventanas vecinas', () async {
      final e = await ejemplo();
      expect(await consumo(), {15: '116.0', 24: '116.7'});
      final antes = await estado();
      final deshacer = await corregir(e.lleno, carga(15, 10300, 1.5));
      expect(await consumo(), {15: '120.0', 24: '111.1'});
      await deshacer();
      expect(await consumo(), {15: '116.0', 24: '116.7'});
      expect(await estado(), antes);
    });

    test('pasar de lleno a parcial une las ventanas (E4)', () async {
      final e = await ejemplo();
      await corregir(e.lleno, carga(15, 10290, 1.5, completa: false));
      // 500 km con 1 + 1,5 + 1,8 galones.
      expect(await consumo(), {24: '116.3'});
    });

    test('cambiar la fecha la valida en su nuevo sitio (E5)', () async {
      final e = await ejemplo();
      final tarde = carga(26, 10290, 1.5);
      expect((await revisar(tarde, editando: e.lleno)).sePuedeGuardar, isFalse);
      await expectLater(corregir(e.lleno, tarde), throwsArgumentError);

      await corregir(e.lleno, carga(26, 10600, 1.5));
      expect([for (final r in await linea()) r.fecha.dia], [1, 8, 24, 26]);
      expect(await consumo(), {24: '178.6', 26: '66.7'});
    });

    test('el costo se corrige en la misma línea, sin duplicarse', () async {
      final e = await ejemplo();
      await corregir(e.lleno, carga(15, 10290, 2));
      final lineas = await p.base.select(p.base.costLines).get();
      expect(lineas, hasLength(4));
      expect((await registro(e.lleno)).importe, aCentesimas(32000));
    });

    test('queda el valor anterior, el nuevo y el motivo', () async {
      final e = await ejemplo();
      await corregir(e.lleno, carga(15, 10300, 1.5));
      final log = (await p.base.select(p.base.changeLog).get()).last;
      expect((log.tableName$, log.rowId), ('entries', e.lleno));
      expect((log.op, log.reason), ('update', 'corrección'));
      Object? lectura(String? json) => (jsonDecode(json!) as Map)['odometer_m'];
      expect(lectura(log.beforeJson), 10290000);
      expect(lectura(log.afterJson), 10300000);
    });

    test('guardar sin cambiar nada no escribe nada', () async {
      final e = await ejemplo();
      final antes = await renglones();
      final t = (await tanqueadas()).firstWhere((t) => t.id == e.lleno);
      await corregir(e.lleno, borradorDe(t));
      expect(await renglones(), antes);
    });

    test('corregir solo la nota no la mueve dentro del día', () async {
      final e = await ejemplo();
      final a = await tanquear(carga(15, 10290, 0.5, completa: false));
      Future<List<String>> orden() async => [
        for (final r in await linea())
          if (r.fecha.dia == 15) r.id,
      ];
      expect(await orden(), [e.lleno, a]);
      await corregir(e.lleno, carga(15, 10290, 1.5, nota: 'ficticia'));
      expect(await orden(), [e.lleno, a]);
      expect((await registro(e.lleno)).nota, 'ficticia');
    });

    test('la estación nueva se deshace con lo demás', () async {
      final e = await ejemplo();
      final antes = await estado();
      final deshacer = await corregir(
        e.lleno,
        carga(15, 10290, 1.5, estacion: 'Ficticia'),
      );
      expect((await tanqueadas())[2].estacion, 'Ficticia');
      await deshacer();
      expect(await estado(), antes);
    });

    test('deshacer no pisa otro cambio hecho después', () async {
      final e = await ejemplo();
      final deshacer = await corregir(e.lleno, carga(15, 10300, 1.5));
      await corregir(e.lleno, carga(15, 10300, 1.5, nota: 'después'));
      await deshacer();
      final r = await registro(e.lleno);
      expect((r.lecturaM, r.nota), (10290000, 'después'));
    });
  });

  group('por revisar', () {
    test('queda anotado qué se confirmó y se puede quitar', () async {
      await tanquear(carga(1, 10000, 2.1));
      // Más de lo que cabe y 1.500 km en un día.
      final id = await tanquear(carga(2, 11500, 4));
      expect((await registro(id)).porRevisar, [Codigo.l3, Codigo.v6]);
      final deshacer = await bitacora.marcarRevisado(id);
      expect((await registro(id)).porRevisar, isEmpty);
      await deshacer();
      expect((await registro(id)).porRevisar, [Codigo.l3, Codigo.v6]);
    });

    test('desaparece al corregir el dato', () async {
      await tanquear(carga(1, 10000, 2.1));
      final id = await tanquear(carga(2, 11500, 2));
      await corregir(id, carga(2, 10150, 2));
      expect((await registro(id)).porRevisar, isEmpty);
    });

    test('corregir solo la nota no pregunta de nuevo ni la cambia', () async {
      await tanquear(carga(1, 10000, 2.1));
      final id = await tanquear(carga(2, 11500, 2));
      final conNota = carga(2, 11500, 2, nota: 'ficticia');
      final r = await revisar(conNota, editando: id);
      expect(r.advertencias, isEmpty);
      await combustible.editar(id, conNota, r);
      expect((await registro(id)).porRevisar, [Codigo.l3]);

      await bitacora.marcarRevisado(id);
      await corregir(id, carga(2, 11500, 2, nota: 'otra'));
      expect((await registro(id)).porRevisar, isEmpty);
    });
  });

  group('gasto', () {
    Future<RevisionGasto> revisarG(BorradorGasto b, {String? editando}) async =>
        revisarGasto(
          b,
          hoy: hoy,
          linea: await linea(),
          tableros: await tableros(),
          actual: editando == null
              ? null
              : (
                  registro: await registro(editando),
                  datos: await gastos.leer(editando),
                ),
        );
    Future<String> guardar(BorradorGasto b) async =>
        gastos.guardar('v1', b, await revisarG(b));

    final soat = BorradorGasto(
      fecha: Fecha(2026, 3, 2),
      detalle: const GastoGeneral('insurance'),
      importe: aCentesimas(400000),
      lecturaM: kmAMetros(10050),
      recurrente: false,
      cubre: Periodo(Fecha(2026, 3, 2), Fecha(2027, 3, 2)),
      descripcion: 'SOAT ficticio',
      nota: 'nota',
    );
    const aditivo = Aditivo('Uno', AplicadoA.aceite, cantidadMl: 100);

    test('se lee tal como se escribió', () async {
      final id = await guardar(soat);
      final b = await gastos.leer(id);
      expect(b.fecha, soat.fecha);
      expect((b.detalle as GastoGeneral).categoria, 'insurance');
      expect((b.importe, b.lecturaM), (soat.importe, soat.lecturaM));
      expect((b.esReembolso, b.recurrente), (false, false));
      expect(
        (b.cubre!.desde, b.cubre!.hasta),
        (soat.cubre!.desde, soat.cubre!.hasta),
      );
      expect((b.descripcion, b.nota), ('SOAT ficticio', 'nota'));
      final a = await guardar(
        BorradorGasto(
          fecha: Fecha(2026, 3, 3),
          detalle: aditivo,
          importe: 100,
          esReembolso: true,
        ),
      );
      final leido = await gastos.leer(a);
      final d = leido.detalle as Aditivo;
      expect(
        (d.producto, d.aplicadoA, d.cantidadMl),
        ('Uno', AplicadoA.aceite, 100),
      );
      expect((leido.importe, leido.esReembolso), (100, true));
    });

    test('se corrige y se deshace', () async {
      final id = await guardar(soat);
      final antes = await estado();
      final nuevo = BorradorGasto(
        fecha: Fecha(2026, 3, 5),
        detalle: const GastoGeneral('other'),
        importe: aCentesimas(1000),
        esReembolso: true,
      );
      final deshacer = await gastos.editar(
        id,
        nuevo,
        await revisarG(nuevo, editando: id),
      );
      final l = (await gastos.observarLineas('v1').first).single;
      expect((l.categoria, l.importe, l.reparto), ('other', -100000, null));
      final r = await registro(id);
      expect((r.titulo, r.nota, r.lecturaM), (null, null, null));
      await deshacer();
      expect(await estado(), antes);
    });

    test('no se compara consigo mismo al buscar repetidos', () async {
      final b = BorradorGasto(
        fecha: Fecha(2026, 3, 3),
        detalle: aditivo,
        importe: 500,
      );
      final id = await guardar(b);
      final otra = BorradorGasto(
        fecha: Fecha(2026, 3, 3),
        detalle: const Aditivo('Dos', AplicadoA.aceite),
        importe: 500,
        lecturaM: kmAMetros(10010),
      );
      expect((await revisarG(otra, editando: id)).hallazgos, isEmpty);
      expect((await revisarG(otra)).hallazgos.single.codigo, Codigo.l6);
    });
  });

  test('una lectura se corrige y la distancia se recalcula', () async {
    Future<Ubicacion> en(int dia, int km, [Registro? actual]) async => ubicar(
      fecha: Fecha(2026, 3, dia),
      lecturaM: kmAMetros(km),
      linea: await linea(),
      tableros: await tableros(),
      actual: actual,
    );
    final id = await bitacora.guardarLectura(
      motoId: 'v1',
      fecha: Fecha(2026, 3, 10),
      ubicacion: await en(10, 10200),
    );
    final r = await registro(id);
    final deshacer = await bitacora.editarLectura(
      id,
      fecha: Fecha(2026, 3, 9),
      ubicacion: await en(9, 10180, r),
    );
    final corregida = await registro(id);
    expect((corregida.fecha.dia, corregida.totalM), (9, 10180000));
    await deshacer();
    expect((await registro(id)).totalM, 10200000);
  });
}
