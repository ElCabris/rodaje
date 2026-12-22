import 'dart:convert';
import 'dart:typed_data';

import '../../features/report/domain/csv.dart';

/// Un archivo que no se puede leer como CSV.
class CsvIlegible implements Exception {
  const CsvIlegible(this.motivo);
  final MotivoCsvIlegible motivo;
  @override
  String toString() => 'CSV ilegible: ${motivo.name}';
}

enum MotivoCsvIlegible { vacio, comillasSinCerrar, muyGrande }

/// Más que esto no es un historial de motos: se rechaza antes de partirlo.
const maximoBytesCsv = 8 * 1024 * 1024;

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

/// Separa un CSV en filas y celdas, encabezado incluido, tal como venga: de
/// Rodaje o de una hoja de cálculo.
///
/// - Acepta UTF-8, con BOM o sin él. Si no es UTF-8 válido, lo lee como
///   Windows-1252, que es lo que guarda Excel en español.
/// - El separador es el que más aparece en la primera línea entre coma, punto
///   y coma y tabulador. Excel en Colombia guarda con punto y coma.
/// - Comillas como en RFC 4180, con saltos de línea por dentro.
/// - Omite las líneas vacías.
List<List<String>> leerCsv(Uint8List bytes) {
  if (bytes.length > maximoBytesCsv) {
    throw const CsvIlegible(MotivoCsvIlegible.muyGrande);
  }
  var texto = _decodificar(bytes);
  if (texto.startsWith('\u{FEFF}')) texto = texto.substring(1);
  if (texto.trim().isEmpty) throw const CsvIlegible(MotivoCsvIlegible.vacio);
  final separador = _separador(texto);

  final filas = <List<String>>[];
  var fila = <String>[];
  final celda = StringBuffer();
  var entreComillas = false;
  void cerrarCelda() {
    fila.add(celda.toString());
    celda.clear();
  }

  void cerrarFila() {
    cerrarCelda();
    if (fila.any((c) => c.trim().isNotEmpty)) filas.add(fila);
    fila = <String>[];
  }

  for (var i = 0; i < texto.length; i++) {
    final c = texto[i];
    if (entreComillas) {
      if (c != '"') {
        celda.write(c);
      } else if (i + 1 < texto.length && texto[i + 1] == '"') {
        celda.write('"');
        i++;
      } else {
        entreComillas = false;
      }
    } else if (c == '"') {
      entreComillas = true;
    } else if (c == separador) {
      cerrarCelda();
    } else if (c == '\r' || c == '\n') {
      if (c == '\r' && i + 1 < texto.length && texto[i + 1] == '\n') i++;
      cerrarFila();
    } else {
      celda.write(c);
    }
  }
  if (entreComillas) {
    throw const CsvIlegible(MotivoCsvIlegible.comillasSinCerrar);
  }
  cerrarFila();
  if (filas.isEmpty) throw const CsvIlegible(MotivoCsvIlegible.vacio);
  return filas;
}

String _decodificar(Uint8List bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return _windows1252(bytes);
  }
}

/// Latin-1 salvo los 32 códigos de 0x80 a 0x9F, donde Windows pone comillas
/// tipográficas, guiones y el euro.
String _windows1252(Uint8List bytes) {
  const altos =
      '\u20AC\u0081\u201A\u0192\u201E\u2026\u2020\u2021\u02C6\u2030\u0160'
      '\u2039\u0152\u008D\u017D\u008F\u0090\u2018\u2019\u201C\u201D\u2022'
      '\u2013\u2014\u02DC\u2122\u0161\u203A\u0153\u009D\u017E\u0178';
  return String.fromCharCodes([
    for (final b in bytes)
      if (b >= 0x80 && b <= 0x9F) altos.codeUnitAt(b - 0x80) else b,
  ]);
}

/// El que más se repite fuera de comillas en la primera línea; coma si empatan.
String _separador(String texto) {
  final cuentas = {',': 0, ';': 0, '\t': 0};
  var entreComillas = false;
  for (var i = 0; i < texto.length; i++) {
    final c = texto[i];
    if (c == '"') entreComillas = !entreComillas;
    if (!entreComillas && (c == '\n' || c == '\r')) break;
    if (!entreComillas && cuentas.containsKey(c)) cuentas[c] = cuentas[c]! + 1;
  }
  return cuentas.entries.reduce((a, b) => b.value > a.value ? b : a).key;
}
