import 'package:motor/motor.dart';

enum FrecuenciaRespaldo {
  nunca(null),
  semana(7),
  mes(30),
  trimestre(90);

  const FrecuenciaRespaldo(this.dias);
  final int? dias;
}

/// Cuánto hace que no se guarda un respaldo y cuándo recordarlo.
final class RecordatorioRespaldo {
  const RecordatorioRespaldo({
    required this.frecuencia,
    required this.hayCambios,
    this.ultimo,
    this.desde,
  });

  final FrecuenciaRespaldo frecuencia;

  /// Hay algo que el último respaldo no tiene. Si no, no se insiste.
  final bool hayCambios;

  /// El último guardado desde este teléfono, o el que se restauró en él.
  final Fecha? ultimo;

  /// Cuándo se empezó a usar la app. `null` si aún no hay motos.
  final Fecha? desde;

  Fecha? get vence {
    final inicio = ultimo ?? desde, dias = frecuencia.dias;
    if (!hayCambios || inicio == null || dias == null) return null;
    return inicio.masDias(dias);
  }

  bool atrasado(Fecha hoy) => vence != null && vence! <= hoy;

  /// Próximo día en que avisar, siempre después de [hoy]: al vencer y, si ya
  /// venció, cada semana.
  Fecha? proximoAviso(Fecha hoy) {
    var dia = vence;
    if (dia == null) return null;
    while (dia! <= hoy) {
      dia = dia.masDias(7);
    }
    return dia;
  }
}

final class AjustesDeAvisos {
  const AjustesDeAvisos({required this.respaldo, required this.enTelefono});
  final RecordatorioRespaldo respaldo;

  /// Avisar con notificaciones. Los avisos dentro de la app salen siempre.
  final bool enTelefono;
}

abstract interface class RepositorioAvisos {
  Stream<AjustesDeAvisos> observar();
  Future<void> cambiarFrecuencia(FrecuenciaRespaldo frecuencia);
  Future<void> activarEnTelefono(bool activo);
}
