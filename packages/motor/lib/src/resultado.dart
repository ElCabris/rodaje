import 'fecha.dart';

/// Cuánto se puede confiar en una cifra.
enum Calidad { definitiva, baja, estimada, invalida }

/// Por qué no hay cifra. La interfaz traduce el motivo a un texto útil.
enum Motivo {
  sinDatos,
  muestraInsuficiente,
  distanciaInsuficiente,
  ventanaAbierta,
  sinLecturas,
  saltoDesconocido,
}

/// Toda cifra del motor viaja con su calidad, su muestra y sus registros, para
/// que la interfaz pueda responder «¿de dónde sale esto?».
final class Resultado<T extends Object> {
  const Resultado(
    T this.valor, {
    required this.calidad,
    required this.n,
    this.periodo,
    this.registros = const [],
  }) : motivo = null;

  const Resultado.sinCifra(
    Motivo this.motivo, {
    this.n = 0,
    this.periodo,
    this.registros = const [],
  }) : valor = null,
       calidad = Calidad.invalida;

  /// `null` cuando los datos no alcanzan; entonces [motivo] explica por qué.
  final T? valor;
  final Calidad calidad;

  /// Tamaño de la muestra.
  final int n;

  /// Periodo realmente cubierto, que puede ser menor que el pedido.
  final Periodo? periodo;
  final List<String> registros;
  final Motivo? motivo;

  bool get hayCifra => valor != null;

  @override
  String toString() => hayCifra
      ? 'Resultado($valor, ${calidad.name}, n=$n)'
      : 'Resultado.sinCifra(${motivo!.name}, n=$n)';
}
