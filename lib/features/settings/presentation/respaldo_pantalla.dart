import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../l10n/textos.g.dart';
import '../../../rutas.dart';
import '../domain/respaldo.dart';

const _largoMinimo = 8;

String _textoError(Textos t, Object error) => switch (error) {
  NoEsRespaldo() => t.errorNoEsRespaldo,
  ContrasenaErrada() || FaltaContrasena() => t.errorContrasena,
  RespaldoMasNuevo() => t.errorRespaldoNuevo,
  RespaldoDanado(:final motivo) => t.errorRespaldoDanado(motivo),
  _ => t.errorRespaldoOtro,
};

class RespaldoPantalla extends ConsumerStatefulWidget {
  const RespaldoPantalla({super.key});

  @override
  ConsumerState<RespaldoPantalla> createState() => _RespaldoPantallaState();
}

class _RespaldoPantallaState extends ConsumerState<RespaldoPantalla> {
  final _clave = TextEditingController();
  final _repetida = TextEditingController();
  var _sinCifrar = false;
  var _intentado = false;

  /// Hay una operación en curso, aunque esté esperando una respuesta.
  var _ocupado = false;

  /// La app está trabajando de verdad.
  var _trabajando = false;

  /// Qué paso va, de cuáles, y junto a qué botón decirlo.
  EtapaRespaldo? _etapa;
  var _pasos = const <EtapaRespaldo>[];
  var _creando = false;

  void _avanzar(EtapaRespaldo etapa) {
    if (mounted) setState(() => _etapa = etapa);
  }

  /// Qué falló, junto al botón que lo causó.
  String? _errorAlCrear, _errorAlRestaurar;

  @override
  void dispose() {
    _clave.dispose();
    _repetida.dispose();
    super.dispose();
  }

  void _avisar(String texto) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));

  /// Bloquea los botones mientras dura. Devuelve el error, si lo hubo.
  Future<String?> _ocupar(Future<void> Function() tarea) async {
    setState(() {
      _ocupado = true;
      _errorAlCrear = _errorAlRestaurar = null;
    });
    try {
      await tarea();
      return null;
    } on Object catch (e) {
      return mounted ? _textoError(Textos.of(context), e) : null;
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<T> _trabajar<T>(Future<T> trabajo) async {
    setState(() => _trabajando = true);
    try {
      return await trabajo;
    } finally {
      if (mounted) {
        setState(() {
          _trabajando = false;
          _etapa = null;
        });
      }
    }
  }

  Future<void> _crear() async {
    final t = Textos.of(context);
    if (_sinCifrar) {
      final si = await _preguntar(
        titulo: t.sinCifrarPregunta,
        texto: t.sinCifrarAviso,
        si: t.crearSinCifrar,
      );
      if (!si) return;
    } else {
      setState(() => _intentado = true);
      if (_clave.text.length < _largoMinimo || _clave.text != _repetida.text) {
        return;
      }
    }
    _creando = true;
    _pasos = [
      EtapaRespaldo.leer,
      EtapaRespaldo.fotos,
      if (_sinCifrar) EtapaRespaldo.armar else EtapaRespaldo.cifrar,
      EtapaRespaldo.comprobar,
    ];
    final error = await _ocupar(() async {
      final guardado = await _trabajar(
        ref
            .read(respaldosProvider)
            .exportar(
              contrasena: _sinCifrar ? null : _clave.text,
              alAvanzar: _avanzar,
            ),
      );
      if (!guardado || !mounted) return;
      _clave.clear();
      _repetida.clear();
      setState(() => _intentado = false);
      _avisar(t.respaldoGuardado);
    });
    if (mounted) setState(() => _errorAlCrear = error);
  }

  Future<void> _restaurar() async {
    _creando = false;
    _pasos = const [
      EtapaRespaldo.abrir,
      EtapaRespaldo.cargar,
      EtapaRespaldo.revisar,
      EtapaRespaldo.reemplazar,
    ];
    final error = await _ocupar(_elegirYReemplazar);
    if (mounted) setState(() => _errorAlRestaurar = error);
  }

  Future<void> _elegirYReemplazar() async {
    final t = Textos.of(context);
    final respaldos = ref.read(respaldosProvider);
    final archivo = await respaldos.elegirArchivo();
    if (archivo == null) return;

    RestauracionLista? lista;
    String? contrasena, error;
    while (lista == null) {
      try {
        lista = await _trabajar(
          respaldos.preparar(
            archivo,
            contrasena: contrasena,
            alAvanzar: _avanzar,
          ),
        );
      } on FaltaContrasena {
        error = null;
      } on ContrasenaErrada catch (e) {
        error = _textoError(t, e);
      }
      if (lista != null) break;
      if (!mounted) return;
      contrasena = await showDialog<String>(
        context: context,
        builder: (_) => _PedirContrasena(error: error),
      );
      if (contrasena == null) return;
    }
    if (!mounted) return lista.descartar();

    final si = await _preguntar(
      titulo: t.respaldoDel(
        Formato.fecha(Fecha.deInstante(lista.resumen.creado.toLocal())),
      ),
      texto: _resumen(t, lista.resumen),
      si: t.reemplazar,
    );
    if (!si) return lista.descartar();
    _avanzar(EtapaRespaldo.reemplazar);
    await _trabajar(respaldos.aplicar(lista));
    if (!mounted) return;
    _avisar(t.respaldoRestaurado);
    context.go(Rutas.inicio);
  }

  String _resumen(Textos t, ResumenRespaldo r) => [
    if (r.motos.isEmpty) t.respaldoVacio else r.motos.join(', '),
    t.registrosEntre(
      r.registros,
      r.desde == null ? '' : Formato.fecha(r.desde!),
      r.hasta == null ? '' : Formato.fecha(r.hasta!),
    ),
    if (r.fotos > 0) t.fotosEnRespaldo(r.fotos),
    if (r.fotosFaltantes.isNotEmpty)
      t.fotosFaltantes(
        r.fotosFaltantes.length,
        r.fotosFaltantes.toSet().map(Formato.fecha).join(', '),
      ),
    '',
    t.reemplazaTodo,
  ].join('\n');

  Future<bool> _preguntar({
    required String titulo,
    required String texto,
    required String si,
  }) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(titulo),
        content: Text(texto),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(Textos.of(context).cancelar),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(si),
          ),
        ],
      ),
    );
    return r ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final titulos = Theme.of(context).textTheme.titleMedium;
    final hayMoto = ref.watch(motoActivaProvider).value != null;
    return PopScope(
      // Salir a mitad de una restauración dejaría la pantalla sin respuesta.
      canPop: !_ocupado,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.respaldo),
          bottom: _trabajando
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(4),
                  child: LinearProgressIndicator(),
                )
              : null,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SafeArea(
            top: false,
            child: ListenableBuilder(
              listenable: Listenable.merge([_clave, _repetida]),
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  if (hayMoto) ...[
                    Text(t.crearRespaldo, style: titulos),
                    Text(t.crearRespaldoDetalle),
                    if (!_sinCifrar) ...[
                      CampoContrasena(
                        control: _clave,
                        etiqueta: t.contrasena,
                        ayuda: t.contrasenaAyuda,
                        error: _intentado && _clave.text.length < _largoMinimo
                            ? t.contrasenaCorta
                            : null,
                      ),
                      CampoContrasena(
                        control: _repetida,
                        etiqueta: t.repiteContrasena,
                        error: _intentado && _clave.text != _repetida.text
                            ? t.contrasenaDistinta
                            : null,
                      ),
                    ],
                    SwitchListTile(
                      value: _sinCifrar,
                      onChanged: _ocupado
                          ? null
                          : (v) => setState(() => _sinCifrar = v),
                      title: Text(t.sinCifrar),
                      subtitle: Text(t.sinCifrarDetalle),
                      contentPadding: EdgeInsets.zero,
                    ),
                    FilledButton.icon(
                      onPressed: _ocupado ? null : _crear,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(t.crearRespaldo),
                    ),
                    if (_creando) ?_avance(t),
                    if (_errorAlCrear case final e?) _Error(e),
                    const Divider(height: 32),
                  ],
                  Text(t.restaurarRespaldo, style: titulos),
                  Text(t.restaurarRespaldoDetalle),
                  OutlinedButton.icon(
                    onPressed: _ocupado ? null : _restaurar,
                    icon: const Icon(Icons.folder_open),
                    label: Text(t.elegirArchivo),
                  ),
                  if (!_creando) ?_avance(t),
                  if (_errorAlRestaurar case final e?) _Error(e),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension on _RespaldoPantallaState {
  /// En qué va y cuánto falta. Cifrar y comprobar pueden tardar casi un minuto
  /// en un teléfono lento: sin esto parecería colgada.
  Widget? _avance(Textos t) {
    final etapa = _etapa;
    if (!_trabajando || etapa == null) return null;
    final paso = _pasos.indexOf(etapa) + 1;
    final estilos = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          if (paso > 0)
            Text(t.pasoDe(paso, _pasos.length), style: estilos.labelLarge),
          Text(textoEtapa(t, etapa), style: estilos.titleMedium),
          Text(t.respaldoPuedeTardar),
        ],
      ),
    );
  }
}

String textoEtapa(Textos t, EtapaRespaldo e) => switch (e) {
  EtapaRespaldo.leer => t.etapaLeer,
  EtapaRespaldo.fotos => t.etapaFotos,
  EtapaRespaldo.armar => t.etapaArmar,
  EtapaRespaldo.cifrar => t.etapaCifrar,
  EtapaRespaldo.comprobar => t.etapaComprobar,
  EtapaRespaldo.abrir => t.etapaAbrir,
  EtapaRespaldo.cargar => t.etapaCargar,
  EtapaRespaldo.revisar => t.etapaRevisar,
  EtapaRespaldo.reemplazar => t.etapaReemplazar,
};

class _Error extends StatelessWidget {
  const _Error(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
        Expanded(child: Text(texto)),
      ],
    ),
  );
}

class CampoContrasena extends StatefulWidget {
  const CampoContrasena({
    required this.control,
    required this.etiqueta,
    this.ayuda,
    this.error,
    this.autofoco = false,
    this.alEnviar,
    super.key,
  });

  final TextEditingController control;
  final String etiqueta;
  final String? ayuda;
  final String? error;
  final bool autofoco;
  final ValueChanged<String>? alEnviar;

  @override
  State<CampoContrasena> createState() => _CampoContrasenaState();
}

class _CampoContrasenaState extends State<CampoContrasena> {
  var _oculta = true;

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    return TextField(
      controller: widget.control,
      autofocus: widget.autofoco,
      obscureText: _oculta,
      // Que el teclado no la aprenda ni la sugiera.
      enableSuggestions: false,
      autocorrect: false,
      onSubmitted: widget.alEnviar,
      decoration: InputDecoration(
        labelText: widget.etiqueta,
        helperText: widget.ayuda,
        helperMaxLines: 4,
        errorText: widget.error,
        errorMaxLines: 3,
        suffixIcon: IconButton(
          tooltip: _oculta ? t.mostrarContrasena : t.ocultarContrasena,
          icon: Icon(
            _oculta ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _oculta = !_oculta),
        ),
      ),
    );
  }
}

class _PedirContrasena extends StatefulWidget {
  const _PedirContrasena({this.error});
  final String? error;

  @override
  State<_PedirContrasena> createState() => _PedirContrasenaState();
}

class _PedirContrasenaState extends State<_PedirContrasena> {
  final _clave = TextEditingController();

  @override
  void dispose() {
    _clave.dispose();
    super.dispose();
  }

  void _abrir() {
    if (_clave.text.isNotEmpty) Navigator.pop(context, _clave.text);
  }

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(t.respaldoConContrasena),
      content: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: CampoContrasena(
          control: _clave,
          etiqueta: t.contrasena,
          error: widget.error,
          autofoco: true,
          alEnviar: (_) => _abrir(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.cancelar),
        ),
        FilledButton(onPressed: _abrir, child: Text(t.abrir)),
      ],
    );
  }
}
