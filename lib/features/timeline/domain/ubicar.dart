import 'package:motor/motor.dart';

import 'registro.dart';

const _paso = 1000;

/// Busca el sitio de un registro nuevo en la línea de tiempo y lo valida contra
/// sus vecinos, sin importar de qué tipo sean.
///
/// [linea] viene ordenada y [tableros], por secuencia. Para corregir un registro
/// que ya está en ella se pasa en [actual]: no se compara consigo mismo y, si no
/// cambian su fecha ni su lectura, conserva su sitio.
Ubicacion ubicar({
  required Fecha fecha,
  required int? lecturaM,
  required List<Registro> linea,
  required List<Tablero> tableros,
  bool esTanqueadaCompleta = false,
  Registro? actual,
}) {
  final previos = linea
      .where((r) => r.fecha == fecha)
      .takeWhile((r) => r.id != actual?.id)
      .length;
  if (actual != null) linea = [...linea.where((r) => r.id != actual.id)];
  final quieto =
      actual != null && actual.fecha == fecha && actual.lecturaM == lecturaM;
  final delDia = [
    for (final r in linea)
      if (r.fecha == fecha) r,
  ];
  if (lecturaM == null) {
    if (quieto) return Ubicacion(orden: actual.orden);
    final (orden, renumerar) = _ordenEn(delDia, delDia.length);
    return Ubicacion(orden: orden, renumerar: renumerar);
  }

  final odometro = Odometro(tableros.map((t) => t.tramo));
  Ubicacion? mejor;
  // El día de un cambio sirven los dos tableros: gana el que menos objeciones
  // tenga y, a igualdad, el nuevo.
  final candidatos = quieto
      ? tableros.where((t) => t.tramo.id == actual.tableroId)
      : _vigentesEn(fecha, tableros).reversed;
  for (final tablero in candidatos) {
    final tramo = tablero.tramo;
    final total = odometro.total(tramo.id, lecturaM);
    final indice = quieto
        ? previos
        : delDia.lastIndexWhere((r) => r.totalM != null && r.totalM! <= total) +
              1;
    final (orden, renumerar) = quieto
        ? (actual.orden, const <String, int>{})
        : _ordenEn(delDia, indice);

    final anterior = [
      ...linea.where((r) => r.fecha < fecha),
      ...delDia.take(indice),
    ].lastWhereOrNull((r) => r.totalM != null);
    final siguiente = [
      ...delDia.skip(indice),
      ...linea.where((r) => r.fecha > fecha),
    ].firstWhereOrNull((r) => r.totalM != null);

    final fuera =
        (tramo.seq > 1 && lecturaM < tramo.lecturaInicialM) ||
        (tramo.lecturaFinalM != null && lecturaM > tramo.lecturaFinalM!);
    final candidata = Ubicacion(
      orden: orden,
      renumerar: renumerar,
      tableroId: tramo.id,
      lecturaM: lecturaM,
      totalM: total,
      anteriorTotalM: anterior?.totalM,
      hallazgos: fuera
          ? const [
              Hallazgo(
                Codigo.l1,
                Gravedad.bloquea,
                arreglos: [Arreglo.corregirLectura, Arreglo.corregirFecha],
              ),
            ]
          : validarPosicion(
              Posicion(fecha: fecha, totalM: total, lecturaM: lecturaM),
              anterior: _posicion(anterior),
              siguiente: _posicion(siguiente),
              // Repetir la lectura del alta o de un gasto es normal; la de otra
              // tanqueada dejaría un tanque sin distancia.
              esTanqueadaCompleta:
                  esTanqueadaCompleta &&
                  linea.any(
                    (r) =>
                        r.tipo == TipoRegistro.tanqueada && r.totalM == total,
                  ),
              maximoContadorM: _maximoContador(anterior?.lecturaM),
            ),
    );
    if (mejor == null || _objecion(candidata) < _objecion(mejor)) {
      mejor = candidata;
    }
  }
  return mejor!;
}

int _objecion(Ubicacion u) => u.bloqueada
    ? 2
    : u.hallazgos.isEmpty
    ? 0
    : 1;

/// Tableros montados en algún momento de [fecha]. Antes del primero se usa el
/// primero: se pueden anotar registros anteriores al alta de la moto.
List<Tablero> _vigentesEn(Fecha fecha, List<Tablero> tableros) => [
  for (final (i, t) in tableros.indexed)
    if ((i == 0 || t.desde <= fecha) &&
        (i + 1 == tableros.length || tableros[i + 1].desde >= fecha))
      t,
];

Posicion? _posicion(Registro? r) => r == null
    ? null
    : Posicion(fecha: r.fecha, totalM: r.totalM!, lecturaM: r.lecturaM!);

/// Un contador cercano a su tope de cinco cifras puede haber dado la vuelta.
int? _maximoContador(int? lecturaPrevia) =>
    lecturaPrevia != null && lecturaPrevia < 100000000 ? 99999000 : null;

/// Orden para insertar en [indice]. Deja huecos entre registros y solo
/// renumera el día cuando se agotan.
(int, Map<String, int>) _ordenEn(List<Registro> delDia, int indice) {
  if (delDia.isEmpty) return (0, const {});
  final previo = indice == 0 ? null : delDia[indice - 1].orden;
  final proximo = indice == delDia.length ? null : delDia[indice].orden;
  if (previo == null) return (proximo! - _paso, const {});
  if (proximo == null) return (previo + _paso, const {});
  if (proximo - previo > 1) return (previo + (proximo - previo) ~/ 2, const {});
  return (
    indice * _paso,
    {
      for (final (i, r) in delDia.indexed)
        if (r.orden != (i < indice ? i : i + 1) * _paso)
          r.id: (i < indice ? i : i + 1) * _paso,
    },
  );
}

extension<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) f) {
    for (final x in this) {
      if (f(x)) return x;
    }
    return null;
  }

  T? lastWhereOrNull(bool Function(T) f) =>
      reversed.toList().firstWhereOrNull(f);
}
