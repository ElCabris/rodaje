import '../features/report/domain/valoracion.dart';
import 'textos.g.dart';

String textoFuera(Textos t, FueraDeRango f) => switch (f) {
  FueraDeRango.futuro => t.noCuentaFuturo,
  FueraDeRango.vencido => t.noCuentaVencido,
  FueraDeRango.otroAnio => t.noCuentaOtroAnio,
};

/// `−5 %`, `+3 %`, con el signo menos tipográfico.
String textoPorcentaje(int pct) => pct < 0 ? '−${-pct} %' : '+$pct %';
