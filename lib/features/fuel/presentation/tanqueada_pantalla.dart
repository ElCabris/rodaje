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
import '../domain/consumo_de_moto.dart';
import '../domain/revisar.dart';
import '../domain/tanqueada.dart';

/// Captura rápida: odómetro, lo que pagaste y guardar. Con [id], corrige una
/// tanqueada guardada.
class TanqueadaPantalla extends ConsumerStatefulWidget {
  const TanqueadaPantalla({this.id, super.key});
  final String? id;

  @override
  ConsumerState<TanqueadaPantalla> createState() => _TanqueadaPantallaState();
}

class _TanqueadaPantallaState extends ConsumerState<TanqueadaPantalla> {
  final _odometro = TextEditingController();
  final _estacion = TextEditingController();
  final _nota = TextEditingController();
  final _valores = {
    for (final c in CampoTanqueada.values) c: TextEditingController(),
  };

  /// Los que mandan, del más antiguo al más reciente. Nunca más de dos: el
  /// tercero siempre se calcula.
  final _escritos = <CampoTanqueada>[];

  late Fecha _fecha = ref.read(hoyProvider)();
  var _unidad = UnidadVolumen.galon;
  var _completa = true;
  var _faltaAnterior = false;
  int? _nivel;
  var _fotos = <Foto>[];
  var _intentado = false;
  var _guardando = false;

  /// La que se corrige, con los datos que tenía.
  ({Registro registro, BorradorTanqueada datos})? _actual;

  /// La cantidad guardada y cómo se mostró. Mientras no se toque se conserva
  /// exacta, aunque en pantalla se vean tres decimales.
  ({String texto, UnidadVolumen unidad, int ml})? _cantidadGuardada;

  @override
  void initState() {
    super.initState();
    if (widget.id case final id?) {
      _cargar(id);
    } else {
      _proponerPrecio();
    }
  }

  Future<void> _cargar(String id) async {
    final entorno = await ref.read(entornoProvider.future);
    final fotos = await entorno.bitacora.fotos(id);
    if (!mounted) return;
    setState(() => _llenar(id, fotos));
  }

  void _llenar(String id, List<Foto> fotos) {
    final r = ref
        .read(lineaProvider)
        .requireValue
        .firstWhere((r) => r.id == id);
    final t = ref
        .read(tanqueadasProvider)
        .requireValue
        .firstWhere((t) => t.id == id);
    final b = borradorDe(t, nota: r.nota, fotos: fotos);
    _fotos = b.fotos;
    _fecha = b.fecha;
    _unidad = b.unidad;
    _completa = b.completa;
    _faltaAnterior = b.faltaAnterior;
    _nivel = b.nivelDespuesPct;
    _estacion.text = b.estacion ?? '';
    _nota.text = b.nota ?? '';
    if (b.lecturaM case final m?) {
      _odometro.text = Formato.exacto(metrosAKm(m));
    }
    for (final (campo, valor) in [
      (CampoTanqueada.cantidad, b.ml == null ? null : b.ml! / _unidad.ml),
      (
        CampoTanqueada.precio,
        b.precioUnitario == null ? null : deCentesimas(b.precioUnitario!),
      ),
      (CampoTanqueada.total, b.total == null ? null : deCentesimas(b.total!)),
    ]) {
      if (valor == null) continue;
      _valores[campo]!.text = Formato.exacto(valor);
      _escritos.add(campo);
    }
    if (b.ml case final ml?) {
      _cantidadGuardada = (
        texto: _valores[CampoTanqueada.cantidad]!.text,
        unidad: _unidad,
        ml: ml,
      );
    }
    _calcularElOtro();
    _actual = (registro: r, datos: _borrador);
  }

  /// Casi siempre se tanquea al mismo precio y en la misma unidad.
  Future<void> _proponerPrecio() async {
    final ultima = (await ref.read(tanqueadasProvider.future)).lastOrNull;
    if (!mounted || ultima == null || _escritos.isNotEmpty) return;
    setState(() {
      _unidad = ultima.unidad;
      if (ultima.precioUnitario == null) return;
      _valores[CampoTanqueada.precio]!.text = _enPesos(ultima.precioUnitario!);
      _escritos.add(CampoTanqueada.precio);
    });
  }

  @override
  void dispose() {
    for (final c in [_odometro, _estacion, _nota, ..._valores.values]) {
      c.dispose();
    }
    super.dispose();
  }

  static String _enPesos(int centesimas) =>
      Formato.numero(deCentesimas(centesimas));

  int? _leer(CampoTanqueada campo) {
    if (!_escritos.contains(campo)) return null;
    final texto = _valores[campo]!.text;
    if (campo == CampoTanqueada.cantidad) {
      final g = _cantidadGuardada;
      if (g != null && g.texto == texto && g.unidad == _unidad) return g.ml;
      final leido = leerCantidad(texto);
      return leido == null ? null : (leido.valor * _unidad.ml).round();
    }
    final leido = leerGrande(texto);
    return leido == null ? null : aCentesimas(leido.valor);
  }

  void _alEscribir(CampoTanqueada campo) => setState(() {
    _escritos.remove(campo);
    if (_valores[campo]!.text.trim().isNotEmpty) _escritos.add(campo);
    if (_escritos.length > 2) _escritos.removeAt(0);
    _calcularElOtro();
  });

  void _calcularElOtro() {
    final v = completarTanqueada(
      ml: _leer(CampoTanqueada.cantidad),
      precioUnitario: _leer(CampoTanqueada.precio),
      total: _leer(CampoTanqueada.total),
      unidad: _unidad,
    );
    for (final campo in CampoTanqueada.values) {
      if (_escritos.contains(campo)) continue;
      _valores[campo]!.text = v == null
          ? ''
          : switch (campo) {
              CampoTanqueada.cantidad => Formato.numero(
                v.ml / _unidad.ml,
                decimales: 3,
              ),
              CampoTanqueada.precio => _enPesos(v.precioUnitario),
              CampoTanqueada.total => _enPesos(v.total),
            };
    }
  }

  BorradorTanqueada get _borrador => BorradorTanqueada(
    fecha: _fecha,
    completa: _completa,
    lecturaM: switch (leerGrande(_odometro.text)) {
      null => null,
      final leido => kmAMetros(leido.valor),
    },
    ml: _leer(CampoTanqueada.cantidad),
    precioUnitario: _leer(CampoTanqueada.precio),
    total: _leer(CampoTanqueada.total),
    unidad: _unidad,
    faltaAnterior: _faltaAnterior,
    nivelDespuesPct: _nivel,
    estacion: _estacion.text,
    nota: _nota.text,
    fotos: _fotos,
  );

  /// Un odómetro ilegible no es lo mismo que uno vacío.
  bool get _odometroIlegible =>
      _odometro.text.trim().isNotEmpty && leerGrande(_odometro.text) == null;

  RevisionTanqueada? _revisar() {
    final linea = ref.watch(lineaProvider).value;
    final tableros = ref.watch(tablerosProvider).value;
    final previas = ref.watch(tanqueadasProvider).value;
    final moto = ref.watch(motoActivaProvider).value;
    if (linea == null || tableros == null || previas == null) return null;
    return revisarTanqueada(
      _borrador,
      hoy: ref.watch(hoyProvider)(),
      linea: linea,
      tableros: tableros,
      previas: previas,
      capacidadMl: moto?.capacidadMl,
      actual: _actual,
    );
  }

  Future<void> _guardar(RevisionTanqueada? revision) async {
    setState(() => _intentado = true);
    if (revision == null || !revision.sePuedeGuardar || _odometroIlegible) {
      return;
    }
    if (!await confirmarAdvertencias(context, revision.advertencias)) return;
    if (!mounted) return;
    setState(() => _guardando = true);
    try {
      final entorno = await ref.read(entornoProvider.future);
      if (widget.id case final id?) {
        final deshacer = await entorno.combustible.editar(
          id,
          _borrador,
          revision,
        );
        if (!mounted) return;
        avisarConDeshacer(context, Textos.of(context).cambioGuardado, deshacer);
        Navigator.pop(context);
        return;
      }
      final moto = ref.read(motoActivaProvider).value!;
      final tableros = ref.read(tablerosProvider).value!;
      final id = await entorno.combustible.guardar(
        moto.id,
        _borrador,
        revision,
      );
      final consumo = analizarConsumo(
        tanqueadas: await entorno.combustible.observar(moto.id).first,
        tableros: tableros,
        capacidadMl: moto.capacidadMl,
      );
      if (!mounted) return;
      avisarConDeshacer(
        context,
        _resultado(Textos.of(context), consumo, id),
        () => entorno.combustible.borrar(id, seOlvidoElDato: false),
      );
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  String _resultado(Textos t, ConsumoDeMoto c, String id) {
    final ventana = c.ventanas.where((v) => v.id == id).firstOrNull;
    final r = ventana?.rendimiento;
    if (r != null) {
      return t.resultadoVentana(
        Formato.numero(r.kmPorGalon, decimales: 1),
        Formato.km(ventana!.distanciaM),
      );
    }
    if (!_completa) return t.parcialGuardada;
    return c.falta == FaltaParaConsumo.otroTanqueLleno
        ? t.primerLleno
        : t.registroGuardado;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _odometro,
    builder: (context, _) => _formulario(context),
  );

  Widget _formulario(BuildContext context) {
    final t = Textos.of(context);
    if (widget.id != null && _actual == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final revision = _revisar();
    final faltan = _intentado && revision?.valores == null;
    final porUnidad = _unidad == UnidadVolumen.galon ? t.porGalon : t.porLitro;
    final calculado = _escritos.length < 2
        ? null
        : CampoTanqueada.values.firstWhere((c) => !_escritos.contains(c));

    Widget campo(CampoTanqueada c, String etiqueta, {String? sufijo}) =>
        CampoNumero(
          control: _valores[c]!,
          etiqueta: etiqueta,
          leer: c == CampoTanqueada.cantidad ? leerCantidad : leerGrande,
          prefijo: c == CampoTanqueada.cantidad ? null : r'$ ',
          sufijo: sufijo,
          ayuda: c == calculado ? t.calculado : null,
          error: faltan && !_escritos.contains(c) ? t.obligatorio : null,
          alCambiar: (_) => _alEscribir(c),
        );

    return PantallaFormulario(
      titulo: widget.id == null
          ? t.tipoTanqueada
          : t.corregirTipo(t.tipoTanqueada.toLowerCase()),
      boton: t.guardar,
      alConfirmar: _guardando ? null : () => _guardar(revision),
      porRevisar:
          _intentado &&
          (_odometroIlegible || !(revision?.sePuedeGuardar ?? false)),
      campos: [
        CampoNumero(
          control: _odometro,
          etiqueta: t.odometro,
          leer: leerGrande,
          sufijo: 'km',
          autofoco: widget.id == null,
          ayuda:
              textoAvance(
                t,
                totalM: revision?.ubicacion.totalM,
                anteriorM: revision?.ubicacion.anteriorTotalM,
              ) ??
              (_odometro.text.trim().isEmpty ? t.sinOdometroAviso : null),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(child: campo(CampoTanqueada.total, t.pagaste)),
            Expanded(
              child: campo(CampoTanqueada.precio, t.precio, sufijo: porUnidad),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(child: campo(CampoTanqueada.cantidad, t.cantidad)),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: SegmentedButton(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: UnidadVolumen.galon,
                    label: Text(t.galones),
                  ),
                  ButtonSegment(
                    value: UnidadVolumen.litro,
                    label: Text(t.litros),
                  ),
                ],
                selected: {_unidad},
                onSelectionChanged: (s) => setState(() {
                  _unidad = s.first;
                  _calcularElOtro();
                }),
              ),
            ),
          ],
        ),
        if (calculado == null) Text(t.escribeDos),
        if (revision != null && revision.hallazgos.isNotEmpty)
          ListaHallazgos(
            revision.hallazgos,
            alCambiarTablero: () => context.push(Rutas.cambioTablero),
          ),
        Text(t.llenasteElTanque),
        SegmentedButton(
          segments: [
            ButtonSegment(value: true, label: Text(t.lleno)),
            ButtonSegment(value: false, label: Text(t.parcial)),
          ],
          selected: {_completa},
          onSelectionChanged: (s) => setState(() => _completa = s.first),
        ),
        if (!_completa) ...[
          Text(t.nivelDespues),
          Wrap(
            spacing: 8,
            children: [
              for (final (pct, texto) in const [
                (25, '¼'),
                (50, '½'),
                (75, '¾'),
              ])
                ChoiceChip(
                  label: Text(texto),
                  selected: _nivel == pct,
                  onSelected: (si) => setState(() => _nivel = si ? pct : null),
                ),
            ],
          ),
        ],
        CheckboxListTile(
          value: _faltaAnterior,
          onChanged: (v) => setState(() => _faltaAnterior = v!),
          title: Text(t.olvideUnaAnterior),
          subtitle: _faltaAnterior ? Text(t.olvideUnaAnteriorDetalle) : null,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
        ),
        CampoFecha(
          etiqueta: t.fecha,
          fecha: _fecha,
          hasta: ref.read(hoyProvider)(),
          alCambiar: (f) => setState(() => _fecha = f),
        ),
        ExpansionTile(
          title: Text(t.masTanqueada),
          maintainState: true,
          initiallyExpanded:
              '${_estacion.text}${_nota.text}'.isNotEmpty || _fotos.isNotEmpty,
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          childrenPadding: const EdgeInsets.only(top: 8),
          children: [
            CampoTexto(control: _estacion, etiqueta: t.estacion),
            const SizedBox(height: 16),
            CampoTexto(control: _nota, etiqueta: t.nota, lineas: 3),
            const SizedBox(height: 16),
            EditorFotos(
              origen: ref.read(fotosProvider),
              fotos: _fotos,
              alCambiar: (f) => setState(() => _fotos = f),
            ),
          ],
        ),
      ],
    );
  }
}
