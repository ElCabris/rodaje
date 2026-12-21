import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/fotos.dart';
import '../../../core/widgets/avisos.dart';
import '../../../core/widgets/campos.dart';
import '../../../core/widgets/hallazgos.dart';
import '../../../core/widgets/miniatura.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_taller.dart';
import '../../../rutas.dart';
import '../../timeline/domain/registro.dart';
import '../domain/intervencion.dart';
import '../domain/revisar_intervencion.dart';
import 'elegir_trabajos.dart';
import 'repuesto_pantalla.dart';

/// Un mantenimiento, una reparación o una revisión. Con [id], corrige una
/// guardada; con [trabajoId], empieza con ese trabajo ya puesto.
class IntervencionPantalla extends ConsumerStatefulWidget {
  const IntervencionPantalla({this.id, this.trabajoId, super.key});
  final String? id;
  final String? trabajoId;

  @override
  ConsumerState<IntervencionPantalla> createState() =>
      _IntervencionPantallaState();
}

class _IntervencionPantallaState extends ConsumerState<IntervencionPantalla> {
  final _descripcion = TextEditingController();
  final _manoDeObra = TextEditingController();
  final _odometro = TextEditingController();
  final _taller = TextEditingController();
  final _mecanico = TextEditingController();
  final _nota = TextEditingController();
  late final _controles = [
    _descripcion,
    _manoDeObra,
    _odometro,
    _taller,
    _mecanico,
    _nota,
  ];

  late Fecha _fecha = ref.read(hoyProvider)();
  var _tipo = TipoIntervencion.preventivo;
  late var _trabajos = [if (widget.trabajoId case final id?) Trabajo(id)];
  var _repuestos = <Repuesto>[];
  var _fotos = <Foto>[];
  var _intentado = false;
  var _guardando = false;
  var _agregandoFoto = false;
  ({Registro registro, BorradorIntervencion datos})? _actual;

  @override
  void initState() {
    super.initState();
    if (widget.id case final id?) _cargar(id);
  }

  Future<void> _cargar(String id) async {
    final b = await (await ref.read(entornoProvider.future)).taller.leer(id);
    if (!mounted) return;
    final r = ref
        .read(lineaProvider)
        .requireValue
        .firstWhere((r) => r.id == id);
    setState(() {
      _fecha = b.fecha;
      _tipo = b.tipo;
      _trabajos = b.trabajos;
      _repuestos = b.repuestos;
      _fotos = b.fotos;
      _descripcion.text = b.descripcion ?? '';
      if (b.manoDeObra case final x?) {
        _manoDeObra.text = Formato.exacto(deCentesimas(x));
      }
      if (b.lecturaM case final m?) {
        _odometro.text = Formato.exacto(metrosAKm(m));
      }
      _taller.text = b.taller ?? '';
      _mecanico.text = b.mecanico ?? '';
      _nota.text = b.nota ?? '';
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

  bool get _hayIlegibles => [
    _manoDeObra,
    _odometro,
  ].any((c) => c.text.trim().isNotEmpty && leerGrande(c.text) == null);

  BorradorIntervencion get _borrador => BorradorIntervencion(
    fecha: _fecha,
    tipo: _tipo,
    trabajos: _trabajos,
    repuestos: _repuestos,
    fotos: _fotos,
    manoDeObra: switch (leerGrande(_manoDeObra.text)) {
      null => null,
      final leido => aCentesimas(leido.valor),
    },
    lecturaM: switch (leerGrande(_odometro.text)) {
      null => null,
      final leido => kmAMetros(leido.valor),
    },
    taller: _taller.text,
    mecanico: _mecanico.text,
    descripcion: _descripcion.text,
    nota: _nota.text,
  );

  RevisionIntervencion? _revisar() {
    final linea = ref.watch(lineaProvider).value;
    final tableros = ref.watch(tablerosProvider).value;
    if (linea == null || tableros == null) return null;
    return revisarIntervencion(
      _borrador,
      hoy: ref.watch(hoyProvider)(),
      linea: linea,
      tableros: tableros,
      actual: _actual,
    );
  }

  Future<void> _guardar(RevisionIntervencion? revision) async {
    setState(() => _intentado = true);
    if (revision == null || !revision.sePuedeGuardar || _hayIlegibles) return;
    if (!await confirmarAdvertencias(context, revision.advertencias)) return;
    if (!mounted) return;
    setState(() => _guardando = true);
    try {
      final t = Textos.of(context);
      final entorno = await ref.read(entornoProvider.future);
      final String aviso;
      final Deshacer deshacer;
      if (widget.id case final id?) {
        deshacer = await entorno.taller.editar(id, _borrador, revision);
        aviso = t.cambioGuardado;
      } else {
        final id = await entorno.taller.guardar(
          ref.read(motoActivaProvider).value!.id,
          _borrador,
          revision,
        );
        deshacer = () => entorno.bitacora.borrar(id, motivo: 'deshacer');
        aviso = t.registroGuardado;
      }
      if (!mounted) return;
      avisarConDeshacer(context, aviso, deshacer);
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<T?> _abrir<T>(Widget pantalla) => Navigator.push<T>(
    context,
    MaterialPageRoute(fullscreenDialog: true, builder: (_) => pantalla),
  );

  Future<void> _elegirTrabajos() async {
    final ids = await _abrir<Set<String>>(
      ElegirTrabajos(elegidos: {for (final x in _trabajos) x.procedimientoId}),
    );
    if (ids == null) return;
    setState(
      () => _trabajos = [
        for (final x in _trabajos)
          if (ids.remove(x.procedimientoId)) x,
        for (final id in ids) Trabajo(id),
      ],
    );
  }

  Future<void> _anotarHallazgo(int i, String titulo) async {
    final actual = _trabajos[i];
    final texto = await showDialog<String>(
      context: context,
      builder: (_) => _DialogoHallazgo(titulo: titulo, texto: actual.hallazgo),
    );
    if (texto == null) return;
    setState(
      () => _trabajos = [..._trabajos]
        ..[i] = Trabajo(actual.procedimientoId, id: actual.id, hallazgo: texto),
    );
  }

  Future<void> _editarRepuesto([int? i]) async {
    final r = await _abrir<Repuesto>(
      RepuestoPantalla(repuesto: i == null ? null : _repuestos[i]),
    );
    if (r == null) return;
    setState(
      () => _repuestos = i == null
          ? [..._repuestos, r]
          : ([..._repuestos]..[i] = r),
    );
  }

  Future<void> _agregarFotos(Future<List<Foto>> Function(Fotos) pedir) async {
    final t = Textos.of(context);
    final avisos = ScaffoldMessenger.of(context);
    setState(() => _agregandoFoto = true);
    try {
      final nuevas = await pedir(ref.read(fotosProvider));
      if (!mounted) return;
      setState(() {
        for (final f in nuevas) {
          // La misma foto dos veces no aporta nada.
          if (_fotos.every((x) => x.sha256 != f.sha256)) {
            _fotos = [..._fotos, f];
          }
        }
      });
    } on Object catch (e) {
      avisos
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              e is FotoNoAdmitida ? t.fotoNoAdmitida : t.fotoFallida,
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _agregandoFoto = false);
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
    final titulos = Theme.of(context).textTheme.titleMedium;
    final total = _borrador.total;
    final faltaAlgo =
        _intentado &&
        (revision?.faltan.contains(FaltaEnIntervencion.queSeHizo) ?? false);

    return PantallaFormulario(
      titulo: widget.id == null
          ? t.tipoMantenimiento
          : t.corregirTipo(t.tipoMantenimiento.toLowerCase()),
      boton: t.guardar,
      alConfirmar: _guardando ? null : () => _guardar(revision),
      porRevisar:
          _intentado && (!(revision?.sePuedeGuardar ?? false) || _hayIlegibles),
      campos: [
        DropdownButtonFormField<TipoIntervencion>(
          initialValue: _tipo,
          isExpanded: true,
          decoration: InputDecoration(labelText: t.tipoIntervencion),
          items: [
            for (final x in TipoIntervencion.values)
              DropdownMenuItem(value: x, child: Text(textoTipo(t, x))),
          ],
          onChanged: (v) => setState(() => _tipo = v!),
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
          ayuda:
              textoAvance(
                t,
                totalM: revision?.ubicacion.totalM,
                anteriorM: revision?.ubicacion.anteriorTotalM,
              ) ??
              t.odometroParaPlanes,
        ),
        if (revision != null && revision.hallazgos.isNotEmpty)
          ListaHallazgos(
            revision.hallazgos,
            alCambiarTablero: () => context.push(Rutas.cambioTablero),
          ),
        Text(t.queSeHizo, style: titulos),
        ..._listaTrabajos(t),
        OutlinedButton.icon(
          onPressed: _elegirTrabajos,
          icon: const Icon(Icons.add),
          label: Text(t.agregarTrabajo),
        ),
        CampoTexto(
          control: _descripcion,
          etiqueta: t.descripcion,
          lineas: 2,
          error: faltaAlgo ? t.faltaQueSeHizo : null,
        ),
        Text(t.repuestos, style: titulos),
        for (final (i, r) in _repuestos.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(r.nombre),
            subtitle: _detalleRepuesto(t, r),
            trailing: IconButton(
              tooltip: t.quitar(r.nombre),
              icon: const Icon(Icons.close),
              onPressed: () =>
                  setState(() => _repuestos = [..._repuestos]..removeAt(i)),
            ),
            onTap: () => _editarRepuesto(i),
          ),
        OutlinedButton.icon(
          onPressed: _editarRepuesto,
          icon: const Icon(Icons.add),
          label: Text(t.agregarRepuesto),
        ),
        CampoNumero(
          control: _manoDeObra,
          etiqueta: t.manoDeObra,
          leer: leerGrande,
          prefijo: r'$ ',
          ayuda: t.manoDeObraAyuda,
        ),
        if (total != null)
          Text(
            t.totalTaller(Formato.dinero(total)),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        Text(t.fotos, style: titulos),
        Text(t.fotosDetalle),
        if (_fotos.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, f) in _fotos.indexed)
                Miniatura(
                  key: ValueKey(f.sha256),
                  ruta: ref.read(fotosProvider).ruta(f.sha256),
                  etiqueta: t.fotoN(i + 1),
                  alQuitar: () =>
                      setState(() => _fotos = [..._fotos]..removeAt(i)),
                ),
            ],
          ),
        if (_agregandoFoto) const LinearProgressIndicator(),
        OverflowBar(
          spacing: 8,
          overflowSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _agregandoFoto
                  ? null
                  : () => _agregarFotos((f) async => [?await f.tomar()]),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(t.tomarFoto),
            ),
            OutlinedButton.icon(
              onPressed: _agregandoFoto
                  ? null
                  : () => _agregarFotos((f) => f.elegir()),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(t.elegirFotos),
            ),
          ],
        ),
        ExpansionTile(
          title: Text(t.masTaller),
          maintainState: true,
          initiallyExpanded:
              '${_taller.text}${_mecanico.text}${_nota.text}'.isNotEmpty,
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          childrenPadding: const EdgeInsets.only(top: 8),
          children: _mas(t),
        ),
      ],
    );
  }

  Iterable<Widget> _listaTrabajos(Textos t) {
    final conocidos = ref.watch(procedimientosPorIdProvider);
    return [
      for (final (i, x) in _trabajos.indexed)
        if (conocidos[x.procedimientoId] case final p?)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(textoProcedimiento(t, p)),
            subtitle: Text(
              (x.hallazgo ?? '').isEmpty ? t.anotarHallazgo : x.hallazgo!,
            ),
            trailing: IconButton(
              tooltip: t.quitar(textoProcedimiento(t, p)),
              icon: const Icon(Icons.close),
              onPressed: () =>
                  setState(() => _trabajos = [..._trabajos]..removeAt(i)),
            ),
            onTap: () => _anotarHallazgo(i, textoProcedimiento(t, p)),
          ),
    ];
  }

  Widget? _detalleRepuesto(Textos t, Repuesto r) {
    final datos = [
      if (r.importe != null) Formato.dinero(r.importe!),
      if (r.cantidad != 1 || r.unidad != UnidadRepuesto.unidad)
        '${Formato.exacto(r.cantidad)} ${textoUnidad(t, r.unidad)}',
      if ((r.marca ?? '').trim().isNotEmpty) r.marca!,
      if (r.lado != null) textoLado(t, r.lado!),
    ];
    return datos.isEmpty ? null : Text(datos.join(' · '));
  }

  List<Widget> _mas(Textos t) {
    final talleres = ref.watch(talleresProvider).value ?? const <String>[];
    return [
      CampoTexto(control: _taller, etiqueta: t.taller),
      if (_taller.text.isEmpty && talleres.isNotEmpty)
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: 8,
            children: [
              for (final x in talleres.take(4))
                ActionChip(label: Text(x), onPressed: () => _taller.text = x),
            ],
          ),
        ),
      const SizedBox(height: 16),
      CampoTexto(
        control: _mecanico,
        etiqueta: t.mecanico,
        ayuda: t.mecanicoAyuda,
      ),
      const SizedBox(height: 16),
      CampoTexto(control: _nota, etiqueta: t.nota, lineas: 3),
    ];
  }
}

class _DialogoHallazgo extends StatefulWidget {
  const _DialogoHallazgo({required this.titulo, this.texto});
  final String titulo;
  final String? texto;

  @override
  State<_DialogoHallazgo> createState() => _DialogoHallazgoState();
}

class _DialogoHallazgoState extends State<_DialogoHallazgo> {
  late final _texto = TextEditingController(text: widget.texto);

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.titulo),
      content: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: TextField(
          controller: _texto,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: t.queSeEncontro,
            helperText: t.queSeEncontroAyuda,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.cancelar),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _texto.text.trim()),
          child: Text(t.listo),
        ),
      ],
    );
  }
}
