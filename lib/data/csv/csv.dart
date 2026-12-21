import 'dart:convert';
import 'dart:typed_data';

import '../../features/report/domain/csv.dart';

/// Una hoja de cálculo toma como fórmula una celda que empieza así. Además de
/// `=`, `+`, `-` y `@`, el tabulador y el retorno sirven para esconderla.
final _formula = RegExp('^[=+\\-@\t\r]');

/// Un texto del usuario, desactivado si una hoja de cálculo lo tomaría como
/// fórmula: el apóstrofo lo deja como texto.
String neutralizar(String texto) =>
    _formula.hasMatch(texto) ? "'$texto" : texto;

String _comillas(String celda) => celda.contains(RegExp('[",\r\n]'))
    ? '"${celda.replaceAll('"', '""')}"'
    : celda;

/// RFC 4180, con coma y fin de línea CRLF. En UTF-8 con BOM, para que Excel
/// no confunda las tildes. Los textos se neutralizan; las [Cifra], no.
Uint8List escribirCsv(List<String> encabezados, List<List<Object?>> filas) {
  String celda(Object? c) => switch (c) {
    null => '',
    Cifra(:final texto) => texto,
    final String texto => _comillas(neutralizar(texto)),
    _ => throw ArgumentError('Celda sin traducir: ${c.runtimeType}'),
  };
  final texto = StringBuffer('\u{FEFF}');
  for (final fila in [
    [for (final e in encabezados) _comillas(neutralizar(e))],
    for (final f in filas) [for (final c in f) celda(c)],
  ]) {
    texto
      ..write(fila.join(','))
      ..write('\r\n');
  }
  return utf8.encode(texto.toString());
}
