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
