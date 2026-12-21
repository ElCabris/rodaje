import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

import '../../l10n/textos.g.dart';
import '../formato.dart';

/// Campo numérico que acepta punto o coma y avisa cuando se presta a confusión.
class CampoNumero extends StatelessWidget {
  const CampoNumero({
    required this.control,
    required this.etiqueta,
    required this.leer,
    this.sufijo,
    this.prefijo,
    this.ayuda,
    this.error,
    this.autofoco = false,
    this.alCambiar,
    super.key,
  });

  final TextEditingController control;
  final String etiqueta;

  /// [leerGrande] para pesos y kilómetros; [leerCantidad] para volúmenes.
  final NumeroLeido? Function(String) leer;
  final String? sufijo;
  final String? prefijo;
  final String? ayuda;
  final String? error;
  final bool autofoco;
  final ValueChanged<String>? alCambiar;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: control,
    builder: (context, _) {
      final t = Textos.of(context);
      final texto = control.text.trim();
      final leido = leer(texto);
      return TextField(
        controller: control,
        autofocus: autofoco,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        onChanged: alCambiar,
        decoration: InputDecoration(
          labelText: etiqueta,
          suffixText: sufijo,
          prefixText: prefijo,
          helperText: leido != null && leido.ambiguo
              ? t.seEntendio(
                  Formato.numero(
                    leido.valor,
                    decimales: leido.valor % 1 == 0 ? 0 : 3,
                  ),
                )
              : ayuda,
          helperMaxLines: 3,
          errorText: texto.isNotEmpty && leido == null
              ? t.numeroIlegible
              : error,
          errorMaxLines: 3,
        ),
      );
    },
  );
}

class CampoTexto extends StatelessWidget {
  const CampoTexto({
    required this.control,
    required this.etiqueta,
    this.ayuda,
    this.error,
    this.lineas = 1,
    super.key,
  });

  final TextEditingController control;
  final String etiqueta;
  final String? ayuda;
  final String? error;
  final int lineas;

  @override
  Widget build(BuildContext context) => TextField(
    controller: control,
    maxLines: lineas,
    textCapitalization: TextCapitalization.sentences,
    textInputAction: lineas == 1
        ? TextInputAction.next
        : TextInputAction.newline,
    decoration: InputDecoration(
      labelText: etiqueta,
      helperText: ayuda,
      helperMaxLines: 3,
      errorText: error,
    ),
  );
}

class CampoFecha extends StatelessWidget {
  const CampoFecha({
    required this.etiqueta,
    required this.fecha,
    required this.alCambiar,
    this.hasta,
    this.error,
    this.alQuitar,
    super.key,
  });

  final String etiqueta;

  /// `null` si no se ha elegido ninguna.
  final Fecha? fecha;
  final ValueChanged<Fecha> alCambiar;

  /// Última fecha que se puede elegir.
  final Fecha? hasta;
  final String? error;

  /// Si la fecha es opcional, la deja vacía.
  final VoidCallback? alQuitar;

  static DateTime _local(Fecha f) => DateTime(f.anio, f.mes, f.dia);

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(4),
    onTap: () async {
      final elegida = await showDatePicker(
        context: context,
        initialDate: switch (fecha ?? hasta) {
          null => null,
          final f => _local(f),
        },
        firstDate: DateTime(1950),
        lastDate: hasta == null ? DateTime(2100) : _local(hasta!),
      );
      if (elegida != null) alCambiar(Fecha.deInstante(elegida));
    },
    child: InputDecorator(
      isEmpty: fecha == null,
      decoration: InputDecoration(
        labelText: etiqueta,
        errorText: error,
        suffixIcon: fecha == null || alQuitar == null
            ? const Icon(Icons.calendar_today)
            : IconButton(
                tooltip: Textos.of(context).quitarFecha,
                onPressed: alQuitar,
                icon: const Icon(Icons.close),
              ),
      ),
      child: fecha == null ? null : Text(Formato.fecha(fecha!)),
    ),
  );
}

/// Formulario a pantalla completa con el botón principal siempre a la vista.
class PantallaFormulario extends StatelessWidget {
  const PantallaFormulario({
    required this.titulo,
    required this.boton,
    required this.alConfirmar,
    required this.campos,
    this.acciones = const [],
    this.porRevisar = false,
    super.key,
  });

  final String titulo;
  final String boton;

  /// `null` lo deshabilita.
  final VoidCallback? alConfirmar;
  final List<Widget> campos;
  final List<Widget> acciones;

  /// Avisa junto al botón, porque el campo con error puede no estar a la vista.
  final bool porRevisar;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(titulo), actions: acciones),
    // Con una lista, los campos fuera de vista se desmontan y «siguiente» no
    // llega a ellos.
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: campos,
      ),
    ),
    // Aquí los avisos salen por encima del botón en lugar de taparlo. El margen
    // lo mantiene visible sobre el teclado.
    bottomNavigationBar: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            if (porRevisar)
              Semantics(
                liveRegion: true,
                child: Text(
                  Textos.of(context).revisaLosDatos,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            FilledButton(
              onPressed: alConfirmar,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(boton),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
