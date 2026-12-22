import 'dart:convert';

/// El texto de un PDF generado sin comprimir, palabra por palabra.
///
/// El generador escribe cada palabra con su propio operador `TJ`, en Latin-1 y
/// escapando paréntesis y barras.
String textoDelPdf(List<int> pdf) {
  final crudo = latin1.decode(pdf);
  expectSinComprimir(crudo);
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

void expectSinComprimir(String crudo) {
  if (crudo.contains('/FlateDecode')) {
    throw StateError('El PDF está comprimido: no se puede leer su texto');
  }
}
