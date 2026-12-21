import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/core/hlc.dart';

void main() {
  var ahora = DateTime.fromMillisecondsSinceEpoch(1000);
  RelojHlc reloj([Hlc? ultimo]) =>
      RelojHlc('tel', ahora: () => ahora, ultimo: ultimo);

  setUp(() => ahora = DateTime.fromMillisecondsSinceEpoch(1000));

  test('crece aunque la hora se detenga o retroceda', () {
    final r = reloj();
    final a = r.siguiente(), b = r.siguiente();
    ahora = DateTime.fromMillisecondsSinceEpoch(10);
    final c = r.siguiente();
    expect([a, b, c], [a, b, c]..sort());
    expect({a, b, c}, hasLength(3));
  });

  test('retoma desde la última versión guardada', () {
    const guardada = Hlc(5000, 7, 'tel');
    expect(reloj(guardada).siguiente().compareTo(guardada), greaterThan(0));
  });

  test('supera lo recibido de otro dispositivo adelantado', () {
    final r = reloj();
    const ajena = Hlc(999999, 3, 'otro');
    r.recibir(ajena);
    expect(r.siguiente().compareTo(ajena), greaterThan(0));
  });

  test('el orden del texto coincide con el del reloj', () {
    final versiones = [
      const Hlc(9, 0, 'z'),
      const Hlc(10, 0, 'a'),
      const Hlc(10, 9, 'a'),
      const Hlc(10, 16, 'a'),
      const Hlc(10, 16, 'b'),
    ];
    final textos = [for (final v in versiones) '$v'];
    expect([...textos]..sort(), textos);
  });

  test('al agotar el contador avanza un milisegundo', () {
    final r = reloj(const Hlc(1000, Hlc.contadorMaximo, 'tel'));
    expect(r.siguiente(), const Hlc(1001, 0, 'tel'));
  });

  test('ida y vuelta con un UUID como dispositivo', () {
    const v = Hlc(1, 2, '0197-aa-bb');
    expect(Hlc.leer('$v'), v);
    expect(() => Hlc.leer('basura'), throwsFormatException);
  });
}
