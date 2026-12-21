import '../features/timeline/domain/registro.dart';
import 'textos.g.dart';

String textoTipoRegistro(Textos t, TipoRegistro tipo) => switch (tipo) {
  TipoRegistro.tanqueada => t.tipoTanqueada,
  TipoRegistro.mantenimiento => t.tipoMantenimiento,
  TipoRegistro.aditivo => t.tipoAditivo,
  TipoRegistro.lavada => t.tipoLavada,
  TipoRegistro.gasto => t.tipoGasto,
  TipoRegistro.falla => t.tipoFalla,
  TipoRegistro.lectura => t.tipoLectura,
};
