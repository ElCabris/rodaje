import 'package:motor/motor.dart';

import 'documentos.dart';

/// Por qué se avisa de un documento ese día.
enum MotivoAvisoDocumento { seAcerca, venceHoy, vencido }

typedef AvisoDeDocumento = ({
  Fecha dia,
  String nombre,
  MotivoAvisoDocumento motivo,
  Fecha vence,
});

/// Días en que avisar, siempre después de [hoy]: al entrar en el margen, el
/// día que vence y el primero sin cobertura. Si ya venció, a la semana, hasta
/// que se anote la renovación.
List<AvisoDeDocumento> avisosDeDocumentos(
  SituacionLegal s,
  Fecha hoy, {
  int margenDias = margenVigenciaDias,
}) {
  final avisos = <AvisoDeDocumento>[];
  void revisar(String nombre, Vigencia v) {
    final vence = v.vence;
    if (vence == null) return;
    void avisar(Fecha dia, MotivoAvisoDocumento m) =>
        avisos.add((dia: dia, nombre: nombre, motivo: m, vence: vence));
    if (v.estado == EstadoVigencia.vencido) {
      var dia = vence.masDias(1);
      while (dia <= hoy) {
        dia = dia.masDias(7);
      }
      avisar(dia, MotivoAvisoDocumento.vencido);
      return;
    }
    final aviso = vence.masDias(-margenDias);
    if (aviso > hoy) avisar(aviso, MotivoAvisoDocumento.seAcerca);
    if (vence > hoy) avisar(vence, MotivoAvisoDocumento.venceHoy);
    avisar(vence.masDias(1), MotivoAvisoDocumento.vencido);
  }

  for (final (tipo, v) in s.obligatorios) {
    revisar(tipo.nombre, v);
  }
  for (final p in s.propios) {
    revisar(p.nombre, p.vigencia);
  }
  return avisos..sort((a, b) => a.dia.compareTo(b.dia));
}
