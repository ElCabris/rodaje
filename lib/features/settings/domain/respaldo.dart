import 'dart:typed_data';

import 'package:motor/motor.dart';

/// Lo que hay dentro de un respaldo, para decidir antes de reemplazar nada.
final class ResumenRespaldo {
  const ResumenRespaldo({
    required this.creado,
    required this.motos,
    required this.registros,
    this.desde,
    this.hasta,
    this.fotos = 0,
    this.fotosFaltantes = const [],
  });

  final DateTime creado;
  final List<String> motos;

  /// Registros vigentes, sin contar los borrados.
  final int registros;
  final Fecha? desde;
  final Fecha? hasta;
  final int fotos;

  /// Fecha del registro de cada foto que el respaldo no trae.
  final List<Fecha> fotosFaltantes;
}

/// Un respaldo ya cargado aparte y comprobado. Falta que el usuario confirme.
abstract interface class RestauracionLista {
  ResumenRespaldo get resumen;

  /// Lo olvida sin tocar los datos actuales.
  void descartar();
}

/// Lo que está haciendo un respaldo, para decirlo en pantalla. En un teléfono
/// lento, cifrar y comprobar 18 MB de fotos puede tardar más de 15 s.
enum EtapaRespaldo {
  // Al crearlo.
  leer,
  fotos,
  armar,
  cifrar,
  comprobar,
  // Al restaurarlo.
  abrir,
  cargar,
  revisar,
  reemplazar,
}

typedef AlAvanzar = void Function(EtapaRespaldo etapa);

abstract interface class Respaldos {
  /// Crea un respaldo, lo comprueba y deja elegir dónde guardarlo. Devuelve
  /// `false` si el usuario cancela. Sin [contrasena] queda en claro.
  Future<bool> exportar({String? contrasena, AlAvanzar? alAvanzar});

  /// `null` si el usuario cancela.
  Future<Uint8List?> elegirArchivo();

  /// Lanza un [ErrorRespaldo] si no se puede usar.
  Future<RestauracionLista> preparar(
    Uint8List archivo, {
    String? contrasena,
    AlAvanzar? alAvanzar,
  });

  /// Reemplaza los datos actuales, de los que deja una copia.
  Future<void> aplicar(RestauracionLista lista);
}

/// Motivos por los que un respaldo no se puede leer. Ninguno toca la base.
sealed class ErrorRespaldo implements Exception {
  const ErrorRespaldo();
}

/// El archivo no tiene la forma de un respaldo de Rodaje.
class NoEsRespaldo extends ErrorRespaldo {
  const NoEsRespaldo();
  @override
  String toString() => 'El archivo no es un respaldo de Rodaje';
}

/// Está cifrado y no se dio la contraseña.
class FaltaContrasena extends ErrorRespaldo {
  const FaltaContrasena();
  @override
  String toString() => 'El respaldo está cifrado';
}

/// La contraseña no es la correcta o el archivo cambió después de crearse. El
/// cifrado autenticado no permite distinguir un caso del otro.
class ContrasenaErrada extends ErrorRespaldo {
  const ContrasenaErrada();
  @override
  String toString() => 'La contraseña no es correcta o el archivo está dañado';
}

/// Lo creó una versión de la app más nueva que esta.
class RespaldoMasNuevo extends ErrorRespaldo {
  const RespaldoMasNuevo();
  @override
  String toString() => 'El respaldo es de una versión más nueva de Rodaje';
}

/// Se pudo abrir, pero su contenido no cuadra.
class RespaldoDanado extends ErrorRespaldo {
  const RespaldoDanado(this.motivo);
  final String motivo;
  @override
  String toString() => 'El respaldo está dañado: $motivo';
}
