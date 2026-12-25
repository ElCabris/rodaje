import 'package:motor/motor.dart';

/// Formato de Colombia: `$ 28.000`, `1,750`, `21 dic 2026`.
abstract final class Formato {
  static const _meses = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun', //
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];
  static const _mesesLargos = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', //
    'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  static String numero(num valor, {int decimales = 0}) {
    final partes = valor.abs().toStringAsFixed(decimales).split('.');
    final entero = partes.first.replaceAllMapped(
      RegExp(r'(?<=\d)(?=(\d{3})+$)'),
      (_) => '.',
    );
    final texto = decimales == 0 ? entero : '$entero,${partes.last}';
    final esCero = !RegExp('[1-9]').hasMatch(texto);
    return valor < 0 && !esCero ? '−$texto' : texto;
  }

  /// Hasta tres decimales, sin ceros de sobra. Para volver a poner en un campo
  /// lo que se guardó.
  static String exacto(num valor) =>
      numero(valor, decimales: 3).replaceFirst(RegExp(r',?0+$'), '');

  /// Importe en centésimas. Los pesos se muestran sin decimales.
  static String dinero(num centesimas) {
    final texto = numero(deCentesimas(centesimas).abs());
    return centesimas < 0 && texto != '0' ? '−\$ $texto' : '\$ $texto';
  }

  static String km(num metros, {int decimales = 0}) =>
      '${numero(metrosAKm(metros), decimales: decimales)} km';

  static String galones(int ml, {int decimales = 3}) =>
      '${numero(mlAGalones(ml), decimales: decimales)} gal';

  static String volumen(int ml, UnidadVolumen unidad) => switch (unidad) {
    UnidadVolumen.galon => galones(ml),
    UnidadVolumen.litro => '${numero(ml / unidad.ml, decimales: 2)} L',
  };

  /// `marzo 2026`
  static String mes(Fecha f) => '${_mesesLargos[f.mes - 1]} ${f.anio}';

  static String fecha(Fecha f) => '${f.dia} ${_meses[f.mes - 1]} ${f.anio}';
}

/// Un número escrito por el usuario.
///
/// [ambiguo] avisa de que `1.750` pudo ser 1,75 o 1750: la pantalla muestra lo
/// que se entendió para que se pueda corregir.
typedef NumeroLeido = ({double valor, bool ambiguo});

final _numero = RegExp(r'^\d+(?:[.,]\d+)*[.,]?$');
final _unSeparador = RegExp(r'^(\d+)([.,])(\d+)$');

/// Lee una cantidad con decimales, como galones o litros.
NumeroLeido? leerCantidad(String texto) => _leer(texto, sonMiles: false);

/// Lee un número en el que lo normal son los miles, como pesos o kilómetros:
/// `28.000` son veintiocho mil.
NumeroLeido? leerGrande(String texto) => _leer(texto, sonMiles: true);

NumeroLeido? _leer(String texto, {required bool sonMiles}) {
  final limpio = texto.replaceAll(RegExp(r'[\s$]'), '');
  if (!_numero.hasMatch(limpio)) return null;
  final t = limpio.replaceAll(RegExp(r'[.,]$'), '');

  final puntos = '.'.allMatches(t).length, comas = ','.allMatches(t).length;
  if (puntos + comas == 0) return (valor: double.parse(t), ambiguo: false);

  if (puntos + comas == 1) {
    final m = _unSeparador.firstMatch(t)!;
    final pareceMiles =
        m[3]!.length == 3 && m[1]!.length <= 3 && !m[1]!.startsWith('0');
    // En Colombia la coma es decimal; solo el punto se presta a confusión.
    final esPunto = m[2] == '.';
    if (pareceMiles && esPunto && sonMiles) {
      return (valor: double.parse('${m[1]}${m[3]}'), ambiguo: false);
    }
    return (
      valor: double.parse('${m[1]}.${m[3]}'),
      ambiguo: pareceMiles && (esPunto || sonMiles),
    );
  }

  // Con varios separadores, el último es decimal solo si es distinto del resto.
  if (puntos > 0 && comas > 0) {
    final i = t.lastIndexOf(RegExp('[.,]'));
    if (t[i].allMatches(t).length > 1) return null;
    final miles = t.substring(0, i).split(RegExp('[.,]'));
    if (!_gruposDeMiles(miles)) return null;
    return (
      valor: double.parse('${miles.join()}.${t.substring(i + 1)}'),
      ambiguo: false,
    );
  }
  final miles = t.split(RegExp('[.,]'));
  if (!_gruposDeMiles(miles)) return null;
  return (valor: double.parse(miles.join()), ambiguo: false);
}

bool _gruposDeMiles(List<String> g) =>
    g.first.length <= 3 && g.skip(1).every((x) => x.length == 3);
