import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/avisos.dart';
import '../../../core/widgets/campos.dart';
import '../../../core/widgets/hallazgos.dart';
import '../../../l10n/textos.g.dart';
import '../../../rutas.dart';
import '../domain/registro.dart';
import '../domain/ubicar.dart';

/// Anota el odómetro sin ningún gasto. Con [id], corrige una lectura guardada.
class LecturaPantalla extends ConsumerStatefulWidget {
  const LecturaPantalla({this.id, super.key});
  final String? id;

  @override
  ConsumerState<LecturaPantalla> createState() => _LecturaPantallaState();
}

class _LecturaPantallaState extends ConsumerState<LecturaPantalla> {
  final _odometro = TextEditingController();
  late Fecha _fecha = ref.read(hoyProvider)();
  var _intentado = false;
  var _guardando = false;
  Registro? _actual;

  @override
  void initState() {
    super.initState();
    if (widget.id == null) return;
    final r = ref
        .read(lineaProvider)
        .requireValue
        .firstWhere((r) => r.id == widget.id);
    _actual = r;
    _fecha = r.fecha;
    _odometro.text = Formato.exacto(metrosAKm(r.lecturaM!));
  }

  @override
  void dispose() {
    _odometro.dispose();
    super.dispose();
  }

  Future<void> _guardar(Ubicacion? ubicacion) async {
    setState(() => _intentado = true);
    if (ubicacion == null || ubicacion.bloqueada || _guardando) return;
    if (!await confirmarAdvertencias(context, ubicacion.hallazgos)) return;
    if (!mounted) return;
    setState(() => _guardando = true);
    try {
      final entorno = await ref.read(entornoProvider.future);
      if (widget.id case final id?) {
        final deshacer = await entorno.bitacora.editarLectura(
          id,
          fecha: _fecha,
          ubicacion: ubicacion,
        );
        if (!mounted) return;
        avisarConDeshacer(context, Textos.of(context).cambioGuardado, deshacer);
        Navigator.pop(context);
        return;
      }
      final id = await entorno.bitacora.guardarLectura(
        motoId: ref.read(motoActivaProvider).value!.id,
        fecha: _fecha,
        ubicacion: ubicacion,
      );
      if (!mounted) return;
      avisarConDeshacer(
        context,
        Textos.of(context).registroGuardado,
        () => entorno.bitacora.borrar(id, motivo: 'deshacer'),
      );
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final linea = ref.watch(lineaProvider).value;
    final tableros = ref.watch(tablerosProvider).value;
    return ListenableBuilder(
      listenable: _odometro,
      builder: (context, _) {
        final leido = leerGrande(_odometro.text);
        final ubicacion = leido == null || linea == null || tableros == null
            ? null
            : ubicar(
                fecha: _fecha,
                lecturaM: kmAMetros(leido.valor),
                linea: linea,
                tableros: tableros,
                actual: _actual,
              );
        return PantallaFormulario(
          titulo: widget.id == null
              ? t.soloOdometro
              : t.corregirTipo(t.tipoLectura.toLowerCase()),
          boton: t.guardar,
          alConfirmar: _guardando ? null : () => _guardar(ubicacion),
          porRevisar: _intentado && (ubicacion?.bloqueada ?? true),
          campos: [
            CampoNumero(
              control: _odometro,
              etiqueta: t.odometro,
              leer: leerGrande,
              sufijo: 'km',
              autofoco: widget.id == null,
              ayuda: textoAvance(
                t,
                totalM: ubicacion?.totalM,
                anteriorM: ubicacion?.anteriorTotalM,
              ),
              error: _intentado && leido == null ? t.obligatorio : null,
            ),
            CampoFecha(
              etiqueta: t.fecha,
              fecha: _fecha,
              hasta: ref.read(hoyProvider)(),
              alCambiar: (f) => setState(() => _fecha = f),
            ),
            if (ubicacion != null && ubicacion.hallazgos.isNotEmpty)
              ListaHallazgos(
                ubicacion.hallazgos,
                alCambiarTablero: () => context.push(Rutas.cambioTablero),
              ),
          ],
        );
      },
    );
  }
}
