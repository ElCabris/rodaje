import 'package:motor/motor.dart';

/// Algo que recordar un día, aunque la app esté cerrada.
final class Aviso {
  const Aviso({
    required this.id,
    required this.fecha,
    required this.titulo,
    required this.texto,
    required this.ruta,
  });

  /// Fijo por tipo de aviso: el nuevo reemplaza al anterior.
  final int id;
  final Fecha fecha;
  final String titulo;
  final String texto;

  /// Pantalla que se abre al tocarlo.
  final String ruta;

  @override
  bool operator ==(Object other) =>
      other is Aviso &&
      other.id == id &&
      other.fecha == fecha &&
      other.titulo == titulo &&
      other.texto == texto &&
      other.ruta == ruta;

  @override
  int get hashCode => Object.hash(id, fecha, titulo, texto, ruta);

  @override
  String toString() => '$id $fecha $titulo: $texto → $ruta';
}

/// Notificaciones del propio teléfono. No pasan por ningún servidor.
abstract interface class Avisador {
  /// Rutas de los avisos que se tocan, incluido el que abrió la app.
  Stream<String> get tocados;

  Future<bool> permitido();

  /// Muestra la pregunta de Android. Devuelve si quedó permitido.
  Future<bool> pedirPermiso();

  /// Deja programados solo [avisos].
  Future<void> programar(List<Aviso> avisos);
}
