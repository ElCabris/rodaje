import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/features/garage/domain/moto.dart';
import 'package:rodaje/features/maintenance/data/taller_drift.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/maintenance/domain/trabajos_de_moto.dart';

import '../../apoyo/base_de_prueba.dart';

void main() {
  late BaseDePrueba p;
  late TallerDrift taller;
  late List<Procedimiento> todos;

  setUp(() async {
    p = await BaseDePrueba.abrir();
    await p.conMoto();
    taller = TallerDrift(p.base, p.escritor);
    todos = await taller.observarProcedimientos().first;
  });

  Moto moto([Transmision? transmision, Alimentacion? alimentacion]) => Moto(
    id: 'v1',
    apodo: 'Prueba',
    marca: 'Ficticia',
    modelo: 'Uno',
    transmision: transmision,
    alimentacion: alimentacion,
  );

  Set<String> ocultos(Moto m) => {
    for (final x in trabajosDe(m, todos).ocultos) x.codigo!,
  };

  test('sin saber cómo es la moto se ofrece todo', () {
    expect(ocultos(moto()), isEmpty);
    expect(ocultos(moto(Transmision.otra)), {
      'chain',
      'chain_kit',
      'drive_belt',
      'gear_oil',
    });
  });

  test('cada transmisión y alimentación oculta lo que no lleva', () {
    expect(ocultos(moto(Transmision.cadena, Alimentacion.inyeccion)), {
      'carburetor',
      'drive_belt',
      'gear_oil',
    });
    expect(ocultos(moto(Transmision.automatica, Alimentacion.carburador)), {
      'chain',
      'chain_kit',
      'clutch',
    });
    expect(ocultos(moto(Transmision.correa)), {
      'chain',
      'chain_kit',
      'gear_oil',
    });
    expect(ocultos(moto(Transmision.cardan)), {
      'chain',
      'chain_kit',
      'drive_belt',
    });
    expect(ocultos(moto(null, Alimentacion.electrica)), {
      'air_filter',
      'carburetor',
      'clutch',
      'engine_oil',
      'fuel_filter',
      'oil_filter',
      'spark_plug',
      'valves',
    });
  });

  test('lo que se hizo o tiene un plan no se oculta por la ficha', () {
    const cadena = 'sistema.chain.lubricate';
    final t = trabajosDe(moto(Transmision.automatica), todos, usados: {cadena});
    expect(t.motivo(cadena), isNull);
    expect(t.motivo('sistema.chain.adjust'), MotivoOculto.noLoLleva);
  });

  test('manda lo que decidió el usuario, y se puede deshacer', () async {
    const embrague = 'sistema.clutch.adjust', cadena = 'sistema.chain.adjust';
    Future<TrabajosDeMoto> trabajos() async => trabajosDe(
      moto(Transmision.automatica),
      todos,
      decisiones: await taller.observarDecisiones('v1').first,
      usados: {'sistema.valves.adjust'},
    );
    await taller.decidir('v1', embrague, mostrar: true);
    await taller.decidir('v1', 'sistema.valves.adjust', mostrar: false);
    var t = await trabajos();
    expect(t.motivo(embrague), isNull);
    expect(t.motivo('sistema.valves.adjust'), MotivoOculto.elegido);
    expect(t.motivo(cadena), MotivoOculto.noLoLleva);
    expect(t.visibles.length + t.ocultos.length, todos.length);

    await taller.decidir('v1', embrague, mostrar: null);
    t = await trabajos();
    expect(t.motivo(embrague), MotivoOculto.noLoLleva);
    expect(await taller.observarDecisiones('otra').first, isEmpty);
  });
}
