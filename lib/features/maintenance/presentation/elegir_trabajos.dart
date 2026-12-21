import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../composicion.dart';
import '../../../core/widgets/titulo_de_lista.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_taller.dart';
import '../../../rutas.dart';
import '../domain/intervencion.dart';

/// Lista de procedimientos con buscador. Devuelve los elegidos. Con [soloUno]
/// se cierra al tocar el primero.
class ElegirTrabajos extends ConsumerStatefulWidget {
  const ElegirTrabajos({
    this.elegidos = const {},
    this.soloUno = false,
    super.key,
  });
  final Set<String> elegidos;
  final bool soloUno;

  @override
  ConsumerState<ElegirTrabajos> createState() => _ElegirTrabajosState();
}

class _ElegirTrabajosState extends ConsumerState<ElegirTrabajos> {
  final _busqueda = TextEditingController();
  late final _elegidos = {...widget.elegidos};

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _marcar(String id, bool si) {
    if (widget.soloUno) {
      Navigator.pop(context, {id});
      return;
    }
    setState(() => si ? _elegidos.add(id) : _elegidos.remove(id));
  }

  Future<void> _crear(String nombre) async {
    final t = Textos.of(context);
    final accion = await showDialog<Accion>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(t.queSeLeHace(nombre)),
        children: [
          for (final a in Accion.values)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, a),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(textoAccion(t, a)),
              ),
            ),
        ],
      ),
    );
    if (accion == null || !mounted) return;
    final entorno = await ref.read(entornoProvider.future);
    final nuevo = await entorno.taller.crearProcedimiento(nombre, accion);
    if (!mounted) return;
    _busqueda.clear();
    _marcar(nuevo.id, true);
  }

  Widget _opcion(Textos t, Procedimiento p) {
    final titulo = Text(textoProcedimiento(t, p));
    return widget.soloUno
        ? ListTile(title: titulo, onTap: () => _marcar(p.id, true))
        : CheckboxListTile(
            value: _elegidos.contains(p.id),
            onChanged: (si) => _marcar(p.id, si!),
            title: titulo,
          );
  }

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final trabajos = ref.watch(trabajosProvider);
    final todos = trabajos?.todos ?? const <Procedimiento>[];
    // Lo ya elegido se ve siempre: si no, no se podría quitar.
    bool seOfrece(Procedimiento p) =>
        trabajos?.motivo(p.id) == null || widget.elegidos.contains(p.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.soloUno ? t.queToca : t.queSeHizo),
        actions: [
          if (!widget.soloUno)
            TextButton(
              onPressed: () => Navigator.pop(context, _elegidos),
              child: Text(t.listo),
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _busqueda,
        builder: (context, _) {
          final texto = _busqueda.text.trim();
          final clave = Repuesto(texto).clave;
          final hallados = [
            for (final p in todos)
              if (clave.isEmpty ||
                  Repuesto(textoProcedimiento(t, p)).clave.contains(clave))
                p,
          ];
          final ocultos = [
            for (final p in hallados)
              if (!seOfrece(p)) p,
          ];
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _busqueda,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: t.buscarTrabajo,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final p in hallados.where(seOfrece)) _opcion(t, p),
                    // Al buscarlo por su nombre aparece aunque esté oculto.
                    if (clave.isNotEmpty && ocultos.isNotEmpty) ...[
                      TituloDeLista(t.trabajosOcultos),
                      for (final p in ocultos) _opcion(t, p),
                    ],
                    if (clave.isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.add),
                        title: Text(t.crearTrabajo(texto)),
                        onTap: () => _crear(texto),
                      ),
                    if (clave.isEmpty && todos.isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.tune),
                        title: Text(t.trabajosDeLaMoto),
                        subtitle: Text(
                          ocultos.isEmpty
                              ? t.trabajosDeLaMotoDetalle
                              : t.trabajosOcultosN(ocultos.length),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(Rutas.trabajos),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
