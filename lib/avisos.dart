import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:motor/motor.dart';

import 'composicion.dart';
import 'core/avisos.dart';
import 'core/formato.dart';
import 'data/avisos/avisador_local.dart';
import 'features/documents/domain/avisos_documentos.dart';
import 'features/documents/domain/documentos.dart';
import 'features/garage/domain/moto.dart';
import 'features/planner/domain/agenda.dart';
import 'features/settings/domain/recordatorio.dart';
import 'l10n/textos.g.dart';
import 'l10n/textos_taller.dart';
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
  static const motos = 100;
}

/// Lo que hay que notificar según los datos de ahora. `null` mientras cargan.
final avisosProvider = Provider<List<Aviso>?>((ref) {
  final ajustes = ref.watch(ajustesDeAvisosProvider).value;
  if (ajustes == null) return null;
  if (!ajustes.enTelefono) return const [];
  final hoy = ref.watch(hoyProvider)();
  final motos = ref.watch(motosProvider).value;
  final agendas = ref.watch(agendasProvider);
  final documentos = ref.watch(documentosDeTodasProvider).value;
  if (motos == null || agendas == null || documentos == null) return null;
  final perfil = ref.watch(perfilRegionalProvider);
  final deMotos = [
    for (final m in motos) ...[
      if (agendas[m.id] case final agenda?) ..._deLaMoto(m, agenda, hoy),
      ..._documentosDe(m, documentos, perfil, hoy),
    ],
  ]..sort((a, b) => a.fecha.compareTo(b.fecha));
  return [
    if (ajustes.respaldo.proximoAviso(hoy) case final dia?)
      Aviso(
        id: _Id.respaldo,
        fecha: dia,
        titulo: _textos.avisoRespaldo,
        texto: _textos.avisoRespaldoDetalle,
        ruta: Rutas.respaldo,
      ),
    // Los más próximos; el resto se programa al volver a abrir la app.
    for (final (i, a) in deMotos.take(_maximo).indexed)
      Aviso(
        id: _Id.motos + i,
        fecha: a.fecha,
        titulo: a.titulo,
        texto: a.texto,
        ruta: a.ruta,
      ),
  ];
});

const _maximo = 40;

typedef _DeMoto = ({Fecha fecha, String titulo, String texto, String ruta});

/// SOAT, tecnomecánica y los propios: compiten con los demás por el límite.
Iterable<_DeMoto> _documentosDe(
  Moto m,
  List<Documento> todos,
  PerfilRegional perfil,
  Fecha hoy,
) => [
  for (final a in avisosDeDocumentos(
    situacionLegal(
      [
        for (final d in todos)
          if (d.motoId == m.id) d,
      ],
      const [],
      perfil: perfil,
      hoy: hoy,
    ),
    hoy,
  ))
    (
      fecha: a.dia,
      titulo: _textos.avisoDocumento(m.apodo, a.nombre),
      texto: switch (a.motivo) {
        MotivoAvisoDocumento.vencido => _textos.avisoDocVencido(
          Formato.fecha(a.vence),
        ),
        _ => _textos.avisoDocVence(
          a.dia.diasHasta(a.vence),
          Formato.fecha(a.vence),
        ),
      },
      ruta: Rutas.deMoto(Rutas.documentos, m.id),
    ),
];

Iterable<_DeMoto> _deLaMoto(Moto m, Agenda agenda, Fecha hoy) sync* {
  for (final a in avisosDe(agenda, hoy)) {
    yield (
      fecha: a.dia,
      titulo: _textos.avisoMantenimiento(m.apodo),
      texto: [
        for (final (p, motivo) in a.planes)
          switch (motivo) {
            MotivoAviso.seAcerca => _textos.avisoSeAcerca,
            MotivoAviso.toca => _textos.avisoToca,
            MotivoAviso.vencido => _textos.avisoVencido,
          }(textoProcedimiento(_textos, p.plan.procedimiento)),
      ].join('\n'),
      ruta: Rutas.deMoto(Rutas.planes, m.id),
    );
  }
  if (cuandoPedirLectura(agenda, hoy) case final dia?) {
    yield (
      fecha: dia,
      titulo: _textos.avisoLectura(m.apodo),
      texto: _textos.avisoLecturaDetalle,
      ruta: Rutas.deMoto(Rutas.lectura, m.id),
    );
  }
}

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
    Timer.run(() async {
      final moto = Uri.parse(ruta).queryParameters['moto'];
      if (moto != null) {
        final entorno = await ref.read(entornoProvider.future);
        await entorno.motos.activar(moto);
      }
      unawaited(ref.read(rutasProvider).push<void>(ruta));
    });
  }

  final toques = avisador.tocados.listen((ruta) {
    pendiente = ruta;
    abrir();
  });
  ref.listen(etapaProvider, (_, _) => abrir());
  ref.onDispose(toques.cancel);
});
