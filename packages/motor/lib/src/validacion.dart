import 'dart:math' as math;

import 'estadistica.dart';
import 'fecha.dart';
import 'unidades.dart';

/// Códigos de `docs/06-validaciones.md`.
enum Codigo { v2, v3, v5, v6, v7, v8, l1, l2, l3, l6, t3 }

enum Gravedad {
  /// Guardar corrompería los datos.
  bloquea,

  /// Raro pero posible: se guarda con confirmación y queda «por revisar».
  advierte,
}

enum Arreglo {
  corregirLectura,
  corregirFecha,
  reordenarDia,
  registrarCambioDeTablero,
  registrarVueltaDelContador,
}

final class Hallazgo {
  const Hallazgo(this.codigo, this.gravedad, {this.arreglos = const []});
  final Codigo codigo;
  final Gravedad gravedad;
  final List<Arreglo> arreglos;

  bool get bloquea => gravedad == Gravedad.bloquea;

  @override
  String toString() => '${codigo.name}:${gravedad.name}';
}

Hallazgo? validarFecha(Fecha fecha, {required Fecha hoy}) =>
    fecha > hoy ? const Hallazgo(Codigo.v2, Gravedad.bloquea) : null;

Hallazgo? validarImporte(int importe, {bool esReembolso = false}) =>
    (esReembolso ? importe >= 0 : importe < 0)
    ? const Hallazgo(Codigo.v3, Gravedad.bloquea)
    : null;

/// [precioUnitario] y [total] en centésimas; [preciosPrevios], los de la propia
/// moto en la misma unidad.
List<Hallazgo> validarTanqueada({
  required int ml,
  required int total,
  int? precioUnitario,
  UnidadVolumen unidad = UnidadVolumen.galon,
  int? capacidadMl,
  List<int> preciosPrevios = const [],
}) {
  if (ml <= 0) return const [Hallazgo(Codigo.v5, Gravedad.bloquea)];
  final h = <Hallazgo>[?validarImporte(total)];
  if (capacidadMl != null && ml > capacidadMl * 1.1) {
    h.add(const Hallazgo(Codigo.v6, Gravedad.advierte));
  }
  if (precioUnitario != null) {
    final esperado = ml / unidad.ml * precioUnitario;
    final tolerancia = math.max(total * 0.005, aCentesimas(100));
    if ((esperado - total).abs() > tolerancia) {
      h.add(const Hallazgo(Codigo.v7, Gravedad.advierte));
    }
    if (preciosPrevios.length >= 3) {
      final habitual = mediana(preciosPrevios);
      if ((precioUnitario - habitual).abs() > habitual * 0.4) {
        h.add(const Hallazgo(Codigo.v8, Gravedad.advierte));
      }
    }
  }
  return h;
}

/// Un registro con odómetro, ubicado en la línea de tiempo.
final class Posicion {
  const Posicion({
    required this.fecha,
    required this.totalM,
    required this.lecturaM,
  });
  final Fecha fecha;
  final int totalM;

  /// Lectura cruda del tablero.
  final int lecturaM;
}

/// Más distancia diaria que esta sugiere un dígito de más.
const int distanciaDiariaMaximaM = 1000000;

/// Compara un registro con sus vecinos en el orden `(fecha, day_seq, id)`.
///
/// [maximoContadorM] es la mayor lectura que admite el tablero, p. ej. 99.999 km.
List<Hallazgo> validarPosicion(
  Posicion candidato, {
  Posicion? anterior,
  Posicion? siguiente,
  bool esTanqueadaCompleta = false,
  int? maximoContadorM,
}) {
  final retrocede = anterior != null && candidato.totalM < anterior.totalM;
  final adelanta = siguiente != null && candidato.totalM > siguiente.totalM;
  if (retrocede || adelanta) {
    final mismoDia =
        (retrocede && anterior.fecha == candidato.fecha) ||
        (adelanta && siguiente.fecha == candidato.fecha);
    final dioLaVuelta =
        retrocede &&
        maximoContadorM != null &&
        anterior.lecturaM >= maximoContadorM * 0.95;
    return [
      Hallazgo(
        dioLaVuelta ? Codigo.t3 : Codigo.l1,
        Gravedad.bloquea,
        arreglos: [
          if (dioLaVuelta) Arreglo.registrarVueltaDelContador,
          Arreglo.corregirLectura,
          Arreglo.corregirFecha,
          if (mismoDia) Arreglo.reordenarDia,
          if (retrocede) Arreglo.registrarCambioDeTablero,
        ],
      ),
    ];
  }
  final h = <Hallazgo>[];
  if (esTanqueadaCompleta && candidato.totalM == anterior?.totalM) {
    h.add(const Hallazgo(Codigo.l2, Gravedad.advierte));
  }
  if (_demasiadoRapido(anterior, candidato) ||
      _demasiadoRapido(candidato, siguiente)) {
    h.add(
      Hallazgo(
        Codigo.l3,
        Gravedad.advierte,
        arreglos: [
          Arreglo.corregirLectura,
          Arreglo.corregirFecha,
          // Una lectura mucho menor el mismo día se ordena antes que las demás,
          // pero lo más probable es que venga de un tablero nuevo.
          if (siguiente?.fecha == candidato.fecha)
            Arreglo.registrarCambioDeTablero,
        ],
      ),
    );
  }
  return h;
}

bool _demasiadoRapido(Posicion? a, Posicion? b) {
  if (a == null || b == null) return false;
  final dias = math.max(1, a.fecha.diasHasta(b.fecha));
  return b.totalM - a.totalM > distanciaDiariaMaximaM * dias;
}

/// Lo mínimo para reconocer un registro repetido.
typedef Huella = ({String tipo, Fecha fecha, int? total, int? lecturaM});

/// Mismo tipo y fecha, y mismo importe u odómetro.
Hallazgo? validarDuplicado(Huella nuevo, Iterable<Huella> existentes) {
  final repetido = existentes.any(
    (e) =>
        e.tipo == nuevo.tipo &&
        e.fecha == nuevo.fecha &&
        ((nuevo.total != null && e.total == nuevo.total) ||
            (nuevo.lecturaM != null && e.lecturaM == nuevo.lecturaM)),
  );
  return repetido ? const Hallazgo(Codigo.l6, Gravedad.advierte) : null;
}
