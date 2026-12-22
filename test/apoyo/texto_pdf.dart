import 'dart:convert';
import 'dart:io' show zlib;

/// El texto de un PDF, palabra por palabra. Si viene comprimido, se abren sus
/// flujos: así se revisa el mismo archivo que se comparte.
///
/// El generador escribe cada palabra con su propio operador `TJ`, en Latin-1 y
/// escapando paréntesis y barras.
String textoDelPdf(List<int> pdf) {
  final crudo = contenidoDelPdf(pdf);
  final literal = RegExp(r'\(((?:\\.|[^\\)])*)\)');
  return [
    for (final m in RegExp(
      r'\[((?:\((?:\\.|[^\\)])*\)|[^\]])*)\]\s*TJ|(\((?:\\.|[^\\)])*\))\s*Tj',
    ).allMatches(crudo))
      [
        for (final l in literal.allMatches(m[1] ?? m[2]!))
          l[1]!.replaceAllMapped(RegExp(r'\\(.)'), (e) => e[1]!),
      ].join(),
  ].join(' ');
}

/// El archivo en Latin-1 con cada flujo comprimido ya descomprimido.
String contenidoDelPdf(List<int> pdf) {
  final crudo = latin1.decode(pdf);
  return crudo
      .replaceAllMapped(
        RegExp(r'<<([^<>]*/FlateDecode[^<>]*)>>\s*stream\r?\n', dotAll: true),
        (m) {
          final largo = int.parse(
            RegExp(r'/Length (\d+)').firstMatch(m[1]!)![1]!,
          );
          final inicio = m.end;
          return '<<${m[1]}>>\nstream\n'
              '${latin1.decode(zlib.decode(pdf.sublist(inicio, inicio + largo)))}'
              '\u0000';
        },
      )
      .replaceAll(RegExp('\u0000[^]*?endstream'), '\nendstream');
}

void expectSinComprimir(String crudo) {
  if (crudo.contains('/FlateDecode')) {
    throw StateError('El PDF está comprimido: no se puede leer su texto');
  }
}
