import 'dart:typed_data';

/// Una foto ya guardada y sin datos personales.
final class Foto {
  const Foto({
    required this.sha256,
    required this.mime,
    required this.bytes,
    this.id,
    this.esFactura = false,
  });

  /// Nombre del archivo y huella de su contenido.
  final String sha256;
  final String mime;
  final int bytes;

  /// `null` si todavía no pertenece a ningún registro.
  final String? id;
  final bool esFactura;

  Foto como({required bool factura}) => Foto(
    sha256: sha256,
    mime: mime,
    bytes: bytes,
    id: id,
    esFactura: factura,
  );
}

/// La cámara, la galería y el almacén de fotos del teléfono.
abstract interface class Fotos {
  /// `null` si el usuario cancela.
  Future<Foto?> tomar();

  Future<List<Foto>> elegir();

  /// La foto, descifrada si hace falta. `null` si no está o se dañó.
  Future<Uint8List?> leer(String sha256);
}

/// La foto está en un formato del que no se sabe quitar los datos personales.
class FotoNoAdmitida implements Exception {
  const FotoNoAdmitida();
  @override
  String toString() => 'La foto está en un formato que no se puede limpiar';
}
