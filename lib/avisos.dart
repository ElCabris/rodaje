import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'composicion.dart';
import 'core/avisos.dart';
import 'data/avisos/avisador_local.dart';
import 'features/settings/domain/recordatorio.dart';
import 'l10n/textos.g.dart';
import 'rutas.dart';

/// Los avisos se escriben fuera de las pantallas, donde no hay un contexto del
/// que tomar el idioma.
final _textos = lookupTextos(const Locale('es'));

final avisadorProvider = Provider<Avisador>(
  (_) => AvisadorLocal(_textos.canalDeAvisos),
);

final ajustesDeAvisosProvider = StreamProvider<AjustesDeAvisos>((ref) async* {
  yield* (await ref.watch(entornoProvider.future)).avisos.observar();
});

abstract final class _Id {
  static const respaldo = 1;
}

/// Lo que hay que notificar según los datos de ahora. `null` mientras cargan.
final avisosProvider = Provider<List<Aviso>?>((ref) {
  final ajustes = ref.watch(ajustesDeAvisosProvider).value;
  if (ajustes == null) return null;
  if (!ajustes.enTelefono) return const [];
  final hoy = ref.watch(hoyProvider)();
  return [
    if (ajustes.respaldo.proximoAviso(hoy) case final dia?)
      Aviso(
        id: _Id.respaldo,
        fecha: dia,
        titulo: _textos.avisoRespaldo,
        texto: _textos.avisoRespaldoDetalle,
        ruta: Rutas.respaldo,
      ),
  ];
});

/// Mantiene las notificaciones al día con los datos y abre la pantalla del
/// aviso que se toque. Vive mientras la app esté abierta.
final programadorProvider = Provider<void>((ref) {
  final avisador = ref.watch(avisadorProvider);
  List<Aviso>? programados;
  ref.listen(avisosProvider, fireImmediately: true, (_, avisos) async {
    if (avisos == null || listEquals(avisos, programados)) return;
    programados = avisos;
    try {
      await avisador.programar(avisos);
    } on Object catch (e) {
      // Sin avisos la app sigue sirviendo: lo pendiente también se ve dentro.
      debugPrint('No se pudieron programar los avisos: $e');
      programados = null;
    }
  });

  String? pendiente;
  void abrir() {
    if (pendiente == null || ref.read(etapaProvider) != Etapa.lista) return;
    final ruta = pendiente!;
    pendiente = null;
    // Después de que la app salga de la pantalla de carga.
    Timer.run(() => ref.read(rutasProvider).push<void>(ruta));
  }

  final toques = avisador.tocados.listen((ruta) {
    pendiente = ruta;
    abrir();
  });
  ref.listen(etapaProvider, (_, _) => abrir());
  ref.onDispose(toques.cancel);
});
