import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/campos.dart';
import '../../../l10n/textos.g.dart';
import '../domain/cambio_tablero.dart';

/// Dos pasos: declarar el cambio y ver su efecto antes de aplicarlo.
class CambioTableroPantalla extends ConsumerStatefulWidget {
  const CambioTableroPantalla({super.key});

  @override
  ConsumerState<CambioTableroPantalla> createState() =>
      _CambioTableroPantallaState();
}

class _CambioTableroPantallaState extends ConsumerState<CambioTableroPantalla> {
  final _final = TextEditingController();
  final _inicial = TextEditingController(text: '0');
  final _distancia = TextEditingController();
  late Fecha _fecha = ref.read(hoyProvider)();
  var _motivo = MotivoTablero.reemplazo;
  var _salto = EstadoSalto.ninguno;
  var _intentado = false;
  var _guardando = false;
  PlanCambioTablero? _plan;

  @override
  void dispose() {
    _final.dispose();
    _inicial.dispose();
    _distancia.dispose();
    super.dispose();
  }

  int? _metros(TextEditingController c) => switch (leerGrande(c.text)) {
    null => null,
    final leido => kmAMetros(leido.valor),
  };

  CambioTablero? get _cambio {
    final fin = _metros(_final), inicio = _metros(_inicial);
    // Quien da la vuelta al contador no rueda sin tablero.
    final salto = _motivo == MotivoTablero.vueltaDelContador
        ? EstadoSalto.ninguno
        : _salto;
    final distancia = salto == EstadoSalto.estimado ? _metros(_distancia) : 0;
    if (fin == null || inicio == null || distancia == null) return null;
    return CambioTablero(
      fecha: _fecha,
      lecturaFinalM: fin,
      lecturaInicialM: inicio,
      salto: salto,
      saltoM: distancia,
      motivo: _motivo,
    );
  }

  void _continuar() {
    final cambio = _cambio;
    final linea = ref.read(lineaProvider).value;
    final tableros = ref.read(tablerosProvider).value;
    setState(() {
      _intentado = true;
      if (cambio == null || linea == null || tableros == null) return;
      _plan = planearCambioDeTablero(
        cambio: cambio,
        linea: linea,
        tableros: tableros,
      );
    });
  }

  Future<void> _aplicar() async {
    final t = Textos.of(context);
    final mensajero = ScaffoldMessenger.of(context);
    final moto = ref.read(motoActivaProvider).value!.id;
    setState(() => _guardando = true);
    try {
      final entorno = await ref.read(entornoProvider.future);
      await entorno.motos.cambiarTablero(moto, _plan!);
      mensajero.showSnackBar(SnackBar(content: Text(t.tableroCambiado)));
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Se observan aquí para que ya estén cargados al continuar.
    ref
      ..watch(lineaProvider)
      ..watch(tablerosProvider);
    final plan = _plan;
    return PopScope(
      canPop: plan == null,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) setState(() => _plan = null);
      },
      child: plan == null
          ? ListenableBuilder(
              listenable: Listenable.merge([_final, _inicial, _distancia]),
              builder: (context, _) => _formulario(context),
            )
          : _resumen(context, plan),
    );
  }

  Widget _formulario(BuildContext context) {
    final t = Textos.of(context);
    String? falta(TextEditingController c) =>
        _intentado && leerGrande(c.text) == null ? t.obligatorio : null;
    return PantallaFormulario(
      titulo: t.cambieElTablero,
      acciones: [_Paso(t.paso(1, 2))],
      boton: t.continuar,
      alConfirmar: _continuar,
      porRevisar: _intentado && _cambio == null,
      campos: [
        Text(t.queOcurrio),
        SegmentedButton(
          segments: [
            ButtonSegment(
              value: MotivoTablero.reemplazo,
              label: Text(t.motivoReemplazo),
            ),
            ButtonSegment(
              value: MotivoTablero.vueltaDelContador,
              label: Text(t.motivoVuelta),
            ),
          ],
          selected: {_motivo},
          onSelectionChanged: (s) => setState(() => _motivo = s.first),
        ),
        CampoFecha(
          etiqueta: t.fechaDelCambio,
          fecha: _fecha,
          hasta: ref.read(hoyProvider)(),
          alCambiar: (f) => setState(() => _fecha = f),
        ),
        CampoNumero(
          control: _final,
          etiqueta: t.ultimaLecturaViejo,
          leer: leerGrande,
          sufijo: 'km',
          error: falta(_final),
        ),
        CampoNumero(
          control: _inicial,
          etiqueta: t.lecturaInicialNuevo,
          leer: leerGrande,
          sufijo: 'km',
          error: falta(_inicial),
        ),
        if (_motivo == MotivoTablero.reemplazo) ...[
          RadioGroup<EstadoSalto>(
            groupValue: _salto,
            onChanged: (v) => setState(() => _salto = v!),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.rodasteSinTablero),
                for (final (valor, texto) in [
                  (EstadoSalto.ninguno, t.saltoNo),
                  (EstadoSalto.estimado, t.saltoEstimado),
                  (EstadoSalto.desconocido, t.saltoDesconocido),
                ])
                  RadioListTile(
                    value: valor,
                    title: Text(texto),
                    contentPadding: EdgeInsets.zero,
                  ),
              ],
            ),
          ),
          if (_salto == EstadoSalto.estimado)
            CampoNumero(
              control: _distancia,
              etiqueta: t.distanciaSinTablero,
              leer: leerGrande,
              sufijo: 'km',
              error: falta(_distancia),
            ),
          if (_salto == EstadoSalto.desconocido) Text(t.saltoDesconocidoAviso),
        ],
      ],
    );
  }

  Widget _resumen(BuildContext context, PlanCambioTablero plan) {
    final t = Textos.of(context);
    final estilo = Theme.of(context).textTheme;
    String texto(ConflictoTablero c) => switch (c) {
      ConflictoTablero.fechaAnteriorAlTableroActual => t.conflictoFechaAnterior,
      ConflictoTablero.finalMenorQueInicial => t.conflictoFinalMenor,
      ConflictoTablero.registrosSuperanLaFinal => t.conflictoSuperanFinal,
      ConflictoTablero.registrosMenoresQueLaInicial =>
        t.conflictoMenoresInicial,
      ConflictoTablero.lineaRetrocede => t.conflictoRetrocede,
    };
    return PantallaFormulario(
      titulo: t.cambieElTablero,
      acciones: [_Paso(t.paso(2, 2))],
      boton: t.confirmarCambio,
      alConfirmar: plan.aplicable && !_guardando ? _aplicar : null,
      campos: [
        if (plan.aplicable) ...[
          Text(
            t.resultadoCambio(Formato.km(plan.totalAlInstalarM)),
            style: estilo.titleMedium,
          ),
          Text(t.registrosQuePasan(plan.pasanAlNuevo.length)),
          if (plan.afectados.isNotEmpty)
            Text(t.distanciaRealCambia, style: estilo.titleSmall),
          for (final a in plan.afectados)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(Formato.fecha(a.registro.fecha)),
              subtitle: Text(
                t.antesYDespues(
                  Formato.km(a.registro.totalM!),
                  Formato.km(a.totalDespuesM),
                ),
              ),
            ),
        ] else ...[
          Row(
            spacing: 8,
            children: [
              Icon(Icons.block, color: Theme.of(context).colorScheme.error),
              Expanded(
                child: Text(t.noSePuedeAplicar, style: estilo.titleMedium),
              ),
            ],
          ),
          for (final MapEntry(key: c, value: registros)
              in plan.conflictos.entries) ...[
            Text(texto(c)),
            for (final r in registros)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(Formato.fecha(r.fecha)),
                subtitle: Text(Formato.km(r.lecturaM!)),
              ),
          ],
        ],
      ],
    );
  }
}

class _Paso extends StatelessWidget {
  const _Paso(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(right: 16), child: Text(texto));
}
