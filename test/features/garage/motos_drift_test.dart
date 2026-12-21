import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/garage/data/motos_drift.dart';
import 'package:rodaje/features/garage/domain/cambio_tablero.dart';
import 'package:rodaje/features/garage/domain/moto.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';
import 'package:rodaje/features/timeline/domain/ubicar.dart';

import '../../apoyo/base_de_prueba.dart';

const _ficha = FichaMoto(
  apodo: ' La Negra ',
  marca: 'Ficticia',
  modelo: 'Uno',
  anio: 2022,
  capacidadMl: 12000,
  reservaMl: 2000,
  transmision: Transmision.cadena,
);

void main() {
  late BaseDePrueba p;
  late MotosDrift motos;
  late BitacoraDrift bitacora;

  setUp(() async {
    p = await BaseDePrueba.abrir();
    motos = MotosDrift(p.base, p.escritor);
    bitacora = BitacoraDrift(p.base, p.escritor);
  });

  Future<String> crear([FichaMoto ficha = _ficha]) =>
      motos.crear(ficha, lecturaM: kmAMetros(10000), fecha: Fecha(2026, 3, 1));

  test('crear deja la moto activa, con tablero y odómetro', () async {
    final id = await crear();
    final m = (await motos.observarActiva().first)!;
    expect(
      (m.id, m.apodo, m.capacidadMl, m.reservaMl),
      (id, 'La Negra', 12000, 2000),
    );
    expect((m.transmision, m.alimentacion), (Transmision.cadena, null));
    final t = (await motos.observarTableros(id).first).single;
    expect(t.tramo.aperturaM, kmAMetros(10000));
    final r = (await bitacora.observar(id).first).single;
    expect(r.totalM, kmAMetros(10000));
  });

  test('una ficha inválida no guarda nada', () async {
    const mala = FichaMoto(apodo: '', marca: 'x', modelo: 'y', reservaMl: 5);
    expect(mala.errores, {CampoFicha.apodo, CampoFicha.reserva});
    await expectLater(crear(mala), throwsArgumentError);
    expect(await motos.observar().first, isEmpty);
  });

  test('elegir otra moto se recuerda y no se anota en la auditoría', () async {
    final uno = await crear();
    final dos = await crear();
    expect((await motos.observarActiva().first)!.id, dos);
    final antes = (await p.base.select(p.base.changeLog).get()).length;
    await motos.activar(uno);
    expect((await motos.observarActiva().first)!.id, uno);
    expect(await p.base.select(p.base.changeLog).get(), hasLength(antes));
  });

  test('si la moto elegida no existe, queda otra activa', () async {
    final uno = await crear();
    await motos.activar('no-existe');
    expect((await motos.observarActiva().first)!.id, uno);
  });

  test('sin motos no hay activa', () async {
    expect(await motos.observarActiva().first, isNull);
  });

  test(
    'corregir la ficha edita el dato vigente y guarda el anterior',
    () async {
      final id = await crear();
      await motos.corregir(
        id,
        const FichaMoto(
          apodo: 'Negra',
          marca: 'Ficticia',
          modelo: 'Uno',
          capacidadMl: 13000,
        ),
      );
      final m = (await motos.observarActiva().first)!;
      expect((m.apodo, m.capacidadMl, m.reservaMl), ('Negra', 13000, null));
      final specs = await p.base.select(p.base.vehicleSpecs).get();
      expect(specs, hasLength(2), reason: 'no se crean versiones nuevas');
      final log = await p.base.select(p.base.changeLog).get();
      expect(log.map((l) => l.beforeJson ?? ''), anyElement(contains('12000')));
    },
  );

  test('el uso se guarda en la ficha y se deshace', () async {
    final id = await crear();
    Future<Set<Uso>> usos() async => (await motos.observarActiva().first)!.usos;
    expect(await usos(), isEmpty);
    await motos.guardarUsos(id, {Uso.lluvia, Uso.ciudad});
    expect(await usos(), {Uso.ciudad, Uso.lluvia});
    final deshacer = await motos.guardarUsos(id, {Uso.costa});
    expect(await usos(), {Uso.costa});
    await deshacer();
    expect(await usos(), {Uso.ciudad, Uso.lluvia});
    await motos.guardarUsos(id, const {});
    expect(await usos(), isEmpty);
  });

  test('el valor guarda la compra, lo que vale y cuándo se dijo', () async {
    final id = await crear();
    Future<ValorDeMoto> valor() => motos.observarValor(id).first;
    expect((await valor()).precio, isNull);
    await motos.guardarValor(
      id,
      ValorDeMoto(
        compradaEl: Fecha(2024, 5, 3),
        precio: aCentesimas(8000000),
        lecturaCompraM: kmAMetros(12),
        actual: aCentesimas(6200000),
        actualEl: Fecha(2026, 3, 1),
      ),
    );
    var v = await valor();
    expect((v.compradaEl, v.precio), (Fecha(2024, 5, 3), 800000000));
    expect((v.lecturaCompraM, v.actual), (12000, 620000000));

    // Corregir la compra no cambia la fecha del avalúo; cambiar el valor, sí.
    ValorDeMoto con({required int precio, required int actual}) => ValorDeMoto(
      compradaEl: v.compradaEl,
      precio: precio,
      lecturaCompraM: v.lecturaCompraM,
      actual: actual,
      actualEl: Fecha(2026, 9, 1),
    );
    await motos.guardarValor(id, con(precio: 1, actual: v.actual!));
    expect((await valor()).actualEl, Fecha(2026, 3, 1));
    final deshacer = await motos.guardarValor(id, con(precio: 1, actual: 5));
    v = await valor();
    expect((v.actual, v.actualEl), (5, Fecha(2026, 9, 1)));
    await deshacer();
    v = await valor();
    expect((v.actual, v.actualEl), (620000000, Fecha(2026, 3, 1)));

    await motos.guardarValor(id, const ValorDeMoto());
    v = await valor();
    expect((v.precio, v.actual, v.lecturaCompraM), (null, null, null));
    expect(
      () => motos.guardarValor(id, const ValorDeMoto(actual: -1)),
      throwsArgumentError,
    );
  });

  test('cambiar el tablero mueve registros y conserva la distancia', () async {
    final id = await crear();
    Future<PlanCambioTablero> plan(int fin) async => planearCambioDeTablero(
      cambio: CambioTablero(
        fecha: Fecha(2026, 3, 28),
        lecturaFinalM: kmAMetros(fin),
        lecturaInicialM: 0,
      ),
      linea: await bitacora.observar(id).first,
      tableros: await motos.observarTableros(id).first,
    );

    await motos.cambiarTablero(id, await plan(10560));
    final tableros = await motos.observarTableros(id).first;
    expect(tableros, hasLength(2));
    expect(tableros.first.tramo.lecturaFinalM, kmAMetros(10560));
    final o = Odometro(tableros.map((t) => t.tramo));
    expect(o.total(tableros.last.tramo.id, kmAMetros(145)), kmAMetros(10705));
  });

  test('un cambio anotado tarde pasa al tablero nuevo lo posterior', () async {
    final id = await crear();
    final fecha = Fecha(2026, 4, 2);
    final tableros = await motos.observarTableros(id).first;
    final registro = await bitacora.guardarLectura(
      motoId: id,
      fecha: fecha,
      ubicacion: ubicar(
        fecha: fecha,
        lecturaM: kmAMetros(10700),
        linea: await bitacora.observar(id).first,
        tableros: tableros,
      ),
    );
    // El tablero nuevo era usado: ya marcaba 10.600 km.
    final plan = planearCambioDeTablero(
      cambio: CambioTablero(
        fecha: Fecha(2026, 3, 28),
        lecturaFinalM: kmAMetros(10560),
        lecturaInicialM: kmAMetros(10600),
      ),
      linea: await bitacora.observar(id).first,
      tableros: tableros,
    );
    await motos.cambiarTablero(id, plan);

    final r = (await bitacora.observar(id).first).last;
    expect(r.id, registro);
    expect(r.lecturaM, kmAMetros(10700), reason: 'la lectura no se toca');
    expect(r.totalM, kmAMetros(10660));
    expect(plan.afectados.single.totalDespuesM, r.totalM);
  });

  test('un cambio con conflictos no se puede aplicar', () async {
    final id = await crear();
    final plan = planearCambioDeTablero(
      cambio: CambioTablero(
        fecha: Fecha(2026, 3, 28),
        lecturaFinalM: kmAMetros(9000),
        lecturaInicialM: 0,
      ),
      linea: await bitacora.observar(id).first,
      tableros: await motos.observarTableros(id).first,
    );
    expect(() => motos.cambiarTablero(id, plan), throwsArgumentError);
    expect(await motos.observarTableros(id).first, hasLength(1));
  });
}
