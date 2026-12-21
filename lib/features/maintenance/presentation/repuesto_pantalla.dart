import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

import '../../../core/formato.dart';
import '../../../core/widgets/campos.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_taller.dart';
import '../domain/intervencion.dart';

/// Un repuesto de una intervención. Lo devuelve sin guardarlo: se guarda con
/// ella.
class RepuestoPantalla extends StatefulWidget {
  const RepuestoPantalla({this.repuesto, super.key});
  final Repuesto? repuesto;

  @override
  State<RepuestoPantalla> createState() => _RepuestoPantallaState();
}

class _RepuestoPantallaState extends State<RepuestoPantalla> {
  late final _r = widget.repuesto;
  late final _nombre = TextEditingController(text: _r?.nombre);
  late final _importe = TextEditingController(
    text: switch (_r?.importe) {
      null => '',
      final x => Formato.exacto(deCentesimas(x)),
    },
  );
  late final _cantidad = TextEditingController(
    text: Formato.exacto(_r?.cantidad ?? 1),
  );
  late final _marca = TextEditingController(text: _r?.marca);
  late final _referencia = TextEditingController(text: _r?.referencia);
  late final _controles = [_nombre, _importe, _cantidad, _marca, _referencia];
  late var _clase = _r?.clase ?? ClaseRepuesto.repuesto;
  late var _unidad = _r?.unidad ?? UnidadRepuesto.unidad;
  late Lado? _lado = _r?.lado;
  var _intentado = false;

  @override
  void dispose() {
    for (final c in _controles) {
      c.dispose();
    }
    super.dispose();
  }

  Repuesto? get _leido {
    final importe = leerGrande(_importe.text);
    final cantidad = leerCantidad(_cantidad.text)?.valor ?? 0;
    if (cantidad <= 0) return null;
    if (_importe.text.trim().isNotEmpty && importe == null) return null;
    final r = Repuesto(
      _nombre.text.trim(),
      id: _r?.id,
      clase: _clase,
      lado: _lado,
      marca: _marca.text,
      referencia: _referencia.text,
      cantidad: cantidad,
      unidad: _unidad,
      importe: importe == null ? null : aCentesimas(importe.valor),
    );
    return r.clave.isEmpty ? null : r;
  }

  void _confirmar() {
    setState(() => _intentado = true);
    if (_leido case final r?) Navigator.pop(context, r);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(_controles),
    builder: (context, _) {
      final t = Textos.of(context);
      return PantallaFormulario(
        titulo: t.repuesto,
        boton: t.listo,
        alConfirmar: _confirmar,
        porRevisar: _intentado && _leido == null,
        campos: [
          CampoTexto(
            control: _nombre,
            etiqueta: t.nombreRepuesto,
            error: _intentado && Repuesto(_nombre.text).clave.isEmpty
                ? t.obligatorio
                : null,
          ),
          CampoNumero(
            control: _importe,
            etiqueta: t.costoOpcional,
            leer: leerGrande,
            prefijo: r'$ ',
            ayuda: t.costoRepuestoAyuda,
          ),
          if (leerGrande(_importe.text) != null)
            DropdownButtonFormField<ClaseRepuesto>(
              initialValue: _clase,
              isExpanded: true,
              decoration: InputDecoration(labelText: t.cuentaComo),
              items: [
                for (final c in ClaseRepuesto.values)
                  DropdownMenuItem(value: c, child: Text(textoClase(t, c))),
              ],
              onChanged: (v) => setState(() => _clase = v!),
            ),
          CampoNumero(
            control: _cantidad,
            etiqueta: t.cantidad,
            leer: leerCantidad,
            error: (leerCantidad(_cantidad.text)?.valor ?? 0) <= 0
                ? t.obligatorio
                : null,
          ),
          DropdownButtonFormField<UnidadRepuesto>(
            initialValue: _unidad,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.unidad),
            items: [
              for (final u in UnidadRepuesto.values)
                DropdownMenuItem(value: u, child: Text(textoUnidad(t, u))),
            ],
            onChanged: (v) => setState(() => _unidad = v!),
          ),
          CampoTexto(control: _marca, etiqueta: t.marcaOpcional),
          CampoTexto(control: _referencia, etiqueta: t.referenciaOpcional),
          DropdownButtonFormField<Lado?>(
            initialValue: _lado,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.ladoOpcional),
            items: [
              DropdownMenuItem(child: Text(t.ladoNoAplica)),
              for (final l in Lado.values)
                DropdownMenuItem(value: l, child: Text(textoLado(t, l))),
            ],
            onChanged: (v) => setState(() => _lado = v),
          ),
        ],
      );
    },
  );
}
