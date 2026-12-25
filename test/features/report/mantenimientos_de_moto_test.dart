import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/maintenance/data/taller_drift.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/maintenance/domain/revisar_intervencion.dart';
import 'package:rodaje/features/report/data/mantenimientos_de_moto_drift.dart';
import 'package:rodaje/features/report/domain/informe.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';

import '../../apoyo/base_de_prueba.dart';

// Datos ficticios.
void main() {
  late BaseDePrueba p;
  late TallerDrift taller;
  late MantenimientosDeMotoDrift mantenimientos;

  setUp(() async {
    p = await BaseDePrueba.abrir();
    await p.conMoto();
    taller = TallerDrift(p.base, p.escritor);
    mantenimientos = MantenimientosDeMotoDrift(p.base);
  });

  RevisionIntervencion revisar(BorradorIntervencion b) => revisarIntervencion(
    b,
    hoy: Fecha(2026, 12, 21),
    linea: const [],
    tableros: const [],
  );
  Future<String> guardar(BorradorIntervencion b) =>
      taller.guardar('v1', b, revisar(b));
  Future<Map<String, DetalleMantenimiento>> leer() =>
      mantenimientos.observar('v1').first;

  final completo = BorradorIntervencion(
    fecha: Fecha(2026, 4, 2),
    tipo: TipoIntervencion.correctivo,
    trabajos: const [
      Trabajo('sistema.air_filter.clean', hallazgo: 'muy sucio'),
      Trabajo('sistema.air_filter.replace'),
    ],
    repuestos: const [
      Repuesto(
        'Filtro de aire',
        lado: Lado.delantero,
        marca: 'Marca ficticia',
        referencia: 'FA-1',
        cantidad: 2,
        importe: 100,
      ),
      Repuesto(
        'Aceite 20W-50',
        cantidad: 900.5,
        unidad: UnidadRepuesto.mililitro,
      ),
    ],
    descripcion: 'Quedó sin ruido',
  );

  test('trabajos, repuestos, descripción y tipo, cada uno aparte', () async {
    final id = await guardar(completo);
    final m = (await leer())[id]!;
    expect(m.tipo, TipoIntervencion.correctivo);
    expect(
      [for (final t in m.trabajos) (t.nombre, t.accion)],
      [
        ('Filtro de aire', Accion.limpiar),
        ('Filtro de aire', Accion.reemplazar),
      ],
      reason: 'la misma pieza con dos acciones no se funde en una',
    );
    final [filtro, aceite] = m.repuestos;
    expect(
      (filtro.nombre, filtro.lado, filtro.marca, filtro.referencia),
      ('Filtro de aire', Lado.delantero, 'Marca ficticia', 'FA-1'),
    );
    expect((filtro.cantidad, filtro.unidad), (2, UnidadRepuesto.unidad));
    expect((aceite.cantidad, aceite.unidad), (900.5, UnidadRepuesto.mililitro));
    expect((aceite.lado, aceite.marca, aceite.referencia), (null, null, null));
    expect(m.descripcion, 'Quedó sin ruido');
  });

  test('del hallazgo solo se sabe si existe', () async {
    final con = await guardar(completo);
    final sin = await guardar(
      BorradorIntervencion(
        fecha: Fecha(2026, 5, 1),
        trabajos: const [Trabajo('sistema.air_filter.clean')],
      ),
    );
    final todos = await leer();
    expect(todos[con]!.conObservaciones, isTrue);
    expect(todos[sin]!.conObservaciones, isFalse);
  });

  test('lo que se quita o se borra deja de salir', () async {
    final id = await guardar(completo);
    final leido = await taller.leer(id);
    final corregido = BorradorIntervencion(
      fecha: leido.fecha,
      trabajos: [leido.trabajos.last],
      repuestos: [leido.repuestos.last],
    );
    await taller.editar(id, corregido, revisar(corregido));
    final m = (await leer())[id]!;
    expect(m.trabajos.single.accion, Accion.reemplazar);
    expect(m.repuestos.single.nombre, 'Aceite 20W-50');
    expect((m.descripcion, m.conObservaciones), (null, false));

    await BitacoraDrift(p.base, p.escritor).borrar(id);
    expect(await leer(), isEmpty);
  });

  test('no trae los de otra moto', () async {
    await guardar(completo);
    expect(await mantenimientos.observar('otra').first, isEmpty);
  });

  test('el detalle del historial y del CSV sigue igual', () async {
    await guardar(completo);
    final [r] = await BitacoraDrift(p.base, p.escritor).observar('v1').first;
    expect(r.detalle, 'Filtro de aire');
  });
}
