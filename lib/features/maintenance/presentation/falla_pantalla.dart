import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/fotos.dart';
import '../../../core/widgets/avisos.dart';
import '../../../core/widgets/campos.dart';
import '../../../core/widgets/editor_fotos.dart';
import '../../../core/widgets/hallazgos.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_taller.dart';
import '../../../rutas.dart';
import '../../timeline/domain/registro.dart';
import '../domain/falla.dart';

/// Un problema de la moto, se haya arreglado o no. Con [id], corrige uno
/// guardado.
class FallaPantalla extends ConsumerStatefulWidget {
  const FallaPantalla({this.id, super.key});
  final String? id;

  @override
  ConsumerState<FallaPantalla> createState() => _FallaPantallaState();
}

class _FallaPantallaState extends ConsumerState<FallaPantalla> {
  final _sintoma = TextEditingController();
  final _odometro = TextEditingController();
  final _nota = TextEditingController();
  late final _controles = [_sintoma, _odometro, _nota];

  late Fecha _fecha = ref.read(hoyProvider)();
  var _gravedad = GravedadFalla.moderada;
  ParteDeMoto? _parte;
  var _fotos = <Foto>[];
  var _intentado = false;
  var _guardando = false;
  ({Registro registro, BorradorFalla datos})? _actual;

  @override
  void initState() {
    super.initState();
    if (widget.id case final id?) _cargar(id);
  }

  Future<void> _cargar(String id) async {
    final b = await (await ref.read(entornoProvider.future)).fallas.leer(id);
    if (!mounted) return;
    final r = ref
        .read(lineaProvider)
        .requireValue
        .firstWhere((r) => r.id == id);
    setState(() {
      _fecha = b.fecha;
      _sintoma.text = b.sintoma;
      _gravedad = b.gravedad;
      _parte = b.parte;
      if (b.lecturaM case final m?) {
        _odometro.text = Formato.exacto(metrosAKm(m));
      }
      _nota.text = b.nota ?? '';
      _fotos = b.fotos;
      _actual = (registro: r, datos: _borrador);
    });
  }

  @override
  void dispose() {
    for (final c in _controles) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _odometroIlegible =>
      _odometro.text.trim().isNotEmpty && leerGrande(_odometro.text) == null;

  BorradorFalla get _borrador => BorradorFalla(
    fecha: _fecha,
    sintoma: _sintoma.text,
    gravedad: _gravedad,
    parte: _parte,
    lecturaM: switch (leerGrande(_odometro.text)) {
      null => null,
      final leido => kmAMetros(leido.valor),
    },
    nota: _nota.text,
    fotos: _fotos,
  );

  RevisionFalla? _revisar() {
    final linea = ref.watch(lineaProvider).value;
    final tableros = ref.watch(tablerosProvider).value;
    if (linea == null || tableros == null) return null;
    return revisarFalla(
      _borrador,
      hoy: ref.watch(hoyProvider)(),
      linea: linea,
      tableros: tableros,
      actual: _actual,
    );
  }

  Future<void> _guardar(RevisionFalla? revision) async {
    setState(() => _intentado = true);
    if (revision == null || !revision.sePuedeGuardar || _odometroIlegible) {
      return;
    }
    if (!await confirmarAdvertencias(context, revision.advertencias)) return;
    if (!mounted) return;
    setState(() => _guardando = true);
    try {
      final t = Textos.of(context);
      final entorno = await ref.read(entornoProvider.future);
      final String aviso;
      final Deshacer deshacer;
      if (widget.id case final id?) {
        deshacer = await entorno.fallas.editar(id, _borrador, revision);
        aviso = t.cambioGuardado;
      } else {
        final id = await entorno.fallas.guardar(
          ref.read(motoActivaProvider).value!.id,
          _borrador,
          revision,
        );
        deshacer = () => entorno.bitacora.borrar(id, motivo: 'deshacer');
        aviso = t.fallaGuardada;
      }
      if (!mounted) return;
      avisarConDeshacer(context, aviso, deshacer);
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(_controles),
    builder: (context, _) => _formulario(context),
  );

  Widget _formulario(BuildContext context) {
    final t = Textos.of(context);
    if (widget.id != null && _actual == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final revision = _revisar();
    return PantallaFormulario(
      titulo: widget.id == null
          ? t.tipoFalla
          : t.corregirTipo(t.tipoFalla.toLowerCase()),
      boton: t.guardar,
      alConfirmar: _guardando ? null : () => _guardar(revision),
      porRevisar:
          _intentado &&
          (_odometroIlegible || !(revision?.sePuedeGuardar ?? false)),
      campos: [
        CampoTexto(
          control: _sintoma,
          etiqueta: t.quePasa,
          ayuda: t.quePasaAyuda,
          lineas: 2,
          error: _intentado && (revision?.faltaSintoma ?? false)
              ? t.obligatorio
              : null,
        ),
        DropdownButtonFormField<GravedadFalla>(
          initialValue: _gravedad,
          isExpanded: true,
          decoration: InputDecoration(labelText: t.gravedadFalla),
          items: [
            for (final g in GravedadFalla.values)
              DropdownMenuItem(value: g, child: Text(textoGravedad(t, g))),
          ],
          onChanged: (v) => setState(() => _gravedad = v!),
        ),
        DropdownButtonFormField<ParteDeMoto?>(
          initialValue: _parte,
          isExpanded: true,
          decoration: InputDecoration(labelText: t.parteDeMoto),
          items: [
            DropdownMenuItem(child: Text(t.noLoSe)),
            for (final p in ParteDeMoto.values)
              DropdownMenuItem(value: p, child: Text(textoParte(t, p))),
          ],
          onChanged: (v) => setState(() => _parte = v),
        ),
        CampoFecha(
          etiqueta: t.fecha,
          fecha: _fecha,
          hasta: ref.read(hoyProvider)(),
          alCambiar: (f) => setState(() => _fecha = f),
        ),
        CampoNumero(
          control: _odometro,
          etiqueta: t.odometroOpcional,
          leer: leerGrande,
          sufijo: 'km',
          ayuda: textoAvance(
            t,
            totalM: revision?.ubicacion.totalM,
            anteriorM: revision?.ubicacion.anteriorTotalM,
          ),
        ),
        if (revision != null && revision.hallazgos.isNotEmpty)
          ListaHallazgos(
            revision.hallazgos,
            alCambiarTablero: () => context.push(Rutas.cambioTablero),
          ),
        CampoTexto(control: _nota, etiqueta: t.nota, lineas: 3),
        EditorFotos(
          origen: ref.read(fotosProvider),
          fotos: _fotos,
          alCambiar: (f) => setState(() => _fotos = f),
        ),
      ],
    );
  }
}
