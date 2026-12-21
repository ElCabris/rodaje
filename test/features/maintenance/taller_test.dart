import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/core/fotos.dart';
import 'package:rodaje/data/db/integridad.dart';
import 'package:rodaje/data/db/registros.dart';
import 'package:rodaje/features/expenses/data/gastos_drift.dart';
import 'package:rodaje/features/garage/data/motos_drift.dart';
import 'package:rodaje/features/maintenance/data/taller_drift.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/maintenance/domain/revisar_intervencion.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';

import '../../apoyo/base_de_prueba.dart';

const _aceite = 'sistema.engine_oil.replace';
const _filtro = 'sistema.oil_filter.replace';
const _cadena = 'sistema.chain.lubricate';

void main() {
  late BaseDePrueba p;
  late TallerDrift taller;
  late BitacoraDrift bitacora;
  late GastosDrift gastos;
  final hoy = Fecha(2026, 12, 21);

  setUp(() async {
    p = await BaseDePrueba.abrir();
    addTearDown(() => comprobarIntegridad(p.base));
    await p.conMoto();
    taller = TallerDrift(p.base, p.escritor);
    bitacora = BitacoraDrift(p.base, p.escritor);
    gastos = GastosDrift(p.base, p.escritor);
  });

  Future<List<Registro>> linea() => bitacora.observar('v1').first;

  Future<RevisionIntervencion> revisar(
    BorradorIntervencion b, {
    String? editando,
  }) async => revisarIntervencion(
    b,
    hoy: hoy,
    linea: await linea(),
    tableros: await MotosDrift(p.base, p.escritor).observarTableros('v1').first,
    actual: editando == null
        ? null
        : (
            registro: (await linea()).firstWhere((r) => r.id == editando),
            datos: await taller.leer(editando),
          ),
  );
  Future<String> guardar(BorradorIntervencion b) async =>
      taller.guardar('v1', b, await revisar(b));

  /// Lo que se ve de una intervención, sin identificadores.
  Object resumen(BorradorIntervencion b) => [
    b.fecha.toString(),
    b.tipo,
    b.lecturaM,
    b.manoDeObra,
    b.taller,
    b.mecanico,
    b.descripcion,
    b.nota,
    for (final t in b.trabajos) (t.procedimientoId, t.hallazgo),
    for (final r in b.repuestos)
      (
        r.nombre,
        r.clase,
        r.lado,
        r.marca,
        r.referencia,
        r.cantidad,
        r.unidad,
        r.importe,
      ),
    for (final f in b.fotos) (f.sha256, f.esFactura),
  ];

  Foto foto(String letra) =>
      Foto(sha256: letra * 64, mime: 'image/jpeg', bytes: 10);

  BorradorIntervencion servicio() => BorradorIntervencion(
    fecha: Fecha(2026, 4, 2),
    lecturaM: kmAMetros(11000),
    trabajos: const [
      Trabajo(_aceite),
      Trabajo(_filtro, hallazgo: 'muy sucio'),
    ],
    repuestos: [
      Repuesto(
        'Aceite ficticio 10W-40',
        clase: ClaseRepuesto.lubricante,
        cantidad: 1100,
        unidad: UnidadRepuesto.mililitro,
        importe: aCentesimas(45000),
      ),
      Repuesto('Filtro', referencia: 'X-1', importe: aCentesimas(15000)),
      const Repuesto('Empaque', marca: 'Ficticia', lado: Lado.izquierdo),
    ],
    fotos: [foto('a')],
    manoDeObra: aCentesimas(20000),
    taller: 'Taller Ficticio',
    mecanico: 'Persona Ficticia',
    descripcion: 'Servicio de los 11.000',
    nota: 'Próxima vez pedir el tornillo',
  );

  test('un servicio se guarda completo y su dinero, una sola vez', () async {
    final id = await guardar(servicio());
    expect(resumen(await taller.leer(id)), resumen(servicio()));

    final r = (await linea()).single;
    expect(r.tipo, TipoRegistro.mantenimiento);
    expect(r.detalle, 'Aceite de motor, Filtro de aceite');
    expect(r.importe, aCentesimas(80000));

    final lineas = await gastos.observarLineas('v1').first;
    expect(
      {for (final l in lineas) l.categoria: l.importe},
      {
        'lubricant': aCentesimas(45000),
        'part': aCentesimas(15000),
        'labor': aCentesimas(20000),
      },
    );
    expect({for (final l in lineas) l.grupo}, {GrupoCosto.mantenimiento});
    expect(await taller.observarTalleres().first, ['Taller Ficticio']);
  });

  test('corregirlo cambia solo lo que se tocó y se puede deshacer', () async {
    final id = await guardar(servicio());
    final antes = await taller.leer(id);
    final [aceite, filtro, empaque] = antes.repuestos;
    final nuevo = BorradorIntervencion(
      fecha: antes.fecha,
      lecturaM: antes.lecturaM,
      tipo: TipoIntervencion.correctivo,
      trabajos: [antes.trabajos.first, const Trabajo(_cadena)],
      repuestos: [
        // Sin importe, con otro importe y nuevo; el filtro se quita.
        Repuesto(aceite.nombre, id: aceite.id),
        Repuesto(empaque.nombre, id: empaque.id, importe: aCentesimas(3000)),
        Repuesto('Bujía', importe: aCentesimas(18000)),
      ],
      fotos: [foto('b')],
      taller: 'taller ficticio',
    );
    final marca = await p.base
        .customSelect('SELECT max(seq) AS n FROM change_log')
        .getSingle();
    final deshacer = await taller.editar(
      id,
      nuevo,
      await revisar(nuevo, editando: id),
    );

    final leido = await taller.leer(id);
    expect(leido.tipo, TipoIntervencion.correctivo);
    expect(leido.trabajos.map((t) => t.procedimientoId), [_aceite, _cadena]);
    expect(leido.trabajos.first.id, antes.trabajos.first.id);
    expect(leido.repuestos.map((r) => (r.nombre, r.importe)), [
      ('Aceite ficticio 10W-40', null),
      ('Empaque', aCentesimas(3000)),
      ('Bujía', aCentesimas(18000)),
    ]);
    expect(leido.fotos.single.sha256, 'b' * 64);
    expect((leido.manoDeObra, leido.mecanico, leido.nota), (null, null, null));
    expect((await linea()).single.importe, aCentesimas(21000));
    expect(await taller.observarTalleres().first, ['Taller Ficticio']);
    final motivos = await p.base
        .customSelect(
          'SELECT DISTINCT reason FROM change_log '
          "WHERE seq > ${marca.read<int>('n')} AND op <> 'insert' "
          // La versión del registro sube sola con la de su detalle.
          'AND reason IS NOT NULL',
        )
        .get();
    expect(motivos.map((m) => m.read<String>('reason')), ['corrección']);
    expect(filtro.id, isNotNull);

    await deshacer();
    expect(resumen(await taller.leer(id)), resumen(antes));
    expect((await linea()).single.importe, aCentesimas(80000));
  });

  test('guardar sin cambiar nada no escribe nada', () async {
    final id = await guardar(servicio());
    Future<int> renglones() async =>
        (await p.base.select(p.base.changeLog).get()).length;
    final antes = await renglones();
    final b = await taller.leer(id);
    await taller.editar(id, b, await revisar(b, editando: id));
    expect(await renglones(), antes);
  });

  test('borrar y restaurar la intervención mueve todo con ella', () async {
    final id = await guardar(servicio());
    await bitacora.borrar(id);
    expect(await linea(), isEmpty);
    expect(await gastos.observarLineas('v1').first, isEmpty);
    await bitacora.restaurar(id);
    expect(resumen(await taller.leer(id)), resumen(servicio()));
  });

  test('sin decir qué se hizo no se guarda', () async {
    final vacia = BorradorIntervencion(
      fecha: Fecha(2026, 4, 2),
      manoDeObra: aCentesimas(1000),
    );
    final r = await revisar(vacia);
    expect(r.faltan, {FaltaEnIntervencion.queSeHizo});
    expect(() => taller.guardar('v1', vacia, r), throwsArgumentError);
    final sinNombre = BorradorIntervencion(
      fecha: Fecha(2026, 4, 2),
      repuestos: const [Repuesto(' - ')],
    );
    expect((await revisar(sinNombre)).faltan, {
      FaltaEnIntervencion.nombreDeRepuesto,
    });
    expect((await linea()), isEmpty);
  });

  test('avisa si parece repetida y si la lectura retrocede', () async {
    await guardar(servicio());
    final otra = await revisar(servicio());
    expect(otra.advertencias.map((h) => h.codigo), contains(Codigo.l6));
    final atras = BorradorIntervencion(
      fecha: Fecha(2026, 5, 1),
      lecturaM: kmAMetros(10500),
      trabajos: const [Trabajo(_cadena)],
    );
    expect((await revisar(atras)).sePuedeGuardar, isFalse);
  });

  test('un procedimiento propio no se duplica', () async {
    expect(await taller.observarProcedimientos().first, hasLength(35));
    final a = await taller.crearProcedimiento(
      ' Protector de cadena ',
      Accion.limpiar,
    );
    final b = await taller.crearProcedimiento(
      'protector de CADENA',
      Accion.limpiar,
    );
    final c = await taller.crearProcedimiento(
      'Protector de cadena',
      Accion.reemplazar,
    );
    expect((a.nombre, a.id), ('Protector de cadena', b.id));
    expect(c.id, isNot(a.id));
    // Uno incluido se reutiliza en lugar de crear otro igual.
    final incluido = await taller.crearProcedimiento(
      'bujia',
      Accion.reemplazar,
    );
    expect(incluido.id, 'sistema.spark_plug.replace');
    expect(await taller.observarProcedimientos().first, hasLength(37));
  });

  test('los identificadores salen en orden aunque sea a la vez', () {
    final ids = [for (var i = 0; i < 500; i++) nuevoId()];
    expect(ids, [...ids]..sort());
    expect(ids.toSet(), hasLength(500));
  });

  test('la clave de un repuesto ignora tildes, signos y mayúsculas', () {
    expect(const Repuesto('Bujía  NGK (nueva)').clave, 'bujia-ngk-nueva');
    expect(const Repuesto('BUJÍA NGK, nueva').clave, 'bujia-ngk-nueva');
    expect(const Repuesto('Piñón').clave, 'pinon');
  });
}
