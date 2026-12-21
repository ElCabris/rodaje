import 'package:motor/motor.dart';

import '../../timeline/domain/registro.dart';
import 'cambio_tablero.dart';

final class Moto {
  const Moto({
    required this.id,
    required this.apodo,
    required this.marca,
    required this.modelo,
    this.anio,
    this.cilindrajeCc,
    this.capacidadMl,
    this.reservaMl,
  });

  final String id;
  final String apodo;
  final String marca;
  final String modelo;
  final int? anio;
  final int? cilindrajeCc;

  /// Sin ella no se puede juzgar la calidad de una ventana de consumo.
  final int? capacidadMl;
  final int? reservaMl;
}

/// Lo que se puede corregir de una moto sin tocar su historial.
final class FichaMoto {
  const FichaMoto({
    required this.apodo,
    required this.marca,
    required this.modelo,
    this.anio,
    this.cilindrajeCc,
    this.capacidadMl,
    this.reservaMl,
  });

  final String apodo;
  final String marca;
  final String modelo;
  final int? anio;
  final int? cilindrajeCc;
  final int? capacidadMl;
  final int? reservaMl;

  /// Campos que impiden guardar.
  Set<CampoFicha> get errores => {
    if (apodo.trim().isEmpty) CampoFicha.apodo,
    if (marca.trim().isEmpty) CampoFicha.marca,
    if (modelo.trim().isEmpty) CampoFicha.modelo,
    if (anio != null && (anio! < 1900 || anio! > 2100)) CampoFicha.anio,
    if (cilindrajeCc != null && cilindrajeCc! <= 0) CampoFicha.cilindraje,
    if (capacidadMl != null && capacidadMl! <= 0) CampoFicha.capacidad,
    if (reservaMl != null &&
        (reservaMl! < 0 || reservaMl! >= (capacidadMl ?? 0)))
      CampoFicha.reserva,
  };
}

enum CampoFicha { apodo, marca, modelo, anio, cilindraje, capacidad, reserva }

abstract interface class RepositorioMotos {
  Stream<List<Moto>> observar();

  /// Moto elegida en este teléfono; si no hay ninguna, la primera.
  Stream<Moto?> observarActiva();
  Future<void> activar(String motoId);

  /// Crea la moto con su primer tablero y la deja activa.
  Future<String> crear(
    FichaMoto ficha, {
    required int lecturaM,
    required Fecha fecha,
  });

  /// Corrige datos mal escritos. No es un cambio físico de la moto.
  Future<void> corregir(String motoId, FichaMoto ficha);

  Stream<List<Tablero>> observarTableros(String motoId);

  /// Aplica un cambio de tablero ya planeado, en una sola transacción.
  Future<void> cambiarTablero(String motoId, PlanCambioTablero plan);
}
