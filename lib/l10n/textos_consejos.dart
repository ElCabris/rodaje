import '../features/garage/domain/moto.dart';
import '../features/tips/domain/consejos.dart';
import 'textos.g.dart';
import 'textos_moto.dart';

String textoUso(Textos t, Uso u) => switch (u) {
  Uso.ciudad => t.usoCiudad,
  Uso.carretera => t.usoCarretera,
  Uso.destapado => t.usoDestapado,
  Uso.lluvia => t.usoLluvia,
  Uso.costa => t.usoCosta,
  Uso.carga => t.usoCarga,
  Uso.pocoUso => t.usoPocoUso,
};

/// Título y texto. Un id desconocido no debería llegar aquí.
(String, String) textoConsejo(Textos t, String id) => switch (id) {
  'presion' => (t.consejoPresion, t.consejoPresionTexto),
  'rueda_libre' => (t.consejoRuedaLibre, t.consejoRuedaLibreTexto),
  'filtro_aire' => (t.consejoFiltroAire, t.consejoFiltroAireTexto),
  'llenado' => (t.consejoLlenado, t.consejoLlenadoTexto),
  'cadena_lubricar' => (t.consejoCadenaLubricar, t.consejoCadenaLubricarTexto),
  'cadena_holgura' => (t.consejoCadenaHolgura, t.consejoCadenaHolguraTexto),
  'cadena_barro' => (t.consejoCadenaBarro, t.consejoCadenaBarroTexto),
  'correa' => (t.consejoCorrea, t.consejoCorreaTexto),
  'cardan' => (t.consejoCardan, t.consejoCardanTexto),
  'variador' => (t.consejoVariador, t.consejoVariadorTexto),
  'carburador_quieta' => (
    t.consejoCarburadorQuieta,
    t.consejoCarburadorQuietaTexto,
  ),
  'bateria_quieta' => (t.consejoBateriaQuieta, t.consejoBateriaQuietaTexto),
  'carga' => (t.consejoCarga, t.consejoCargaTexto),
  'lluvia' => (t.consejoLluvia, t.consejoLluviaTexto),
  'costa' => (t.consejoCosta, t.consejoCostaTexto),
  'ciudad_embrague' => (t.consejoCiudadEmbrague, t.consejoCiudadEmbragueTexto),
  'viaje' => (t.consejoViaje, t.consejoViajeTexto),
  'destapado' => (t.consejoDestapado, t.consejoDestapadoTexto),
  _ => (id, ''),
};

/// Por qué aparece un consejo.
String textoPorQue(Textos t, ConsejoParaMoto c) {
  if (c.esGeneral) return t.porQueGeneral;
  return [
    if (c.transmision case final x?)
      t.porQueTransmision(textoTransmision(t, x).toLowerCase()),
    if (c.alimentacion case final x?)
      t.porQueAlimentacion(textoAlimentacion(t, x).toLowerCase()),
    if (c.usos.isNotEmpty)
      t.porQueUso(
        [
          for (final u in Uso.values)
            if (c.usos.contains(u)) textoUso(t, u).toLowerCase(),
        ].join(', '),
      ),
  ].join(' · ');
}
