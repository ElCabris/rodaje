import 'estadistica.dart';
import 'odometro.dart';
import 'resultado.dart';
import 'unidades.dart';

/// Una tanqueada, en el orden de la bitácora.
final class Tanqueada {
  const Tanqueada({
    required this.id,
    required this.ml,
    required this.completa,
    this.totalM,
    this.faltaAnterior = false,
    this.salto = EstadoSalto.ninguno,
    this.nivelDespuesPct,
    this.costo = 0,
  });

  final String id;
  final int ml;
  final bool completa;

  /// Distancia real acumulada; `null` si no se anotó el odómetro.
  final int? totalM;

  /// El usuario declaró que olvidó registrar una tanqueada anterior a esta.
  final bool faltaAnterior;

  /// Salto de odómetro entre la tanqueada anterior y esta.
  final EstadoSalto salto;

  /// Nivel del tanque al terminar, si el usuario lo declaró.
  final int? nivelDespuesPct;

  /// Centésimas de moneda.
  final int costo;
}

/// Por qué una ventana perdió calidad.
enum Marca {
  faltaTanqueada,
  saltoEstimado,
  saltoDesconocido,
  llenoSinOdometro,
  distanciaNoPositiva,
  distanciaCorta,
  volumenBajo,
}

/// Tramo entre dos llenados completos consecutivos.
final class Ventana {
  const Ventana({
    required this.desdeId,
    required this.id,
    required this.distanciaM,
    required this.ml,
    required this.costo,
    required this.calidad,
    required this.marcas,
    required this.registros,
  });

  /// Llenado que abre la ventana. Su volumen no cuenta.
  final String desdeId;

  /// Llenado que la cierra.
  final String id;
  final int distanciaM;
  final int ml;
  final int costo;
  final Calidad calidad;
  final Set<Marca> marcas;

  /// Tanqueadas cuyo volumen se sumó.
  final List<String> registros;

  bool get esDefinitiva => calidad == Calidad.definitiva;

  /// `null` en una ventana inválida: no hay consumo que mostrar.
  Rendimiento? get rendimiento =>
      calidad == Calidad.invalida ? null : Rendimiento(distanciaM, ml);
}

/// Distancia y volumen. Se guarda la razón, no el cociente, para que los
/// promedios salgan de sumar y no de promediar rendimientos.
final class Rendimiento {
  Rendimiento(this.distanciaM, this.ml) {
    if (distanciaM <= 0 || ml <= 0) {
      throw ArgumentError('Distancia y volumen deben ser positivos');
    }
  }

  final num distanciaM;
  final num ml;

  /// Metros por mililitro equivale a kilómetros por litro.
  double get kmPorLitro => distanciaM / ml;
  double get kmPorGalon => metrosAKm(distanciaM) / (ml / mlPorGalon);
  double get litrosPor100Km => ml / distanciaM * 100;
}

/// Lo tanqueado desde el último llenado completo: aún no tiene consumo.
final class VentanaAbierta {
  const VentanaAbierta({
    required this.desdeId,
    required this.ml,
    required this.registros,
  });

  /// `null` si todavía no hay ningún llenado completo con odómetro.
  final String? desdeId;
  final int ml;
  final List<String> registros;
}

/// Umbrales de calidad. Ver `docs/04-matematica.md`, sección 4.1.
const int distanciaMinimaM = 80000;
const double fraccionMinimaTanque = 0.25;

typedef Ventanas = ({List<Ventana> cerradas, VentanaAbierta abierta});

/// Agrupa las tanqueadas en ventanas `lleno → … → lleno`.
///
/// Sin [capacidadMl] no se puede juzgar si el volumen basta, y las ventanas
/// quedan en calidad baja.
Ventanas calcularVentanas(List<Tanqueada> tanqueadas, {int? capacidadMl}) {
  final cerradas = <Ventana>[];
  Tanqueada? ancla;
  var ml = 0, costo = 0;
  var marcas = <Marca>{};
  var registros = <String>[];

  for (final t in tanqueadas) {
    if (ancla == null) {
      if (t.completa && t.totalM != null) ancla = t;
      continue;
    }
    ml += t.ml;
    costo += t.costo;
    registros.add(t.id);
    if (t.faltaAnterior) marcas.add(Marca.faltaTanqueada);
    switch (t.salto) {
      case EstadoSalto.ninguno:
        break;
      case EstadoSalto.estimado:
        marcas.add(Marca.saltoEstimado);
      case EstadoSalto.desconocido:
        marcas.add(Marca.saltoDesconocido);
    }
    if (!t.completa) continue;
    if (t.totalM == null) {
      marcas.add(Marca.llenoSinOdometro);
      continue;
    }

    final distancia = t.totalM! - ancla.totalM!;
    if (distancia <= 0) {
      marcas.add(Marca.distanciaNoPositiva);
    } else if (distancia < distanciaMinimaM) {
      marcas.add(Marca.distanciaCorta);
    }
    if (capacidadMl == null || ml < fraccionMinimaTanque * capacidadMl) {
      marcas.add(Marca.volumenBajo);
    }
    cerradas.add(
      Ventana(
        desdeId: ancla.id,
        id: t.id,
        distanciaM: distancia,
        ml: ml,
        costo: costo,
        calidad: _calidad(marcas),
        marcas: marcas,
        registros: registros,
      ),
    );
    ancla = t;
    ml = costo = 0;
    marcas = {};
    registros = [];
  }
  return (
    cerradas: cerradas,
    abierta: VentanaAbierta(desdeId: ancla?.id, ml: ml, registros: registros),
  );
}

Calidad _calidad(Set<Marca> m) {
  const invalidan = {
    Marca.faltaTanqueada,
    Marca.saltoDesconocido,
    Marca.distanciaNoPositiva,
  };
  const degradan = {
    Marca.saltoEstimado,
    Marca.distanciaCorta,
    Marca.volumenBajo,
  };
  if (m.any(invalidan.contains)) return Calidad.invalida;
  if (m.any(degradan.contains)) return Calidad.baja;
  return Calidad.definitiva;
}

/// Σ distancia / Σ volumen de las ventanas definitivas.
Resultado<Rendimiento> rendimientoPromedio(Iterable<Ventana> ventanas) {
  final v = ventanas.where((w) => w.esDefinitiva).toList();
  if (v.isEmpty) return const Resultado.sinCifra(Motivo.muestraInsuficiente);
  return Resultado(
    Rendimiento(
      v.fold(0, (s, w) => s + w.distanciaM),
      v.fold(0, (s, w) => s + w.ml),
    ),
    calidad: Calidad.definitiva,
    n: v.length,
    registros: [for (final w in v) w.id],
  );
}

/// Costo del combustible por kilómetro, en centésimas, según lo consumido y no
/// según lo pagado en el mes.
Resultado<double> combustiblePorKm(Iterable<Ventana> ventanas) {
  final v = ventanas.where((w) => w.esDefinitiva).toList();
  if (v.isEmpty) return const Resultado.sinCifra(Motivo.muestraInsuficiente);
  final metros = v.fold(0, (s, w) => s + w.distanciaM);
  return Resultado(
    v.fold(0, (s, w) => s + w.costo) / metrosAKm(metros),
    calidad: Calidad.definitiva,
    n: v.length,
    registros: [for (final w in v) w.id],
  );
}

/// Kilómetros. [peorCasoKm] exige cinco ventanas.
typedef Autonomia = ({
  double llenoKm,
  double? hastaReservaKm,
  double? peorCasoKm,
});

Resultado<Autonomia> autonomia(
  Iterable<Ventana> ventanas, {
  required int capacidadMl,
  int? reservaMl,
}) {
  final promedio = rendimientoPromedio(ventanas);
  final r = promedio.valor;
  if (r == null) return Resultado.sinCifra(promedio.motivo!, n: promedio.n);
  final porVentana = [
    for (final w in ventanas)
      if (w.esDefinitiva) w.rendimiento!.kmPorLitro,
  ];
  final litros = mlALitros(capacidadMl);
  return Resultado(
    (
      llenoKm: r.kmPorLitro * litros,
      hastaReservaKm: reservaMl == null
          ? null
          : r.kmPorLitro * mlALitros(capacidadMl - reservaMl),
      peorCasoKm: porVentana.length < 5
          ? null
          : percentil(porVentana, 20) * litros,
    ),
    calidad: Calidad.estimada,
    n: promedio.n,
    registros: promedio.registros,
  );
}

/// Consumo aproximado de la ventana abierta. Solo existe si la última
/// tanqueada tiene odómetro y nivel declarado; sin eso no se inventa una cifra.
Resultado<Rendimiento> estimarVentanaAbierta(
  List<Tanqueada> tanqueadas, {
  required int capacidadMl,
}) {
  final abierta = calcularVentanas(
    tanqueadas,
    capacidadMl: capacidadMl,
  ).abierta;
  const sinCifra = Resultado<Rendimiento>.sinCifra(Motivo.ventanaAbierta);
  if (abierta.desdeId == null || abierta.registros.isEmpty) return sinCifra;

  final i = tanqueadas.indexWhere((t) => t.id == abierta.desdeId);
  final tramo = tanqueadas.sublist(i + 1);
  final ultima = tramo.last;
  final dudoso = tramo.any(
    (t) => t.faltaAnterior || t.salto == EstadoSalto.desconocido,
  );
  if (dudoso || ultima.totalM == null || ultima.nivelDespuesPct == null) {
    return sinCifra;
  }
  final distancia = ultima.totalM! - tanqueadas[i].totalM!;
  final faltante = capacidadMl * (100 - ultima.nivelDespuesPct!) / 100;
  final gastado = abierta.ml + faltante;
  if (distancia <= 0 || gastado <= 0) return sinCifra;
  return Resultado(
    Rendimiento(distancia, gastado),
    calidad: Calidad.estimada,
    n: 1,
    registros: abierta.registros,
  );
}
