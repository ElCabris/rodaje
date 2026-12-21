/// Fecha civil, sin hora ni zona horaria.
///
/// Se apoya en UTC para que un cambio de horario nunca sume o reste un día.
final class Fecha implements Comparable<Fecha> {
  Fecha(int anio, int mes, int dia) : _utc = DateTime.utc(anio, mes, dia) {
    if (_utc.year != anio || _utc.month != mes || _utc.day != dia) {
      throw FormatException('Fecha inexistente: $anio-$mes-$dia');
    }
  }

  Fecha._(this._utc);

  /// Lee `AAAA-MM-DD`. Rechaza fechas inexistentes, como el 30 de febrero.
  factory Fecha.leer(String texto) {
    final m = _iso.firstMatch(texto);
    if (m == null) throw FormatException('Se esperaba AAAA-MM-DD', texto);
    return Fecha(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  }

  /// Fecha local de un instante, tal como la ve el usuario en su reloj.
  factory Fecha.deInstante(DateTime t) => Fecha(t.year, t.month, t.day);

  static final _iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final DateTime _utc;

  int get anio => _utc.year;
  int get mes => _utc.month;
  int get dia => _utc.day;

  Fecha get inicioDeMes => Fecha(anio, mes, 1);

  Fecha masDias(int n) => Fecha._(DateTime.utc(anio, mes, dia + n));

  /// Suma meses de calendario y recorta al último día: 31 ago + 6 = 28 feb.
  Fecha masMeses(int n) {
    final primero = DateTime.utc(anio, mes + n, 1);
    final ultimoDia = DateTime.utc(primero.year, primero.month + 1, 0).day;
    return Fecha(
      primero.year,
      primero.month,
      dia < ultimoDia ? dia : ultimoDia,
    );
  }

  /// Días desde esta fecha hasta [otra]; negativo si [otra] es anterior.
  int diasHasta(Fecha otra) => otra._utc.difference(_utc).inDays;

  bool operator <(Fecha o) => compareTo(o) < 0;
  bool operator <=(Fecha o) => compareTo(o) <= 0;
  bool operator >(Fecha o) => compareTo(o) > 0;
  bool operator >=(Fecha o) => compareTo(o) >= 0;

  @override
  int compareTo(Fecha otra) => _utc.compareTo(otra._utc);

  @override
  bool operator ==(Object other) => other is Fecha && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => _utc.toIso8601String().substring(0, 10);
}

/// Intervalo semiabierto `[desde, hasta)`.
final class Periodo {
  Periodo(this.desde, this.hasta) {
    if (hasta <= desde) {
      throw ArgumentError('El periodo debe terminar después de empezar');
    }
  }

  factory Periodo.mes(int anio, int mes) {
    final inicio = Fecha(anio, mes, 1);
    return Periodo(inicio, inicio.masMeses(1));
  }

  final Fecha desde;
  final Fecha hasta;

  int get dias => desde.diasHasta(hasta);
  bool contiene(Fecha f) => f >= desde && f < hasta;

  @override
  bool operator ==(Object other) =>
      other is Periodo && other.desde == desde && other.hasta == hasta;

  @override
  int get hashCode => Object.hash(desde, hasta);

  @override
  String toString() => '[$desde, $hasta)';
}
