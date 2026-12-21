import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../avisos.dart';
import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../l10n/textos.g.dart';
import '../domain/recordatorio.dart';

/// Qué se recuerda y si además llega como notificación.
class AvisosPantalla extends ConsumerStatefulWidget {
  const AvisosPantalla({super.key});

  @override
  ConsumerState<AvisosPantalla> createState() => _AvisosPantallaState();
}

class _AvisosPantallaState extends ConsumerState<AvisosPantalla> {
  /// Android no deja mostrar notificaciones.
  var _bloqueados = false;

  @override
  void initState() {
    super.initState();
    _comprobar();
  }

  /// El permiso se pudo quitar desde los ajustes del teléfono.
  Future<void> _comprobar() async {
    final ajustes = await ref.read(ajustesDeAvisosProvider.future);
    if (!ajustes.enTelefono) return;
    final permitido = await ref.read(avisadorProvider).permitido();
    if (mounted) setState(() => _bloqueados = !permitido);
  }

  Future<void> _activar(bool activo) async {
    final avisos = (await ref.read(entornoProvider.future)).avisos;
    // El permiso se pide aquí, cuando se entiende para qué es.
    final permitido =
        !activo || await ref.read(avisadorProvider).pedirPermiso();
    await avisos.activarEnTelefono(activo && permitido);
    if (mounted) setState(() => _bloqueados = !permitido);
  }

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final ajustes = ref.watch(ajustesDeAvisosProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(t.avisos)),
      body: ajustes == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                SwitchListTile(
                  value: ajustes.enTelefono,
                  onChanged: _activar,
                  title: Text(t.avisosEnTelefono),
                  subtitle: Text(t.avisosEnTelefonoDetalle),
                ),
                if (_bloqueados)
                  ListTile(
                    leading: Icon(
                      Icons.notifications_off_outlined,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    title: Semantics(
                      liveRegion: true,
                      child: Text(t.avisosBloqueados),
                    ),
                  ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: DropdownButtonFormField<FrecuenciaRespaldo>(
                    initialValue: ajustes.respaldo.frecuencia,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: t.recordarRespaldo,
                      helperText: t.recordarRespaldoDetalle,
                      helperMaxLines: 3,
                    ),
                    items: [
                      for (final (valor, texto) in [
                        (FrecuenciaRespaldo.nunca, t.cadaNunca),
                        (FrecuenciaRespaldo.semana, t.cadaSemana),
                        (FrecuenciaRespaldo.mes, t.cadaMes),
                        (FrecuenciaRespaldo.trimestre, t.cadaTrimestre),
                      ])
                        DropdownMenuItem(value: valor, child: Text(texto)),
                    ],
                    onChanged: (v) async => (await ref.read(
                      entornoProvider.future,
                    )).avisos.cambiarFrecuencia(v!),
                  ),
                ),
                ListTile(
                  title: Text(switch (ajustes.respaldo.ultimo) {
                    null => t.sinRespaldo,
                    final f => t.ultimoRespaldo(Formato.fecha(f)),
                  }),
                ),
              ],
            ),
    );
  }
}
