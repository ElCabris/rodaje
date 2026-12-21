import 'package:motor/motor.dart';

import '../../timeline/domain/registro.dart' show Deshacer;

/// Un anuncio de venta de una moto como la tuya. Es lo que pedían, no lo que
/// se pagó.
final class Anuncio {
  const Anuncio({
    required this.id,
    required this.vistoEl,
    required this.precio,
    required this.fuente,
    this.anio,
    this.odometroM,
  });

  final String id;
  final Fecha vistoEl;

  /// Centésimas de moneda.
  final int precio;

  /// Dónde se vio. Puede llevar un enlace o un teléfono: nunca sale en el
  /// informe.
  final String fuente;
  final int? anio;
  final int? odometroM;

  DatosAnuncio get datos => DatosAnuncio(
    vistoEl: vistoEl,
    precio: precio,
    fuente: fuente,
    anio: anio,
    odometroM: odometroM,
  );

  PrecioVisto get precioVisto => PrecioVisto(
    id: id,
    fecha: vistoEl,
    precio: precio,
    anio: anio,
    odometroM: odometroM,
  );
}

enum ErrorAnuncio { precio, fuente, futuro, anio, odometro }

/// Lo que escribe el usuario al anotar o corregir un anuncio.
final class DatosAnuncio {
  const DatosAnuncio({
    required this.vistoEl,
    required this.precio,
    required this.fuente,
    this.anio,
    this.odometroM,
  });

  final Fecha vistoEl;
  final int? precio;
  final String fuente;
  final int? anio;
  final int? odometroM;

  Set<ErrorAnuncio> errores(Fecha hoy) => {
    if (precio == null || precio! <= 0) ErrorAnuncio.precio,
    if (fuente.trim().isEmpty) ErrorAnuncio.fuente,
    if (vistoEl > hoy) ErrorAnuncio.futuro,
    if (anio case final a? when a < 1900 || a > 2100) ErrorAnuncio.anio,
    if (odometroM case final m? when m < 0) ErrorAnuncio.odometro,
  };
}

/// Un porcentaje que declara el usuario sobre el valor de su moto, como una
/// llanta por cambiar (−5) o accesorios (+3).
final class Ajuste {
  const Ajuste(this.etiqueta, this.porcentaje);
  final String etiqueta;
  final int porcentaje;

  /// Ninguno puede mover el precio más de la mitad: más que un ajuste sería
  /// otra moto.
  static const maximo = 50;

  bool get valido =>
      etiqueta.trim().isNotEmpty &&
      porcentaje != 0 &&
      porcentaje.abs() <= maximo;

  AjusteDeclarado get declarado =>
      AjusteDeclarado(etiqueta.trim(), porcentaje / 100);

  @override
  bool operator ==(Object other) =>
      other is Ajuste &&
      other.etiqueta == etiqueta &&
      other.porcentaje == porcentaje;

  @override
  int get hashCode => Object.hash(etiqueta, porcentaje);
}

abstract interface class RepositorioAnuncios {
  /// Del más reciente al más antiguo, incluidos los que ya no cuentan.
  Stream<List<Anuncio>> observar(String motoId);
  Future<String> agregar(String motoId, DatosAnuncio datos);
  Future<Deshacer> corregir(String id, DatosAnuncio datos);
  Future<Deshacer> borrar(String id);

  Stream<List<Ajuste>> observarAjustes(String motoId);
  Future<Deshacer> guardarAjustes(String motoId, List<Ajuste> ajustes);
}
