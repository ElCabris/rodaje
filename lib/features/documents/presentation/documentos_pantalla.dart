import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/titulo_de_lista.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_documentos.dart';
import '../../../rutas.dart';
import '../domain/documentos.dart';

/// SOAT, tecnomecánica, otros documentos y multas de la moto activa.
class DocumentosPantalla extends ConsumerWidget {
  const DocumentosPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final situacion = ref.watch(situacionLegalProvider);
    final documentos = ref.watch(documentosProvider).value;
    final multas = ref.watch(multasProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(t.documentosYMultas)),
      body: situacion == null || documentos == null || multas == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    t.docManual,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                for (final (tipo, vigencia) in situacion.obligatorios)
                  _Documento(
                    nombre: tipo.nombre,
                    vigencia: vigencia,
                    documentos: [
                      for (final d in documentos)
                        if (d.tipo == tipo.codigo) d,
                    ],
                    nuevo: Rutas.documentoNuevo(tipo.codigo),
                  ),
                if (situacion.propios.isNotEmpty)
                  TituloDeLista(t.docOtrosTitulo),
                for (final (:clave, :nombre, :vigencia) in situacion.propios)
                  _Documento(
                    nombre: nombre,
                    vigencia: vigencia,
                    documentos: [
                      for (final d in documentos)
                        if (d.clave == clave) d,
                    ],
                    nuevo: Rutas.documentoNuevo(
                      codigoDocumentoPropio,
                      nombre: nombre,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => context.push(
                        Rutas.documentoNuevo(codigoDocumentoPropio),
                      ),
                      icon: const Icon(Icons.add),
                      label: Text(t.docOtro),
                    ),
                  ),
                ),
                const Divider(height: 24),
                _Multas(multas, situacion.multas),
              ],
            ),
    );
  }
}

IconData iconoVigencia(EstadoVigencia e) => switch (e) {
  EstadoVigencia.vigente => Icons.verified_outlined,
  EstadoVigencia.proximo => Icons.schedule,
  EstadoVigencia.vencido => Icons.error_outline,
  EstadoVigencia.sinBase => Icons.help_outline,
};

class _Documento extends StatelessWidget {
  const _Documento({
    required this.nombre,
    required this.vigencia,
    required this.documentos,
    required this.nuevo,
  });

  final String nombre;
  final Vigencia vigencia;
  final List<Documento> documentos;
  final String nuevo;

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final esquema = Theme.of(context).colorScheme;
    final sinRegistrar = vigencia.estado == EstadoVigencia.sinBase;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: Icon(
              iconoVigencia(vigencia.estado),
              color: vigencia.estado == EstadoVigencia.vencido
                  ? esquema.error
                  : null,
            ),
            title: Text(nombre),
            subtitle: Text(
              sinRegistrar && documentos.isNotEmpty
                  ? t.docSinVencimiento
                  : '${textoEstadoVigencia(t, vigencia.estado)}'
                        '${sinRegistrar ? '' : '\n${textoVigencia(t, vigencia)}'}',
            ),
            isThreeLine: !sinRegistrar,
            trailing: FilledButton.tonal(
              onPressed: () => context.push(nuevo),
              child: Text(documentos.isEmpty ? t.docRegistrar : t.docRenovar),
            ),
          ),
          for (final d in documentos.reversed)
            ListTile(
              dense: true,
              contentPadding: const EdgeInsets.only(left: 72, right: 16),
              title: Text(_periodo(t, d)),
              subtitle: d.entidad == null && d.pago == null
                  ? null
                  : Text(
                      [
                        ?d.entidad,
                        if (d.pago case final p?) Formato.dinero(p.importe),
                      ].join(' · '),
                    ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Rutas.documento(d.id)),
            ),
        ],
      ),
    );
  }

  static String _periodo(Textos t, Documento d) => [
    if (d.desde case final f?) Formato.fecha(f),
    if (d.vence case final f?) Formato.fecha(f),
  ].join(' – ');
}

class _Multas extends StatelessWidget {
  const _Multas(this.multas, this.resumen);
  final List<Multa> multas;
  final ResumenMultas resumen;

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: Icon(
            resumen.hayPendientes ? Icons.receipt_long : Icons.task_alt,
          ),
          title: Text(t.multasTitulo),
          subtitle: Text(textoMultas(t, resumen)),
          trailing: FilledButton.tonal(
            onPressed: () => context.push(Rutas.multaNueva),
            child: Text(t.docRegistrar),
          ),
        ),
        for (final m in multas.reversed)
          ListTile(
            contentPadding: const EdgeInsets.only(left: 72, right: 16),
            title: Text(m.motivo ?? t.multaSinMotivo),
            subtitle: Text(
              [
                Formato.fecha(m.fecha),
                if (m.valor case final v?) Formato.dinero(v),
                textoEstadoMulta(t, m.estado),
              ].join(' · '),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Rutas.multa(m.id)),
          ),
      ],
    );
  }
}
