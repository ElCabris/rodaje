import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../composicion.dart';
import '../../../l10n/textos.g.dart';
import '../../../rutas.dart';
import '../domain/cifrado.dart';

/// Cifrar la base en reposo. Las advertencias van antes del interruptor.
class CifradoPantalla extends ConsumerStatefulWidget {
  const CifradoPantalla({super.key});

  @override
  ConsumerState<CifradoPantalla> createState() => _CifradoPantallaState();
}

class _CifradoPantallaState extends ConsumerState<CifradoPantalla> {
  /// Hacia dónde va mientras trabaja: `true` si está cifrando.
  bool? _cifrando;

  Future<void> _cambiar({required bool cifrar}) async {
    final t = Textos.of(context);
    final mensajero = ScaffoldMessenger.of(context);
    final seguro = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: Text(cifrar ? t.cifrarPregunta : t.descifrarPregunta),
        content: Text(
          cifrar
              ? '${t.cifradoPerderClave}\n\n${t.cifradoFotos}'
              : t.descifrarDetalle,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: Text(t.cancelar),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: Text(cifrar ? t.cifrar : t.descifrar),
          ),
        ],
      ),
    );
    if (seguro != true || !mounted) return;
    setState(() => _cifrando = cifrar);
    final cifrado = ref.read(cifradoProvider);
    String mensaje;
    try {
      await (cifrar ? cifrado.activar() : cifrado.desactivar());
      mensaje = cifrar ? t.baseCifrada : t.baseDescifrada;
    } on Object {
      mensaje = t.cifradoFallo;
    }
    ref.invalidate(estadoCifradoProvider);
    if (mounted) setState(() => _cifrando = null);
    mensajero
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final estilo = Theme.of(context).textTheme;
    final estado = ref.watch(estadoCifradoProvider).value;
    final cifrando = _cifrando;
    return Scaffold(
      appBar: AppBar(title: Text(t.cifrado)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(t.cifradoExplicacion),
          const SizedBox(height: 16),
          for (final (icono, texto) in [
            (Icons.photo_outlined, t.cifradoFotos),
            (Icons.key_off_outlined, t.cifradoPerderClave),
            (Icons.backup_outlined, t.cifradoRespaldos),
          ])
            ListTile(
              leading: Icon(icono),
              title: Text(texto, style: estilo.bodyMedium),
              contentPadding: EdgeInsets.zero,
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => context.push(Rutas.respaldo),
              icon: const Icon(Icons.save_outlined),
              label: Text(t.hacerRespaldo),
            ),
          ),
          const Divider(height: 32),
          if (cifrando != null)
            Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(cifrando ? t.cifrando : t.descifrando)),
                ],
              ),
            )
          else
            SwitchListTile(
              value: estado == EstadoCifrado.cifrada,
              onChanged: estado == null || estado == EstadoCifrado.noDisponible
                  ? null
                  : (v) => _cambiar(cifrar: v),
              title: Text(t.cifrarLaBase),
              subtitle: Text(
                estado == EstadoCifrado.cifrada
                    ? t.cifradoActivado
                    : t.cifradoDesactivado,
              ),
              contentPadding: EdgeInsets.zero,
            ),
        ],
      ),
    );
  }
}
