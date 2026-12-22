enum EstadoCifrado {
  /// El teléfono no tiene un almacén seguro que la app sepa usar.
  noDisponible,
  enClaro,
  cifrada,
}

/// Cifrar la base y las fotos en reposo con una clave que nadie escribe: se
/// genera al azar y se guarda en el almacén seguro del sistema.
abstract interface class CifradoDeBase {
  Future<EstadoCifrado> estado();

  /// Lo que ya está cifrado se deja igual.
  Future<void> activar();

  /// Lo que ya está en claro se deja igual.
  Future<void> desactivar();
}
