import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/features/garage/domain/moto.dart';
import 'package:rodaje/features/tips/domain/consejos.dart';

void main() {
  Moto moto({
    Transmision? transmision,
    Alimentacion? alimentacion,
    Set<Uso> usos = const {},
  }) => Moto(
    id: 'v1',
    apodo: 'Prueba',
    marca: 'Ficticia',
    modelo: 'Uno',
    transmision: transmision,
    alimentacion: alimentacion,
    usos: usos,
  );
  List<String> ids(ConsejosDeMoto r) => [
    for (final c in r.consejos) c.consejo.id,
  ];

  test('sin ficha ni uso, solo lo general, y dice qué falta', () {
    final r = consejosPara(moto());
    expect(ids(r), ['presion', 'rueda_libre', 'filtro_aire', 'llenado']);
    expect(r.falta, FaltaParaConsejos.values.toSet());
    expect(r.consejos.every((c) => c.esGeneral), isTrue);
  });

  test('la transmisión y el uso eligen, y se sabe por qué', () {
    final r = consejosPara(
      moto(
        transmision: Transmision.cadena,
        alimentacion: Alimentacion.inyeccion,
        usos: {Uso.lluvia, Uso.ciudad},
      ),
    );
    expect(ids(r), [
      'cadena_lubricar',
      'cadena_holgura',
      'cadena_barro',
      'lluvia',
      'ciudad_embrague',
      'presion',
      'rueda_libre',
      'filtro_aire',
      'llenado',
    ]);
    final barro = r.consejos.firstWhere((c) => c.consejo.id == 'cadena_barro');
    expect(barro.transmision, Transmision.cadena);
    expect(barro.usos, {Uso.lluvia});
    expect(r.falta, isEmpty);
  });

  test('una automática no recibe los de cadena ni embrague', () {
    final r = consejosPara(
      moto(
        transmision: Transmision.automatica,
        alimentacion: Alimentacion.carburador,
        usos: {Uso.ciudad, Uso.pocoUso},
      ),
    );
    expect(ids(r), [
      'variador',
      'carburador_quieta',
      'bateria_quieta',
      'presion',
      'rueda_libre',
      'filtro_aire',
      'llenado',
    ]);
  });

  test('una eléctrica no recibe los del motor de combustión', () {
    final r = consejosPara(
      moto(
        transmision: Transmision.correa,
        alimentacion: Alimentacion.electrica,
      ),
    );
    expect(ids(r), ['correa', 'presion', 'rueda_libre']);
  });

  test('cada acción con consejo apunta a uno del catálogo', () {
    for (final id in consejoDeAccion.values) {
      expect(consejoPorId(id), isNotNull, reason: id);
    }
    expect({for (final c in catalogo) c.id}, hasLength(catalogo.length));
  });
}
