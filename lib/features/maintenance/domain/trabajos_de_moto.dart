import '../../garage/domain/moto.dart';
import 'intervencion.dart';

/// Por qué no se ofrece un trabajo.
enum MotivoOculto {
  /// La moto no lleva esa pieza, según su ficha.
  noLoLleva,

  /// Lo ocultó el usuario.
  elegido,
}

/// Con qué dato de la ficha un trabajo no aplica, cuando el propio trabajo no lo
/// dice en [Procedimiento.aplicaSi]. Son los que se publicaron sin condición.
const _noAplicaCon = {
  // En una automática el embrague es centrífugo y no se ajusta a mano.
  'clutch': {'final_drive=cvt', _electrica},
  'engine_oil': {_electrica},
  'oil_filter': {_electrica},
  'air_filter': {_electrica},
  'spark_plug': {_electrica},
  'valves': {_electrica},
  'fuel_filter': {_electrica},
};
const _electrica = 'fuel_system=electric';

/// Otros datos con los que sí aplica, además de [Procedimiento.aplicaSi].
const _tambienAplicaCon = {
  'drive_belt': {'final_drive=belt'},
  'gear_oil': {'final_drive=shaft'},
};

/// Si la moto lleva lo que se trabaja en [p]. Un dato que falta en la ficha no
/// oculta nada: mostrar de más es mejor que esconder un mantenimiento.
bool _loLleva(Procedimiento p, Moto moto) {
  final ficha = {
    'final_drive': moto.transmision?.codigo,
    'fuel_system': moto.alimentacion?.codigo,
  };
  bool cumple(String condicion) {
    final [dato, valor] = condicion.split('=');
    return ficha[dato] == valor;
  }

  if (p.aplicaSi case final condicion?) {
    final dato = condicion.split('=').first;
    final sirven = {condicion, ...?_tambienAplicaCon[p.codigo]};
    if (ficha[dato] != null && !sirven.any(cumple)) return false;
  }
  return !(_noAplicaCon[p.codigo] ?? const {}).any(cumple);
}

/// Los trabajos que se ofrecen para una moto y los que no.
final class TrabajosDeMoto {
  const TrabajosDeMoto._(this.todos, this._motivos);

  final List<Procedimiento> todos;
  final Map<String, MotivoOculto> _motivos;

  /// `null` si se ofrece.
  MotivoOculto? motivo(String procedimientoId) => _motivos[procedimientoId];

  List<Procedimiento> get visibles => [
    for (final p in todos)
      if (!_motivos.containsKey(p.id)) p,
  ];
  List<Procedimiento> get ocultos => [
    for (final p in todos)
      if (_motivos.containsKey(p.id)) p,
  ];
}

/// Reparte [todos]. Manda lo que decidió el usuario; después, lo que ya se hizo
/// o tiene un plan, porque entonces la moto sí lo lleva; y al final la ficha.
TrabajosDeMoto trabajosDe(
  Moto moto,
  List<Procedimiento> todos, {
  Map<String, bool> decisiones = const {},
  Set<String> usados = const {},
}) => TrabajosDeMoto._(todos, {
  for (final p in todos)
    p.id: ?switch (decisiones[p.id]) {
      true => null,
      false => MotivoOculto.elegido,
      null =>
        usados.contains(p.id) || _loLleva(p, moto)
            ? null
            : MotivoOculto.noLoLleva,
    },
});
