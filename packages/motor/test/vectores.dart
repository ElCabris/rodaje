import 'dart:convert';
import 'dart:io';

import 'package:motor/motor.dart';

/// Casos generados por `docs/verificacion/verificar_spec.py`.
final Map<String, Object?> vectores = _leer();

Map<String, Object?> _leer() {
  // `dart test` se ejecuta en packages/motor; el IDE puede usar la raíz.
  for (final base in ['../..', '.']) {
    final f = File('$base/docs/verificacion/vectores.json');
    if (f.existsSync()) {
      return jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
    }
  }
  throw StateError('No se encontró docs/verificacion/vectores.json');
}

Map<String, Object?> mapa(Object? o) => o! as Map<String, Object?>;
List<Map<String, Object?>> mapas(Object? o) =>
    (o! as List<Object?>).map(mapa).toList();
List<List<Object?>> filas(Object? o) =>
    (o! as List<Object?>).cast<List<Object?>>();
Fecha fecha(Object? o) => Fecha.leer(o! as String);

const saltos = {
  'none': EstadoSalto.ninguno,
  'estimated': EstadoSalto.estimado,
  'unknown': EstadoSalto.desconocido,
};
