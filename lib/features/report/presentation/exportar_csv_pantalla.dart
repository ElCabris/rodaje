import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../composicion.dart';
import '../../../data/csv/csv.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_venta.dart';
import '../domain/csv.dart';

/// Un archivo CSV de la moto activa. Lo privado queda fuera salvo que se pida.
class ExportarCsvPantalla extends ConsumerStatefulWidget {
  const ExportarCsvPantalla({super.key});

  @override
  ConsumerState<ExportarCsvPantalla> createState() =>
      _ExportarCsvPantallaState();
}

class _ExportarCsvPantallaState extends ConsumerState<ExportarCsvPantalla> {
  var _conjunto = ConjuntoCsv.historial;
  var _privados = false;
  var _guardando = false;

  /// Filas de la vista previa, además de los encabezados.
  static const _muestra = 3;

  Future<void> _exportar(Uint8List bytes) async {
    final t = Textos.of(context);
    setState(() => _guardando = true);
    try {
      final hoy = ref.read(hoyProvider)();
      final guardado = await ref.read(guardarArchivoProvider)(
        'rodaje-${_conjunto.name}-$hoy.csv',
        bytes,
      );
      if (guardado && mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(t.archivoGuardado)));
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final estilo = Theme.of(context).textTheme;
    final moto = ref.watch(motoActivaProvider).value;
    final linea = ref.watch(lineaProvider).value;
    final lineas = ref.watch(lineasCostoProvider).value;
    final tanqueadas = ref.watch(tanqueadasProvider).value;
    final categorias = ref.watch(categoriasProvider).value;
    final documentos = ref.watch(documentosProvider).value;
    final multas = ref.watch(multasProvider).value;
    if (moto == null ||
        linea == null ||
        lineas == null ||
        tanqueadas == null ||
        categorias == null ||
        documentos == null ||
        multas == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final tabla = switch (_conjunto) {
      ConjuntoCsv.historial => tablaHistorial(linea, conPrivados: _privados),
      ConjuntoCsv.gastos => tablaGastos(lineas, {
        for (final c in categorias) c.codigo: c,
      }),
      ConjuntoCsv.tanqueadas => tablaTanqueadas(
        tanqueadas,
        conPrivados: _privados,
      ),
      ConjuntoCsv.documentos => tablaDocumentos(
        documentos,
        ref.watch(perfilRegionalProvider),
        conPrivados: _privados,
      ),
      ConjuntoCsv.multas => tablaMultas(multas, conPrivados: _privados),
    };
    final encabezados = [for (final c in tabla.columnas) textoColumnaCsv(t, c)];
    List<List<Object?>> traducir(Iterable<List<Object?>> filas) => [
      for (final f in filas) [for (final c in f) celdaCsv(t, c)],
    ];
    final bytes = escribirCsv(encabezados, traducir(tabla.filas));
    final previa = utf8
        .decode(escribirCsv(encabezados, traducir(tabla.filas.take(_muestra))))
        .replaceFirst('\u{FEFF}', '')
        .trimRight();
    final privado = switch (_conjunto) {
      ConjuntoCsv.historial => t.incluirNotas,
      ConjuntoCsv.tanqueadas => t.incluirEstaciones,
      ConjuntoCsv.documentos || ConjuntoCsv.multas => t.incluirNumerosYNotas,
      ConjuntoCsv.gastos => null,
    };

    return Scaffold(
      appBar: AppBar(title: Text(t.exportarCsv)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(t.csvDetalle(moto.apodo)),
          const SizedBox(height: 16),
          Text(t.queExportar, style: estilo.titleSmall),
          RadioGroup<ConjuntoCsv>(
            groupValue: _conjunto,
            onChanged: (v) => setState(() => _conjunto = v!),
            child: Column(
              children: [
                for (final (valor, texto) in [
                  (ConjuntoCsv.historial, t.conjuntoHistorial(linea.length)),
                  (ConjuntoCsv.gastos, t.conjuntoGastos(lineas.length)),
                  (
                    ConjuntoCsv.tanqueadas,
                    t.conjuntoTanqueadas(tanqueadas.length),
                  ),
                  (
                    ConjuntoCsv.documentos,
                    t.conjuntoDocumentos(documentos.length),
                  ),
                  (ConjuntoCsv.multas, t.conjuntoMultas(multas.length)),
                ])
                  RadioListTile(
                    value: valor,
                    title: Text(texto),
                    contentPadding: EdgeInsets.zero,
                  ),
              ],
            ),
          ),
          if (privado != null)
            SwitchListTile(
              value: _privados,
              onChanged: (v) => setState(() => _privados = v),
              title: Text(privado),
              subtitle: Text(t.privadasFuera),
              contentPadding: EdgeInsets.zero,
            ),
          const SizedBox(height: 16),
          Text(t.vistaPrevia, style: estilo.titleSmall),
          Text(t.vistaPreviaDetalle),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SelectableText(
                previa,
                style: estilo.bodySmall?.copyWith(fontFamily: 'monospace'),
              ),
            ),
          ),
          if (tabla.filas.length > _muestra)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(t.filasMas(tabla.filas.length - _muestra)),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _guardando ? null : () => _exportar(bytes),
            icon: const Icon(Icons.save_alt),
            label: Text(t.exportar),
          ),
        ],
      ),
    );
  }
}
