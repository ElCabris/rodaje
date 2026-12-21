import 'package:motor/motor.dart';
import 'package:test/test.dart';

void main() {
  group('unidades', () {
    test('tres decimales de galón sobreviven al guardar en mililitros', () {
      for (var i = 1; i <= 10000; i++) {
        final recuperado = mlAGalones(galonesAMl(i / 1000));
        expect(recuperado.toStringAsFixed(3), (i / 1000).toStringAsFixed(3));
      }
    });

    test('la división baja hacia menos infinito', () {
      expect(divisionPiso(7, 2), 3);
      expect(divisionPiso(-7, 2), -4);
      expect(divisionPiso(-8, 2), -4);
      expect(divisionPiso(7, -2), -4);
    });
  });

  group('Fecha', () {
    test('rechaza fechas inexistentes y formatos ajenos', () {
      for (final mala in [
        '2026-02-30',
        '2026-13-01',
        '2026-2-3',
        '21/12/2026',
        '',
      ]) {
        expect(() => Fecha.leer(mala), throwsFormatException, reason: mala);
      }
      expect(Fecha.leer('2024-02-29').toString(), '2024-02-29');
    });

    test('suma días cruzando meses y años', () {
      expect(Fecha(2026, 12, 31).masDias(1), Fecha(2027, 1, 1));
      expect(Fecha(2026, 3, 1).masDias(-1), Fecha(2026, 2, 28));
    });

    test('cuenta días con signo', () {
      expect(Fecha(2026, 3, 15).diasHasta(Fecha(2027, 3, 15)), 365);
      expect(Fecha(2026, 9, 5).diasHasta(Fecha(2026, 9, 1)), -4);
    });

    test('un registro de las 23:50 pertenece a ese día', () {
      expect(
        Fecha.deInstante(DateTime(2026, 12, 31, 23, 50)),
        Fecha(2026, 12, 31),
      );
    });
  });

  test('Periodo es semiabierto y no admite duración nula', () {
    final marzo = Periodo.mes(2026, 3);
    expect(marzo.contiene(Fecha(2026, 3, 31)), isTrue);
    expect(marzo.contiene(Fecha(2026, 4, 1)), isFalse);
    expect(marzo.dias, 31);
    expect(() => Periodo(marzo.desde, marzo.desde), throwsArgumentError);
  });

  test('un resultado sin cifra siempre explica el motivo', () {
    const r = Resultado<double>.sinCifra(Motivo.sinDatos);
    expect(r.hayCifra, isFalse);
    expect(r.calidad, Calidad.invalida);
    expect(r.motivo, Motivo.sinDatos);
  });
}
