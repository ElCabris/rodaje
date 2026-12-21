import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/core/fotos.dart';
import 'package:rodaje/data/db/integridad.dart';
import 'package:rodaje/features/garage/data/motos_drift.dart';
import 'package:rodaje/features/maintenance/data/fallas_drift.dart';
import 'package:rodaje/features/maintenance/data/taller_drift.dart';
import 'package:rodaje/features/maintenance/domain/falla.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/maintenance/domain/revisar_intervencion.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';

import '../../apoyo/base_de_prueba.dart';

void main() {
  late BaseDePrueba p;
  late FallasDrift fallas;
  late TallerDrift taller;
  late BitacoraDrift bitacora;
  final hoy = Fecha(2026, 12, 21);

  setUp(() async {
    p = await BaseDePrueba.abrir();
    addTearDown(() => comprobarIntegridad(p.base));
    await p.conMoto();
    fallas = FallasDrift(p.base, p.escritor);
    taller = TallerDrift(p.base, p.escritor);
    bitacora = BitacoraDrift(p.base, p.escritor);
  });

  Future<List<Registro>> linea() => bitacora.observar('v1').first;
  Future<List<Tablero>> tableros() =>
      MotosDrift(p.base, p.escritor).observarTableros('v1').first;
  Future<RevisionFalla> revisar(BorradorFalla b, {String? editando}) async =>
      revisarFalla(
        b,
        hoy: hoy,
        linea: await linea(),
        tableros: await tableros(),
        actual: editando == null
            ? null
            : (
                registro: (await linea()).firstWhere((r) => r.id == editando),
                datos: await fallas.leer(editando),
              ),
      );
  Future<Falla> unica() async => (await fallas.observar('v1').first).single;

  final seApaga = BorradorFalla(
    fecha: Fecha(2026, 4, 2),
    sintoma: ' Se apaga en ralentí ',
    gravedad: GravedadFalla.detiene,
    parte: ParteDeMoto.motor,
    lecturaM: kmAMetros(10500),
    fotos: [Foto(sha256: 'a' * 64, mime: 'image/jpeg', bytes: 10)],
  );
  Future<String> guardar() async =>
      fallas.guardar('v1', seApaga, await revisar(seApaga));

  Future<String> reparar({String? arregla}) async {
    final b = BorradorIntervencion(
      fecha: Fecha(2026, 4, 5),
      tipo: TipoIntervencion.correctivo,
      trabajos: const [Trabajo('sistema.spark_plug.replace')],
    );
    return taller.guardar(
      'v1',
      b,
      revisarIntervencion(
        b,
        hoy: hoy,
        linea: await linea(),
        tableros: await tableros(),
      ),
      arregla: arregla,
    );
  }

  test('una falla queda pendiente, con su odómetro y su foto', () async {
    final id = await guardar();
    final f = await unica();
    expect((f.id, f.sintoma, f.pendiente), (id, 'Se apaga en ralentí', true));
    expect((f.gravedad, f.parte), (GravedadFalla.detiene, ParteDeMoto.motor));
    final r = (await linea()).single;
    expect((r.tipo, r.detalle), (TipoRegistro.falla, 'Se apaga en ralentí'));
    expect((r.totalM, r.importe), (kmAMetros(10500), null));
    expect(await bitacora.fotos(id), hasLength(1));
  });

  test('sin decir qué pasa o con una fecha futura no se guarda', () async {
    final vacia = BorradorFalla(fecha: Fecha(2026, 4, 2), sintoma: ' ');
    final revision = await revisar(vacia);
    expect(revision.faltaSintoma, isTrue);
    expect(() => fallas.guardar('v1', vacia, revision), throwsArgumentError);
    final futura = BorradorFalla(fecha: Fecha(2027, 1, 1), sintoma: 'x');
    expect((await revisar(futura)).sePuedeGuardar, isFalse);
  });

  test('la reparación la resuelve; borrarla la deja pendiente', () async {
    final id = await guardar();
    final arreglo = await reparar(arregla: id);
    expect((await unica()).reparacionId, arreglo);
    await bitacora.borrar(arreglo);
    expect((await unica()).pendiente, isTrue);
    await bitacora.restaurar(arreglo);
    expect((await unica()).pendiente, isFalse);
  });

  test('se puede enlazar después, y deshacerlo', () async {
    final id = await guardar(), arreglo = await reparar();
    expect((await unica()).pendiente, isTrue);
    final deshacer = await fallas.resolver(id, reparacionId: arreglo);
    expect((await unica()).reparacionId, arreglo);
    await deshacer();
    expect((await unica()).pendiente, isTrue);
  });

  test('solo la arregla un mantenimiento de la misma moto', () async {
    final id = await guardar();
    await expectLater(
      fallas.resolver(id, reparacionId: id),
      throwsArgumentError,
    );
    await expectLater(
      fallas.resolver(id, reparacionId: 'no-existe'),
      throwsArgumentError,
    );
  });

  test('corregirla conserva su reparación y se puede deshacer', () async {
    final id = await guardar();
    await reparar(arregla: id);
    final b = BorradorFalla(
      fecha: seApaga.fecha,
      sintoma: 'Se apaga en frío',
      gravedad: GravedadFalla.leve,
      lecturaM: seApaga.lecturaM,
    );
    final deshacer = await fallas.editar(id, b, await revisar(b, editando: id));
    final f = await unica();
    expect((f.sintoma, f.parte), ('Se apaga en frío', null));
    expect(f.pendiente, isFalse);
    expect(await bitacora.fotos(id), isEmpty);
    await deshacer();
    expect((await unica()).sintoma, 'Se apaga en ralentí');
    expect(await bitacora.fotos(id), hasLength(1));
  });
}
