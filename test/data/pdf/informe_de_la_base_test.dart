@Timeout(Duration(seconds: 60))
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/maintenance/domain/falla.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/report/domain/informe.dart';

import '../../apoyo/informe_de_prueba.dart';

// Datos ficticios. Todo se guarda en la base y se lee en el PDF: nada se arma
// a mano en el modelo del informe.
void main() {
  late InformeDePrueba i;
  setUp(() async => i = await InformeDePrueba.abrir());

  const limpiarFiltro = Trabajo('sistema.air_filter.clean');

  test('100 mantenimientos: están todos y en pocas páginas', () async {
    for (var n = 0; n < 100; n++) {
      await i.mantenimiento(
        BorradorIntervencion(
          fecha: Fecha(2026, 3, 1).masDias(n),
          trabajos: const [limpiarFiltro],
        ),
      );
    }
    final s = await i.pdf();
    expect('Filtro de aire'.allMatches(s), hasLength(100));
    expect(s, contains('Mantenimientos anotados 100'));
    final paginas = int.parse(RegExp(r'Página 1 de (\d+)').firstMatch(s)![1]!);
    expect(paginas, lessThanOrEqualTo(6));
  });

  group('un texto de 5.000 caracteres', () {
    // Palabras numeradas: si falta una, o cambia de sitio, se nota.
    String largo(String letra) {
      final s = StringBuffer();
      for (var n = 1; s.length < 5000; n++) {
        s.write('$letra${'$n'.padLeft(4, '0')} ');
      }
      return '$s'.trim();
    }

    List<String> palabras(String s, String letra) => [
      for (final m in RegExp('$letra\\d{4}').allMatches(s)) m[0]!,
    ];

    test('en la nota, la descripción y el síntoma sale entero', () async {
      await i.mantenimiento(
        BorradorIntervencion(
          fecha: Fecha(2026, 4, 2),
          descripcion: largo('d'),
          nota: largo('n'),
        ),
      );
      await i.falla(
        BorradorFalla(fecha: Fecha(2026, 7, 1), sintoma: largo('s')),
      );
      final s = await i.pdf(const SeleccionInforme(conNotas: true));
      for (final letra in ['d', 'n', 's']) {
        expect(largo(letra).length, greaterThanOrEqualTo(4999));
        expect(palabras(s, letra), largo(letra).split(' '), reason: letra);
      }
    });

    test('empiece donde empiece en la página', () async {
      for (var n = 0; n < 45; n++) {
        await i.mantenimiento(
          BorradorIntervencion(
            fecha: Fecha(2026, 4, 1).masDias(n),
            trabajos: const [limpiarFiltro],
          ),
        );
        // Uno largo cada cierto número de renglones, para que el corte caiga
        // a distintas alturas.
        if (n % 9 == 0) {
          final letra = 'abcde'[n ~/ 9];
          await i.mantenimiento(
            BorradorIntervencion(
              fecha: Fecha(2026, 4, 1).masDias(n),
              descripcion: largo(letra),
            ),
          );
        }
      }
      final s = await i.pdf();
      for (final letra in 'abcde'.split('')) {
        expect(palabras(s, letra), largo(letra).split(' '), reason: letra);
      }
    });

    test('con muchos renglones cortos o una sola palabra', () async {
      await i.mantenimiento(
        BorradorIntervencion(
          fecha: Fecha(2026, 4, 2),
          descripcion: [for (var n = 0; n < 900; n++) 'r$n'].join('\n'),
          nota: 'W' * 5000,
        ),
      );
      final s = await i.pdf(const SeleccionInforme(conNotas: true));
      expect(RegExp(r'\br\d+\b').allMatches(s), hasLength(900));
      expect('W'.allMatches(s), hasLength(5000));
    });
  });
}
