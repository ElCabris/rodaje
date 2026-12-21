/// Reloj lógico híbrido: ordena los cambios de varios dispositivos aunque
/// alguno tenga la hora mal puesta.
final class Hlc implements Comparable<Hlc> {
  const Hlc(this.milisegundos, this.contador, this.dispositivo);

  factory Hlc.leer(String texto) {
    final m = _formato.firstMatch(texto);
    if (m == null) throw FormatException('Versión ilegible', texto);
    return Hlc(int.parse(m[1]!), int.parse(m[2]!, radix: 16), m[3]!);
  }

  static final _formato = RegExp(r'^(\d{15})-([0-9a-f]{4})-(.+)$');
  static const contadorMaximo = 0xFFFF;

  final int milisegundos;
  final int contador;

  /// Desempata cambios simultáneos de forma igual en todos los dispositivos.
  final String dispositivo;

  /// Ancho fijo: el orden del texto es el del reloj, y SQLite puede comparar.
  @override
  String toString() =>
      '${milisegundos.toString().padLeft(15, '0')}-'
      '${contador.toRadixString(16).padLeft(4, '0')}-$dispositivo';

  @override
  int compareTo(Hlc otro) => toString().compareTo(otro.toString());

  @override
  bool operator ==(Object other) =>
      other is Hlc && other.toString() == toString();

  @override
  int get hashCode => toString().hashCode;
}

final class RelojHlc {
  RelojHlc(this.dispositivo, {DateTime Function()? ahora, Hlc? ultimo})
    : _ahora = ahora ?? DateTime.now,
      _ms = ultimo?.milisegundos ?? 0,
      _contador = ultimo?.contador ?? 0;

  final String dispositivo;
  final DateTime Function() _ahora;
  int _ms;
  int _contador;

  /// Siempre posterior a todo lo emitido o recibido, aunque el reloj del
  /// teléfono retroceda.
  Hlc siguiente() {
    final fisico = _ahora().millisecondsSinceEpoch;
    if (fisico > _ms) {
      _ms = fisico;
      _contador = 0;
    } else if (_contador < Hlc.contadorMaximo) {
      _contador++;
    } else {
      _ms++;
      _contador = 0;
    }
    return Hlc(_ms, _contador, dispositivo);
  }

  /// Incorpora una versión ajena, para que lo que se escriba después la supere.
  void recibir(Hlc ajeno) {
    if (ajeno.milisegundos > _ms) {
      _ms = ajeno.milisegundos;
      _contador = ajeno.contador;
    } else if (ajeno.milisegundos == _ms && ajeno.contador > _contador) {
      _contador = ajeno.contador;
    }
  }
}
