import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/campos.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_moto.dart';
import '../../../rutas.dart';
import '../domain/moto.dart';

/// Alta de una moto o corrección de su ficha.
class FichaMotoPantalla extends ConsumerStatefulWidget {
  const FichaMotoPantalla({this.moto, this.esPrimera = false, super.key});

  /// `null` para crear una nueva.
  final Moto? moto;

  /// En el primer uso no hay a dónde volver.
  final bool esPrimera;

  @override
  ConsumerState<FichaMotoPantalla> createState() => _FichaMotoPantallaState();
}

class _FichaMotoPantallaState extends ConsumerState<FichaMotoPantalla> {
  late final _apodo = TextEditingController(text: widget.moto?.apodo);
  late final _marca = TextEditingController(text: widget.moto?.marca);
  late final _modelo = TextEditingController(text: widget.moto?.modelo);
  late final _anio = TextEditingController(text: widget.moto?.anio?.toString());
  late final _cilindraje = TextEditingController(
    text: widget.moto?.cilindrajeCc?.toString(),
  );
  late final _capacidad = TextEditingController(
    text: _enLitros(widget.moto?.capacidadMl),
  );
  late final _reserva = TextEditingController(
    text: _enLitros(widget.moto?.reservaMl),
  );
  final _odometro = TextEditingController();

  late Transmision? _transmision = widget.moto?.transmision;
  late Alimentacion? _alimentacion = widget.moto?.alimentacion;

  /// Los manuales dan el tanque en litros.
  var _unidad = UnidadVolumen.litro;
  var _intentado = false;
  var _guardando = false;

  static String? _enLitros(int? ml) => ml == null
      ? null
      : (ml / 1000)
            .toString()
            .replaceAll('.', ',')
            .replaceAll(RegExp(r',0$'), '');

  late final _controles = [
    _apodo,
    _marca,
    _modelo,
    _anio,
    _cilindraje,
    _capacidad,
    _reserva,
    _odometro,
  ];

  @override
  void dispose() {
    for (final c in _controles) {
      c.dispose();
    }
    super.dispose();
  }

  int? _ml(TextEditingController c) {
    final leido = leerCantidad(c.text);
    if (leido == null) return null;
    return (leido.valor * _unidad.ml).round();
  }

  FichaMoto get _ficha => FichaMoto(
    apodo: _apodo.text,
    marca: _marca.text,
    modelo: _modelo.text,
    anio: int.tryParse(_anio.text.trim()),
    cilindrajeCc: leerGrande(_cilindraje.text)?.valor.round(),
    capacidadMl: _ml(_capacidad),
    reservaMl: _ml(_reserva),
    transmision: _transmision,
    alimentacion: _alimentacion,
  );

  /// Escrito pero ilegible: guardar lo perdería sin avisar.
  bool get _hayIlegibles =>
      (_anio.text.trim().isNotEmpty &&
          int.tryParse(_anio.text.trim()) == null) ||
      (_cilindraje.text.trim().isNotEmpty &&
          leerGrande(_cilindraje.text) == null) ||
      [
        _capacidad,
        _reserva,
      ].any((c) => c.text.trim().isNotEmpty && leerCantidad(c.text) == null);

  bool get _completa =>
      _ficha.errores.isEmpty &&
      !_hayIlegibles &&
      (widget.moto != null || leerGrande(_odometro.text) != null);

  Future<void> _guardar() async {
    setState(() => _intentado = true);
    if (!_completa) return;
    final ficha = _ficha;
    final lectura = leerGrande(_odometro.text);
    final moto = widget.moto;
    setState(() => _guardando = true);
    try {
      final motos = (await ref.read(entornoProvider.future)).motos;
      if (moto == null) {
        await motos.crear(
          ficha,
          lecturaM: kmAMetros(lectura!.valor),
          fecha: ref.read(hoyProvider)(),
        );
      } else {
        await motos.corregir(moto.id, ficha);
      }
      // En el primer uso, tener una moto ya lleva a Inicio.
      if (mounted && !widget.esPrimera) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // Las marcas de error desaparecen al corregir, sin volver a guardar.
    listenable: Listenable.merge(_controles),
    builder: (context, _) => _formulario(context),
  );

  Widget _formulario(BuildContext context) {
    final t = Textos.of(context);
    final errores = _intentado ? _ficha.errores : const <CampoFicha>{};
    String? falta(CampoFicha c) => errores.contains(c) ? t.obligatorio : null;
    String? revisa(CampoFicha c) =>
        errores.contains(c) ? t.revisaEsteDato : null;
    final unidad = _unidad == UnidadVolumen.litro ? t.litros : t.galones;
    final esNueva = widget.moto == null;

    return PantallaFormulario(
      titulo: widget.esPrimera
          ? t.bienvenida
          : esNueva
          ? t.nuevaMoto
          : t.editarFicha,
      boton: t.guardar,
      alConfirmar: _guardando ? null : _guardar,
      porRevisar: _intentado && !_completa,
      campos: [
        if (widget.esPrimera) Text(t.bienvenidaDetalle),
        if (!esNueva) Text(t.editarFichaDetalle),
        CampoTexto(
          control: _apodo,
          etiqueta: t.apodo,
          ayuda: t.apodoAyuda,
          error: falta(CampoFicha.apodo),
        ),
        CampoTexto(
          control: _marca,
          etiqueta: t.marca,
          error: falta(CampoFicha.marca),
        ),
        CampoTexto(
          control: _modelo,
          etiqueta: t.modelo,
          error: falta(CampoFicha.modelo),
        ),
        if (esNueva)
          CampoNumero(
            control: _odometro,
            etiqueta: t.odometroActual,
            leer: leerGrande,
            sufijo: 'km',
            error: _intentado && leerGrande(_odometro.text) == null
                ? t.obligatorio
                : null,
          ),
        ExpansionTile(
          title: Text(t.masDatos),
          subtitle: Text(t.opcional),
          // Si se cierran, sus errores no se verían.
          initiallyExpanded: !esNueva,
          maintainState: true,
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          childrenPadding: const EdgeInsets.only(top: 8),
          children: [
            Column(
              spacing: 16,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CampoNumero(
                  control: _anio,
                  etiqueta: t.anio,
                  leer: leerCantidad,
                  error: revisa(CampoFicha.anio),
                ),
                CampoNumero(
                  control: _cilindraje,
                  etiqueta: t.cilindraje,
                  leer: leerGrande,
                  sufijo: 'cc',
                  error: revisa(CampoFicha.cilindraje),
                ),
                _Opciones(
                  etiqueta: t.transmision,
                  ayuda: t.transmisionAyuda,
                  valor: _transmision,
                  opciones: {
                    for (final x in Transmision.values)
                      x: textoTransmision(t, x),
                  },
                  alCambiar: (x) => setState(() => _transmision = x),
                ),
                _Opciones(
                  etiqueta: t.alimentacion,
                  valor: _alimentacion,
                  opciones: {
                    for (final x in Alimentacion.values)
                      x: textoAlimentacion(t, x),
                  },
                  alCambiar: (x) => setState(() => _alimentacion = x),
                ),
                SegmentedButton(
                  segments: [
                    ButtonSegment(
                      value: UnidadVolumen.litro,
                      label: Text(t.litros),
                    ),
                    ButtonSegment(
                      value: UnidadVolumen.galon,
                      label: Text(t.galones),
                    ),
                  ],
                  selected: {_unidad},
                  onSelectionChanged: (s) => setState(() => _unidad = s.first),
                ),
                CampoNumero(
                  control: _capacidad,
                  etiqueta: t.capacidadTanque,
                  leer: leerCantidad,
                  sufijo: unidad,
                  ayuda: t.capacidadAyuda,
                  error: revisa(CampoFicha.capacidad),
                ),
                CampoNumero(
                  control: _reserva,
                  etiqueta: t.reserva,
                  leer: leerCantidad,
                  sufijo: unidad,
                  ayuda: t.reservaAyuda,
                  error: revisa(CampoFicha.reserva),
                ),
              ],
            ),
          ],
        ),
        if (widget.esPrimera)
          TextButton.icon(
            onPressed: () => context.push(Rutas.respaldo),
            icon: const Icon(Icons.restore),
            label: Text(t.restaurarRespaldo),
          ),
      ],
    );
  }
}

/// Una lista en la que también se puede no saber.
class _Opciones<T extends Object> extends StatelessWidget {
  const _Opciones({
    required this.etiqueta,
    required this.valor,
    required this.opciones,
    required this.alCambiar,
    this.ayuda,
  });

  final String etiqueta;
  final String? ayuda;
  final T? valor;
  final Map<T, String> opciones;
  final ValueChanged<T?> alCambiar;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T?>(
    initialValue: valor,
    isExpanded: true,
    decoration: InputDecoration(
      labelText: etiqueta,
      helperText: ayuda,
      helperMaxLines: 3,
    ),
    items: [
      DropdownMenuItem(child: Text(Textos.of(context).noLoSe)),
      for (final MapEntry(:key, :value) in opciones.entries)
        DropdownMenuItem(value: key, child: Text(value)),
    ],
    onChanged: alCambiar,
  );
}
