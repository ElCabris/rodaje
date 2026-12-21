import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/avisos.dart';
import '../../../core/widgets/campos.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_planes.dart';
import '../../../l10n/textos_taller.dart';
import '../../../rutas.dart';
import '../domain/agenda.dart';
import '../domain/plan_de_moto.dart';

/// Cada cuánto toca algo y cuándo se hizo por última vez. Con [id], corrige un
/// plan guardado.
class PlanPantalla extends ConsumerStatefulWidget {
  const PlanPantalla({this.id, super.key});
  final String? id;

  @override
  ConsumerState<PlanPantalla> createState() => _PlanPantallaState();
}

class _PlanPantallaState extends ConsumerState<PlanPantalla> {
  final _km = TextEditingController();
  final _tiempo = TextEditingController();
  final _referencia = TextEditingController();
  final _baseKm = TextEditingController();
  late final _controles = [_km, _tiempo, _referencia, _baseKm];

  String? _procedimiento;
  var _unidad = UnidadTiempo.mes;
  var _combinacion = Combinacion.primero;
  var _delManual = false;
  Fecha? _baseFecha;
  var _intentado = false;
  var _guardando = false;
  late var _cargado = widget.id == null;

  /// Los datos pueden no estar listos si se llega desde una notificación.
  void _cargar(PlanDeMoto p, int? baseLectura) {
    _cargado = true;
    final r = p.regla;
    _procedimiento = p.procedimiento.id;
    if (r.intervaloM case final m?) _km.text = Formato.exacto(metrosAKm(m));
    if (r.lapso case final l?) {
      _tiempo.text = '${l.cantidad}';
      _unidad = l.unidad;
    }
    _combinacion = r.combinacion;
    _delManual = p.referencia != null;
    _referencia.text = p.referencia ?? '';
    _baseFecha = p.base?.fecha;
    if (baseLectura != null) {
      _baseKm.text = Formato.exacto(metrosAKm(baseLectura));
    }
  }

  @override
  void dispose() {
    for (final c in _controles) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _hayIlegibles =>
      [
        _km,
        _baseKm,
      ].any((c) => c.text.trim().isNotEmpty && leerGrande(c.text) == null) ||
      (_tiempo.text.trim().isNotEmpty && _cantidadTiempo == null);

  int? get _cantidadTiempo {
    final n = int.tryParse(_tiempo.text.trim());
    return n != null && n > 0 ? n : null;
  }

  int? _metros(TextEditingController c) => switch (leerGrande(c.text)) {
    null => null,
    final leido => kmAMetros(leido.valor),
  };

  BorradorPlan get _borrador => BorradorPlan(
    procedimientoId: _procedimiento,
    intervaloM: _metros(_km),
    lapso: _cantidadTiempo == null ? null : Lapso(_cantidadTiempo!, _unidad),
    combinacion: _combinacion,
    delManual: _delManual,
    referencia: _referencia.text,
    baseFecha: _baseFecha,
    baseLecturaM: _metros(_baseKm),
  );

  Future<void> _guardar(RevisionPlan revision) async {
    setState(() => _intentado = true);
    if (!revision.sePuedeGuardar || _hayIlegibles) return;
    setState(() => _guardando = true);
    try {
      final planes = (await ref.read(entornoProvider.future)).planes;
      final t = mounted ? Textos.of(context) : null;
      if (widget.id case final id?) {
        final deshacer = await planes.editar(id, _borrador, revision);
        if (!mounted) return;
        avisarConDeshacer(context, t!.cambioGuardado, deshacer);
      } else {
        final id = await planes.crear(
          ref.read(motoActivaProvider).value!.id,
          _borrador,
          revision,
        );
        if (!mounted) return;
        avisarConDeshacer(context, t!.planGuardado, () async {
          await planes.quitar(id);
        });
      }
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _quitar() async {
    final planes = (await ref.read(entornoProvider.future)).planes;
    final deshacer = await planes.quitar(widget.id!);
    if (!mounted) return;
    avisarConDeshacer(context, Textos.of(context).planQuitado, deshacer);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(_controles),
    builder: (context, _) => _formulario(context),
  );

  Widget _formulario(BuildContext context) {
    final t = Textos.of(context);
    final agenda = ref.watch(agendaActivaProvider);
    final linea = ref.watch(lineaProvider).value;
    final tableros = ref.watch(tablerosProvider).value;
    final procedimientos = ref.watch(procedimientosPorIdProvider);
    if (agenda == null || linea == null || tableros == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final actual = agenda.planes
        .where((p) => p.plan.id == widget.id)
        .firstOrNull;
    if (!_cargado) {
      if (actual != null) {
        // Rellenar los campos avisa a este mismo widget: no puede ser ahora.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _cargado) return;
          setState(
            () =>
                _cargar(actual.plan, lecturaDeBase(actual.plan.base, tableros)),
          );
        });
      }
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final hoy = ref.watch(hoyProvider)();
    final revision = revisarPlan(
      _borrador,
      hoy: hoy,
      linea: linea,
      tableros: tableros,
      ocupados: {
        for (final p in agenda.planes)
          if (p.plan.id != widget.id) p.plan.procedimiento.id,
      },
    );
    String? falta(FaltaEnPlan f, String texto) =>
        _intentado && revision.faltan.contains(f) ? texto : null;
    final elegido = procedimientos[_procedimiento];
    final titulos = Theme.of(context).textTheme.titleMedium;

    return PantallaFormulario(
      titulo: widget.id == null ? t.nuevoPlan : t.corregirPlan,
      boton: t.guardar,
      alConfirmar: _guardando ? null : () => _guardar(revision),
      porRevisar: _intentado && (!revision.sePuedeGuardar || _hayIlegibles),
      acciones: [
        if (widget.id != null)
          IconButton(
            tooltip: t.quitarPlan,
            onPressed: _quitar,
            icon: const Icon(Icons.delete_outline),
          ),
      ],
      campos: [
        InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: () async {
            final ids = await context.push<Set<String>>(Rutas.elegirTrabajo);
            if (ids != null) setState(() => _procedimiento = ids.single);
          },
          child: InputDecorator(
            isEmpty: elegido == null,
            decoration: InputDecoration(
              labelText: t.queToca,
              suffixIcon: const Icon(Icons.arrow_drop_down),
              errorText: revision.faltan.contains(FaltaEnPlan.repetido)
                  ? t.planRepetido
                  : falta(FaltaEnPlan.procedimiento, t.obligatorio),
            ),
            child: elegido == null
                ? null
                : Text(textoProcedimiento(t, elegido)),
          ),
        ),
        Text(t.cadaCuanto, style: titulos),
        Text(t.cadaCuantoDetalle),
        CampoNumero(
          control: _km,
          etiqueta: t.porKilometros,
          leer: leerGrande,
          sufijo: 'km',
          error: falta(FaltaEnPlan.intervalo, t.faltaIntervalo),
        ),
        TextField(
          controller: _tiempo,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: t.porTiempo,
            errorText: _tiempo.text.trim().isNotEmpty && _cantidadTiempo == null
                ? t.numeroEntero
                : null,
          ),
        ),
        DropdownButtonFormField<UnidadTiempo>(
          initialValue: _unidad,
          isExpanded: true,
          decoration: InputDecoration(labelText: t.unidadDeTiempo),
          items: [
            for (final u in UnidadTiempo.values)
              DropdownMenuItem(value: u, child: Text(textoUnidadTiempo(t, u))),
          ],
          onChanged: (v) => setState(() => _unidad = v!),
        ),
        if (_borrador.intervaloM != null && _borrador.lapso != null)
          DropdownButtonFormField<Combinacion>(
            initialValue: _combinacion,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.cuandoVence),
            items: [
              DropdownMenuItem(
                value: Combinacion.primero,
                child: Text(t.conLoPrimero),
              ),
              DropdownMenuItem(
                value: Combinacion.todos,
                child: Text(t.conAmbos),
              ),
            ],
            onChanged: (v) => setState(() => _combinacion = v!),
          ),
        SwitchListTile(
          value: _delManual,
          onChanged: (v) => setState(() => _delManual = v),
          title: Text(t.loDiceElManual),
          subtitle: Text(t.loDiceElManualDetalle),
          contentPadding: EdgeInsets.zero,
        ),
        if (_delManual)
          CampoTexto(
            control: _referencia,
            etiqueta: t.paginaDelManual,
            error: falta(FaltaEnPlan.referencia, t.obligatorio),
          ),
        Text(t.cuandoFueLaUltima, style: titulos),
        Text(_ultima(t, actual) ?? t.ultimaDetalle),
        CampoFecha(
          etiqueta: t.fechaOpcional,
          fecha: _baseFecha,
          hasta: hoy,
          alCambiar: (f) => setState(() => _baseFecha = f),
          alQuitar: () => setState(() => _baseFecha = null),
        ),
        CampoNumero(
          control: _baseKm,
          etiqueta: t.odometroOpcional,
          leer: leerGrande,
          sufijo: 'km',
          error: revision.faltan.contains(FaltaEnPlan.baseNoCuadra)
              ? t.baseNoCuadra
              : null,
        ),
      ],
    );
  }

  /// Si ya se registró en la app, esa es la que cuenta.
  String? _ultima(Textos t, PlanEnAgenda? actual) {
    final u = actual?.situacion.ultima;
    if (u?.registroId == null) return null;
    return t.ultimaRegistrada(
      [
        Formato.fecha(u!.fecha!),
        if (u.totalM != null) Formato.km(u.totalM!),
      ].join(' · '),
    );
  }
}
