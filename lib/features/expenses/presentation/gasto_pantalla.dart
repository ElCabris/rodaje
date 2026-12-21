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
import '../../../rutas.dart';
import '../../timeline/domain/registro.dart';
import '../domain/gasto.dart';
import '../domain/revisar_gasto.dart';

/// Un gasto, una lavada o un aditivo. Cambia el detalle; el dinero es igual. Con
/// [id], corrige uno guardado.
class GastoPantalla extends ConsumerStatefulWidget {
  const GastoPantalla(this.tipo, {this.id, super.key});
  final TipoRegistro tipo;
  final String? id;

  @override
  ConsumerState<GastoPantalla> createState() => _GastoPantallaState();
}

class _GastoPantallaState extends ConsumerState<GastoPantalla> {
  final _importe = TextEditingController();
  final _odometro = TextEditingController();

  /// Tipo de lavado o producto, según lo que se anote.
  final _nombre = TextEditingController();
  final _cantidad = TextEditingController();
  final _descripcion = TextEditingController();
  final _nota = TextEditingController();
  late final _controles = [
    _importe,
    _odometro,
    _nombre,
    _cantidad,
    _descripcion,
    _nota,
  ];

  late Fecha _fecha = ref.read(hoyProvider)();
  late Fecha _desde = _fecha;
  late Fecha _hasta = _fecha.masMeses(12);
  String? _categoria;
  var _aplicadoA = AplicadoA.combustible;
  var _esReembolso = false;
  var _extraordinario = false;
  var _cubre = false;
  var _fotos = <Foto>[];
  var _intentado = false;
  var _guardando = false;
  ({Registro registro, BorradorGasto datos})? _actual;

  @override
  void initState() {
    super.initState();
    if (widget.id case final id?) _cargar(id);
  }

  Future<void> _cargar(String id) async {
    final b = await (await ref.read(entornoProvider.future)).gastos.leer(id);
    if (!mounted) return;
    final r = ref
        .read(lineaProvider)
        .requireValue
        .firstWhere((r) => r.id == id);
    setState(() {
      _fecha = b.fecha;
      _importe.text = Formato.exacto(deCentesimas(b.importe!));
      if (b.lecturaM case final m?) {
        _odometro.text = Formato.exacto(metrosAKm(m));
      }
      switch (b.detalle) {
        case GastoGeneral(:final categoria):
          _categoria = categoria;
        case Lavada(:final tipoLavado):
          _nombre.text = tipoLavado;
        case Aditivo(:final producto, :final aplicadoA, :final cantidadMl):
          _nombre.text = producto;
          _aplicadoA = aplicadoA;
          if (cantidadMl != null) _cantidad.text = Formato.exacto(cantidadMl);
      }
      _descripcion.text = b.descripcion ?? '';
      _nota.text = b.nota ?? '';
      _fotos = b.fotos;
      _esReembolso = b.esReembolso;
      _extraordinario = !b.recurrente;
      _cubre = b.cubre != null;
      _desde = b.cubre?.desde ?? _fecha;
      _hasta = b.cubre?.hasta ?? _fecha.masMeses(12);
      _actual = (registro: r, datos: _borrador);
    });
  }

  bool get _hayMas =>
      '${_descripcion.text}${_nota.text}'.isNotEmpty ||
      _fotos.isNotEmpty ||
      _esReembolso ||
      _extraordinario ||
      _cubre;

  @override
  void dispose() {
    for (final c in _controles) {
      c.dispose();
    }
    super.dispose();
  }

  bool _ilegible(TextEditingController c, NumeroLeido? Function(String) leer) =>
      c.text.trim().isNotEmpty && leer(c.text) == null;

  bool get _hayIlegibles =>
      _ilegible(_odometro, leerGrande) || _ilegible(_cantidad, leerCantidad);

  bool get _periodoAlReves => _cubre && _hasta <= _desde;

  BorradorGasto get _borrador => BorradorGasto(
    fecha: _fecha,
    detalle: switch (widget.tipo) {
      TipoRegistro.lavada => Lavada(_nombre.text),
      TipoRegistro.aditivo => Aditivo(
        _nombre.text,
        _aplicadoA,
        cantidadMl: leerCantidad(_cantidad.text)?.valor.round(),
      ),
      _ => GastoGeneral(_categoria ?? ''),
    },
    importe: switch (leerGrande(_importe.text)) {
      null => null,
      final leido => aCentesimas(leido.valor),
    },
    lecturaM: switch (leerGrande(_odometro.text)) {
      null => null,
      final leido => kmAMetros(leido.valor),
    },
    esReembolso: _esReembolso,
    recurrente: !_extraordinario,
    cubre: _cubre && !_periodoAlReves ? Periodo(_desde, _hasta) : null,
    descripcion: _descripcion.text,
    nota: _nota.text,
    fotos: _fotos,
  );

  RevisionGasto? _revisar() {
    final linea = ref.watch(lineaProvider).value;
    final tableros = ref.watch(tablerosProvider).value;
    if (linea == null || tableros == null) return null;
    return revisarGasto(
      _borrador,
      hoy: ref.watch(hoyProvider)(),
      linea: linea,
      tableros: tableros,
      actual: _actual,
    );
  }

  bool _sePuedeGuardar(RevisionGasto? r) =>
      (r?.sePuedeGuardar ?? false) && !_hayIlegibles && !_periodoAlReves;

  Future<void> _guardar(RevisionGasto? revision) async {
    setState(() => _intentado = true);
    if (revision == null || !_sePuedeGuardar(revision)) return;
    if (!await confirmarAdvertencias(context, revision.advertencias)) return;
    if (!mounted) return;
    setState(() => _guardando = true);
    try {
      final entorno = await ref.read(entornoProvider.future);
      if (widget.id case final id?) {
        final deshacer = await entorno.gastos.editar(id, _borrador, revision);
        if (!mounted) return;
        avisarConDeshacer(context, Textos.of(context).cambioGuardado, deshacer);
        Navigator.pop(context);
        return;
      }
      final id = await entorno.gastos.guardar(
        ref.read(motoActivaProvider).value!.id,
        _borrador,
        revision,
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
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(_controles),
    builder: (context, _) => _formulario(context),
  );

  Widget _formulario(BuildContext context) {
    final t = Textos.of(context);
    if (widget.id != null && _actual == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final tipo = switch (widget.tipo) {
      TipoRegistro.lavada => t.tipoLavada,
      TipoRegistro.aditivo => t.tipoAditivo,
      _ => t.tipoGasto,
    };
    final revision = _revisar();
    String? falta(FaltaEnGasto f) =>
        _intentado && (revision?.faltan.contains(f) ?? false)
        ? t.obligatorio
        : null;

    return PantallaFormulario(
      titulo: widget.id == null ? tipo : t.corregirTipo(tipo.toLowerCase()),
      boton: t.guardar,
      alConfirmar: _guardando ? null : () => _guardar(revision),
      porRevisar: _intentado && !_sePuedeGuardar(revision),
      campos: [
        CampoNumero(
          control: _importe,
          etiqueta: t.cuantoFue,
          leer: leerGrande,
          prefijo: r'$ ',
          autofoco: widget.id == null,
          ayuda: t.ceroSiFueGratis,
          error: falta(FaltaEnGasto.importe),
        ),
        ..._detalle(t, falta),
        CampoFecha(
          etiqueta: t.fecha,
          fecha: _fecha,
          hasta: ref.read(hoyProvider)(),
          alCambiar: (f) => setState(() {
            // Lo que cubre suele empezar el día que se paga.
            if (_desde == _fecha) {
              _desde = f;
              _hasta = f.masMeses(12);
            }
            _fecha = f;
          }),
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
        ExpansionTile(
          title: Text(t.masGasto),
          maintainState: true,
          initiallyExpanded: _hayMas,
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          childrenPadding: const EdgeInsets.only(top: 8),
          children: _mas(t),
        ),
      ],
    );
  }

  List<Widget> _detalle(Textos t, String? Function(FaltaEnGasto) falta) =>
      switch (widget.tipo) {
        TipoRegistro.lavada => [
          CampoTexto(
            control: _nombre,
            etiqueta: t.tipoDeLavado,
            error: falta(FaltaEnGasto.tipoDeLavado),
          ),
        ],
        TipoRegistro.aditivo => [
          CampoTexto(
            control: _nombre,
            etiqueta: t.producto,
            error: falta(FaltaEnGasto.producto),
          ),
          DropdownButtonFormField<AplicadoA>(
            initialValue: _aplicadoA,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.aplicadoA),
            items: [
              for (final (valor, texto) in [
                (AplicadoA.combustible, t.aplicadoCombustible),
                (AplicadoA.aceite, t.aplicadoAceite),
                (AplicadoA.refrigerante, t.aplicadoRefrigerante),
                (AplicadoA.otro, t.aplicadoOtro),
              ])
                DropdownMenuItem(value: valor, child: Text(texto)),
            ],
            onChanged: (v) => setState(() => _aplicadoA = v!),
          ),
          CampoNumero(
            control: _cantidad,
            etiqueta: t.cantidadOpcional,
            leer: leerCantidad,
            sufijo: 'ml',
          ),
        ],
        _ => [
          DropdownButtonFormField<String>(
            initialValue: _categoria,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: t.categoria,
              errorText: falta(FaltaEnGasto.categoria),
            ),
            items: [
              for (final c
                  in ref.watch(categoriasProvider).value ??
                      const <CategoriaGasto>[])
                if (!categoriasReservadas.contains(c.codigo))
                  DropdownMenuItem(value: c.codigo, child: Text(c.nombre)),
            ],
            onChanged: (v) => setState(() => _categoria = v),
          ),
        ],
      };

  List<Widget> _mas(Textos t) => [
    CampoTexto(control: _descripcion, etiqueta: t.descripcion),
    const SizedBox(height: 16),
    CampoTexto(control: _nota, etiqueta: t.nota, lineas: 3),
    const SizedBox(height: 16),
    EditorFotos(
      origen: ref.read(fotosProvider),
      fotos: _fotos,
      alCambiar: (f) => setState(() => _fotos = f),
    ),
    const SizedBox(height: 8),
    SwitchListTile(
      value: _cubre,
      onChanged: (v) => setState(() => _cubre = v),
      title: Text(t.cubreUnPeriodo),
      subtitle: Text(t.cubreUnPeriodoDetalle),
      contentPadding: EdgeInsets.zero,
    ),
    if (_cubre) ...[
      const SizedBox(height: 8),
      CampoFecha(
        etiqueta: t.cubreDesde,
        fecha: _desde,
        alCambiar: (f) => setState(() => _desde = f),
      ),
      const SizedBox(height: 16),
      CampoFecha(
        etiqueta: t.cubreHasta,
        fecha: _hasta,
        error: _periodoAlReves ? t.periodoAlReves : null,
        alCambiar: (f) => setState(() => _hasta = f),
      ),
    ],
    SwitchListTile(
      value: _esReembolso,
      onChanged: (v) => setState(() => _esReembolso = v),
      title: Text(t.esReembolso),
      subtitle: Text(t.esReembolsoDetalle),
      contentPadding: EdgeInsets.zero,
    ),
    SwitchListTile(
      value: _extraordinario,
      onChanged: (v) => setState(() => _extraordinario = v),
      title: Text(t.esExtraordinario),
      subtitle: Text(t.esExtraordinarioDetalle),
      contentPadding: EdgeInsets.zero,
    ),
  ];
}
