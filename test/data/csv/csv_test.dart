import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/data/csv/csv.dart';
import 'package:rodaje/features/report/domain/csv.dart';

/// Sin los tres bytes del BOM, que se comprueban aparte.
String _texto(List<List<Object?>> filas, {List<String> enc = const ['A']}) =>
    utf8.decode(escribirCsv(enc, filas).sublist(3));

void main() {
  test('desactiva lo que una hoja de cálculo tomaría por fórmula', () {
    for (final peligroso in [
      '=SUMA(A1:A9)',
      '+57 300 000 0000',
      '-2+3',
      '@SUMA(1)',
      '\t=1',
      '\r=1',
    ]) {
      expect(neutralizar(peligroso), "'$peligroso", reason: peligroso);
    }
    for (final normal in ['Cambio de aceite', '2026-03-01', ' =1', "'ya"]) {
      expect(neutralizar(normal), normal);
    }
  });

  test('las cifras de la app no se neutralizan: un reembolso sigue siendo '
      'número', () {
    expect(
      _texto([
        [const Cifra('-50000'), '-50000'],
      ]),
      "A\r\n-50000,'-50000\r\n",
    );
  });

  test('comillas solo cuando hacen falta, y dobladas por dentro', () {
    expect(
      _texto([
        ['a,b', 'dice "hola"', 'dos\nlíneas', 'simple'],
      ]),
      'A\r\n"a,b","dice ""hola""","dos\nlíneas",simple\r\n',
    );
    // Neutralizar va antes que las comillas: el apóstrofo queda dentro.
    expect(
      _texto([
        ['=HIPERVINCULO("http://ficticio.invalid";"clic")'],
      ]),
      'A\r\n"\'=HIPERVINCULO(""http://ficticio.invalid"";""clic"")"\r\n',
    );
  });

  test('UTF-8 con BOM, CRLF y celdas vacías', () {
    final bytes = escribirCsv(
      ['Fecha', 'Título'],
      [
        [const Cifra('2026-03-01'), null],
      ],
    );
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    expect(utf8.decode(bytes.sublist(3)), 'Fecha,Título\r\n2026-03-01,\r\n');
  });

  test('un valor sin traducir es un error, no una celda vacía', () {
    expect(
      () => escribirCsv(
        ['A'],
        [
          [true],
        ],
      ),
      throwsArgumentError,
    );
  });

  test('cifras con punto decimal y sin ceros de más', () {
    expect(
      [
        Cifra.de(8900000, 2),
        Cifra.de(1.19987, 3),
        Cifra.de(0.5, 2),
        Cifra.de(-0.0001, 2),
      ].map((c) => c.texto),
      ['8900000', '1.2', '0.5', '0'],
    );
  });
}
