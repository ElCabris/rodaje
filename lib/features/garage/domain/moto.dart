import 'package:motor/motor.dart';

import '../../timeline/domain/registro.dart';
import 'cambio_tablero.dart';

/// Cómo llega la fuerza a la rueda. Decide qué mantenimientos aplican.
enum Transmision {
  cadena('chain'),
  correa('belt'),
  cardan('shaft'),

  /// Variador con correa interna, como la de una scooter.
  automatica('cvt'),
  otra('other');

  const Transmision(this.codigo);

  /// Valor de `vehicles.final_drive`.
  final String codigo;
}

enum Alimentacion {
  carburador('carburetor'),
  inyeccion('injection'),
  electrica('electric'),
  otra('other');

  const Alimentacion(this.codigo);

  /// Valor de `vehicles.fuel_system`.
  final String codigo;
}

/// Cómo se usa la moto. Sirve para elegir los consejos.
enum Uso {
  ciudad('city'),
  carretera('highway'),
  destapado('unpaved'),
  lluvia('rain'),
  costa('coast'),
  carga('load'),
  pocoUso('idle');

  const Uso(this.codigo);

  /// Separados por comas en `vehicle_specs`, clave `use.conditions`.
  final String codigo;
}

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
    this.transmision,
    this.alimentacion,
    this.usos = const {},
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

  /// `null` si no se ha dicho.
  final Transmision? transmision;
  final Alimentacion? alimentacion;
  final Set<Uso> usos;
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
    this.transmision,
    this.alimentacion,
  });

  final String apodo;
  final String marca;
  final String modelo;
  final int? anio;
  final int? cilindrajeCc;
  final int? capacidadMl;
  final int? reservaMl;
  final Transmision? transmision;
  final Alimentacion? alimentacion;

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

/// Lo que costó la moto y lo que vale hoy, según el usuario. La app no lo
/// estima.
final class ValorDeMoto {
  const ValorDeMoto({
    this.compradaEl,
    this.precio,
    this.lecturaCompraM,
    this.actual,
    this.actualEl,
  });

  final Fecha? compradaEl;

  /// Centésimas.
  final int? precio;

  /// Lo que marcaba el tablero al comprarla.
  final int? lecturaCompraM;
  final int? actual;

  /// Cuándo se declaró [actual].
  final Fecha? actualEl;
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

  Future<Deshacer> guardarUsos(String motoId, Set<Uso> usos);

  Stream<ValorDeMoto> observarValor(String motoId);

  /// Guarda lo que costó y lo que vale. [ValorDeMoto.actualEl] solo cambia si
  /// cambia el valor.
  Future<Deshacer> guardarValor(String motoId, ValorDeMoto valor);

  /// Corrige datos mal escritos. No es un cambio físico de la moto.
  Future<void> corregir(String motoId, FichaMoto ficha);

  Stream<List<Tablero>> observarTableros(String motoId);

  /// Aplica un cambio de tablero ya planeado, en una sola transacción.
  Future<void> cambiarTablero(String motoId, PlanCambioTablero plan);
}
