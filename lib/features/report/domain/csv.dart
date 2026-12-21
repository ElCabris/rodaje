import 'package:motor/motor.dart';

import '../../expenses/domain/gasto.dart' show CategoriaGasto;
import '../../fuel/domain/tanqueada.dart';
import '../../timeline/domain/registro.dart';

enum ConjuntoCsv { historial, gastos, tanqueadas }

enum ColumnaCsv {
  fecha,
  tipo,
  odometro,
  distanciaTotal,
  titulo,
  detalle,
  importe,
  categoria,
  grupo,
  recurrente,
  llena,
  litros,
  galones,
  precioUnitario,
  unidadPrecio,
  total,
  nivelDespues,
  faltoAnterior,
  nota,
  estacion,
}

/// Una cifra que escribe la app, con punto decimal y sin separador de miles.
/// No se neutraliza: no viene del usuario, y un reembolso negativo debe seguir
/// siendo un número en la hoja de cálculo.
///
/// Es una clase y no un `extension type`: este se borra al ejecutar, y
/// cualquier texto del usuario pasaría por cifra sin neutralizarse.
final class Cifra {
  const Cifra(this.texto);

  /// Hasta [decimales] decimales, sin ceros sobrantes.
  factory Cifra.de(num valor, int decimales) {
    var s = valor.toStringAsFixed(decimales);
    if (s.contains('.')) s = s.replaceFirst(RegExp(r'\.?0+$'), '');
    return Cifra(s == '-0' ? '0' : s);
  }

  final String texto;

  @override
  bool operator ==(Object other) => other is Cifra && other.texto == texto;

  @override
  int get hashCode => texto.hashCode;

  @override
  String toString() => texto;
}

/// Una tabla lista para escribir. Cada celda es un texto del usuario, una
/// [Cifra], `null`, o un valor que la pantalla traduce: `bool`, [TipoRegistro],
/// [GrupoCosto] o [UnidadVolumen].
final class TablaCsv {
  const TablaCsv(this.columnas, this.filas);
  final List<ColumnaCsv> columnas;
  final List<List<Object?>> filas;
}

Cifra? _km(int? metros) => metros == null ? null : Cifra.de(metros / 1000, 1);
Cifra _pesos(int centesimas) => Cifra.de(centesimas / 100, 2);

/// Toda la bitácora. La nota solo con [conPrivados].
TablaCsv tablaHistorial(List<Registro> linea, {bool conPrivados = false}) =>
    TablaCsv(
      [
        ColumnaCsv.fecha,
        ColumnaCsv.tipo,
        ColumnaCsv.odometro,
        ColumnaCsv.distanciaTotal,
        ColumnaCsv.titulo,
        ColumnaCsv.detalle,
        ColumnaCsv.importe,
        if (conPrivados) ColumnaCsv.nota,
      ],
      [
        for (final r in linea)
          [
            Cifra('${r.fecha}'),
            r.tipo,
            _km(r.lecturaM),
            _km(r.totalM),
            r.titulo,
            r.detalle,
            if (r.importe case final i?) _pesos(i) else null,
            if (conPrivados) r.nota,
          ],
      ],
    );

/// Cada pago, en la fecha en que se hizo. Lo prorrateado sale entero.
TablaCsv tablaGastos(
  List<LineaCosto> lineas,
  Map<String, CategoriaGasto> categorias,
) => TablaCsv(
  const [
    ColumnaCsv.fecha,
    ColumnaCsv.categoria,
    ColumnaCsv.grupo,
    ColumnaCsv.importe,
    ColumnaCsv.recurrente,
  ],
  [
    for (final l in lineas)
      [
        Cifra('${l.fecha}'),
        categorias[l.categoria]?.nombre ?? l.categoria,
        l.grupo,
        _pesos(l.importe),
        l.recurrente,
      ],
  ],
);

/// La estación solo con [conPrivados].
TablaCsv tablaTanqueadas(
  List<RegistroTanqueada> tanqueadas, {
  bool conPrivados = false,
}) => TablaCsv(
  [
    ColumnaCsv.fecha,
    ColumnaCsv.odometro,
    ColumnaCsv.distanciaTotal,
    ColumnaCsv.llena,
    ColumnaCsv.litros,
    ColumnaCsv.galones,
    ColumnaCsv.precioUnitario,
    ColumnaCsv.unidadPrecio,
    ColumnaCsv.total,
    ColumnaCsv.nivelDespues,
    ColumnaCsv.faltoAnterior,
    if (conPrivados) ColumnaCsv.estacion,
  ],
  [
    for (final t in tanqueadas)
      [
        Cifra('${t.fecha}'),
        _km(t.lecturaM),
        _km(t.totalM),
        t.completa,
        Cifra.de(t.ml / 1000, 3),
        Cifra.de(mlAGalones(t.ml), 3),
        if (t.precioUnitario case final p?) _pesos(p) else null,
        if (t.precioUnitario != null) t.unidad else null,
        _pesos(t.total),
        if (t.nivelDespuesPct case final n?) Cifra('$n') else null,
        t.faltaAnterior,
        if (conPrivados) t.estacion,
      ],
  ],
);
