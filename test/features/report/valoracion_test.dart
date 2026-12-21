import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/report/domain/anuncios.dart';
import 'package:rodaje/features/report/domain/valoracion.dart';

void main() {
  final hoy = Fecha(2026, 12, 21);
  // Precios ficticios, en centésimas.
  Anuncio anuncio(String id, Fecha el, int pesos, {int? anio = 2022}) =>
      Anuncio(
        id: id,
        vistoEl: el,
        precio: pesos * 100,
        fuente: 'Feria ficticia',
        anio: anio,
      );

  test('dice por qué no cuenta cada anuncio, igual que el cálculo', () {
    final anuncios = [
      anuncio('futuro', hoy.masDias(1), 8000000),
      anuncio('viejo', hoy.masDias(-181), 8200000),
      anuncio('otro', hoy.masDias(-10), 6500000, anio: 2019),
      anuncio('sinAnio', hoy.masDias(-20), 8800000, anio: null),
      anuncio('a', hoy.masDias(-30), 8900000),
      anuncio('b', hoy.masDias(-180), 8400000),
    ];
    final v = valorar(
      anuncios: anuncios,
      ajustes: const [],
      hoy: hoy,
      anio: 2022,
    );
    expect(v.fuera, {
      'futuro': FueraDeRango.futuro,
      'viejo': FueraDeRango.vencido,
      'otro': FueraDeRango.otroAnio,
    });
    expect(v.rango.registros, ['sinAnio', 'a', 'b']);
    expect((v.vigentes, v.faltan), (3, 0));
    expect((v.rango.valor!.bajo, v.rango.valor!.alto), (840000000, 890000000));
  });

  test('con dos vigentes falta uno y no hay precio', () {
    final v = valorar(
      anuncios: [
        anuncio('a', hoy.masDias(-3), 8900000),
        anuncio('b', hoy.masDias(-5), 8400000),
      ],
      ajustes: const [Ajuste('Llanta trasera por cambiar', -5)],
      hoy: hoy,
    );
    expect(v.rango.hayCifra, isFalse);
    expect((v.vigentes, v.faltan), (2, 1));
  });

  test('los ajustes declarados van en su renglón', () {
    final v = valorar(
      anuncios: [
        for (final (i, p) in [8000000, 8500000, 9000000].indexed)
          anuncio('$i', hoy.masDias(-i), p),
      ],
      ajustes: const [Ajuste('Llanta trasera por cambiar', -5)],
      hoy: hoy,
    );
    final r = v.rango.valor!;
    expect(r.ajustes['Llanta trasera por cambiar'], (-40000000, -45000000));
    expect((r.bajoFinal, r.altoFinal), (760000000, 855000000));
  });
}
