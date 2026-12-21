import 'package:motor/motor.dart';

import '../../garage/domain/moto.dart';
import '../../timeline/domain/registro.dart';

/// Lo que falta para el costo total de propiedad por kilómetro.
enum FaltaEnPropiedad {
  precio,
  valorActual,

  /// No se sabe cuánto marcaba al comprarla, o no cuadra con lo registrado.
  odometroDeCompra,
  distancia,
}

final class AnalisisPropiedad {
  const AnalisisPropiedad({
    required this.costo,
    required this.porGrupo,
    required this.desde,
    this.distanciaM,
    this.falta,
    this.sinGastosHasta,
  });

  final CostoPropiedad costo;

  /// Todo lo pagado, por grupo. Suma [CostoPropiedad.gastos].
  final Map<GrupoCosto, int> porGrupo;

  /// Desde cuándo se cuentan los km: la compra o, sin depreciación, el primer
  /// registro.
  final Fecha desde;

  /// `null` si no se puede saber.
  final int? distanciaM;
  final FaltaEnPropiedad? falta;

  /// Si la moto se compró antes de empezar a anotar, cuándo se empezó: faltan
  /// los gastos anteriores.
  final Fecha? sinGastosHasta;
}

/// `null` si la moto no tiene ningún registro.
AnalisisPropiedad? analizarPropiedad({
  required ValorDeMoto valor,
  required List<LineaCosto> lineas,
  required List<Registro> linea,
  required List<Tablero> tableros,
}) {
  final primero = linea.firstOrNull?.fecha;
  final puntos = linea.puntos;
  if (primero == null || tableros.isEmpty) return null;
  final porGrupo = <GrupoCosto, int>{};
  for (final l in lineas) {
    porGrupo.update(l.grupo, (x) => x + l.importe, ifAbsent: () => l.importe);
  }

  final compra = valor.compradaEl;
  final conDepreciacion = valor.precio != null && valor.actual != null;
  // Sin depreciación solo hay gastos, y esos empiezan con el primer registro.
  final inicial = conDepreciacion
      ? _totalAlComprar(valor, puntos, tableros)
      : puntos.firstOrNull?.totalM;
  final ultimo = puntos.lastOrNull?.totalM;
  final distancia = inicial == null || ultimo == null || inicial > ultimo
      ? null
      : ultimo - inicial;
  final costo = costoTotalPropiedad(
    gastos: porGrupo.values.fold(0, (a, b) => a + b),
    distanciaM: distancia ?? 0,
    compra: valor.precio,
    valorActual: valor.actual,
  );
  return AnalisisPropiedad(
    costo: costo,
    porGrupo: porGrupo,
    desde: conDepreciacion && compra != null ? compra : primero,
    distanciaM: distancia,
    falta: valor.precio == null
        ? FaltaEnPropiedad.precio
        : valor.actual == null
        ? FaltaEnPropiedad.valorActual
        : distancia == null
        ? FaltaEnPropiedad.odometroDeCompra
        : costo.porKm == null
        ? FaltaEnPropiedad.distancia
        : null,
    sinGastosHasta: compra != null && compra < primero ? primero : null,
  );
}

int? _totalAlComprar(
  ValorDeMoto valor,
  List<PuntoOdometro> puntos,
  List<Tablero> tableros,
) {
  final compra = valor.compradaEl;
  if (valor.lecturaCompraM case final lectura?) {
    // Lo marcaba el tablero que llevaba ese día; antes de usar la app, el
    // primero que se registró.
    final tablero = tableros.lastWhere(
      (t) => compra != null && t.desde <= compra,
      orElse: () => tableros.first,
    );
    final total = Odometro(
      tableros.map((t) => t.tramo),
    ).total(tablero.tramo.id, lectura);
    return total < 0 ? null : total;
  }
  return compra == null ? null : interpolarTotal(puntos, compra)?.round();
}
