import '../../garage/domain/moto.dart';

/// Un consejo general. Su texto no lleva cifras: los valores salen del manual
/// de cada moto.
final class Consejo {
  const Consejo(
    this.id, {
    this.transmisiones,
    this.alimentaciones,
    this.usos,
    this.conMotor = false,
  });

  final String id;

  /// `null`: cualquiera. Si la ficha no lo dice, no se muestra.
  final Set<Transmision>? transmisiones;
  final Set<Alimentacion>? alimentaciones;

  /// `null`: cualquier uso. Si no, basta con uno de ellos.
  final Set<Uso>? usos;

  /// No aplica a una moto eléctrica.
  final bool conMotor;
}

const _manuales = {Transmision.cadena, Transmision.correa, Transmision.cardan};

const List<Consejo> catalogo = [
  Consejo('presion'),
  Consejo('rueda_libre'),
  Consejo('filtro_aire', conMotor: true),
  Consejo('llenado', conMotor: true),
  Consejo('cadena_lubricar', transmisiones: {Transmision.cadena}),
  Consejo('cadena_holgura', transmisiones: {Transmision.cadena}),
  Consejo(
    'cadena_barro',
    transmisiones: {Transmision.cadena},
    usos: {Uso.destapado, Uso.lluvia},
  ),
  Consejo('correa', transmisiones: {Transmision.correa}),
  Consejo('cardan', transmisiones: {Transmision.cardan}),
  Consejo('variador', transmisiones: {Transmision.automatica}),
  Consejo(
    'carburador_quieta',
    alimentaciones: {Alimentacion.carburador},
    usos: {Uso.pocoUso},
  ),
  Consejo('bateria_quieta', usos: {Uso.pocoUso}),
  Consejo('carga', usos: {Uso.carga}),
  Consejo('lluvia', usos: {Uso.lluvia}),
  Consejo('costa', usos: {Uso.costa}),
  Consejo('ciudad_embrague', transmisiones: _manuales, usos: {Uso.ciudad}),
  Consejo('viaje', usos: {Uso.carretera}),
  Consejo('destapado', usos: {Uso.destapado}),
];

/// Las acciones de una alerta que tienen un consejo que las explica.
const consejoDeAccion = {
  'medir_presion_en_frio': 'presion',
  'revisar_filtro_aire': 'filtro_aire',
  'girar_rueda_libre': 'rueda_libre',
};

Consejo? consejoPorId(String id) =>
    catalogo.where((c) => c.id == id).firstOrNull;

/// Un consejo y lo que de la moto hizo que apareciera.
final class ConsejoParaMoto {
  const ConsejoParaMoto(
    this.consejo, {
    this.transmision,
    this.alimentacion,
    this.usos = const {},
  });
  final Consejo consejo;
  final Transmision? transmision;
  final Alimentacion? alimentacion;
  final Set<Uso> usos;

  bool get esGeneral =>
      transmision == null && alimentacion == null && usos.isEmpty;
}

final class ConsejosDeMoto {
  const ConsejosDeMoto(this.consejos, {required this.falta});
  final List<ConsejoParaMoto> consejos;

  /// Datos de la ficha que harían aparecer más consejos.
  final Set<FaltaParaConsejos> falta;
}

enum FaltaParaConsejos { transmision, alimentacion, uso }

ConsejosDeMoto consejosPara(Moto moto) {
  final falta = <FaltaParaConsejos>{};
  final consejos = <ConsejoParaMoto>[];
  for (final c in catalogo) {
    if (c.conMotor && moto.alimentacion == Alimentacion.electrica) continue;
    if (c.transmisiones case final t?) {
      if (moto.transmision == null) {
        falta.add(FaltaParaConsejos.transmision);
        continue;
      }
      if (!t.contains(moto.transmision)) continue;
    }
    if (c.alimentaciones case final a?) {
      if (moto.alimentacion == null) {
        falta.add(FaltaParaConsejos.alimentacion);
        continue;
      }
      if (!a.contains(moto.alimentacion)) continue;
    }
    final usos = c.usos == null
        ? const <Uso>{}
        : c.usos!.intersection(moto.usos);
    if (c.usos != null && usos.isEmpty) {
      if (moto.usos.isEmpty) falta.add(FaltaParaConsejos.uso);
      continue;
    }
    consejos.add(
      ConsejoParaMoto(
        c,
        transmision: c.transmisiones == null ? null : moto.transmision,
        alimentacion: c.alimentaciones == null ? null : moto.alimentacion,
        usos: usos,
      ),
    );
  }
  // Primero lo propio de esta moto; lo general, al final.
  final propios = [
    for (final c in consejos)
      if (!c.esGeneral) c,
  ];
  return ConsejosDeMoto([
    ...propios,
    for (final c in consejos)
      if (c.esGeneral) c,
  ], falta: falta);
}
