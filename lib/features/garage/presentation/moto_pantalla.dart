import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_documentos.dart';
import '../../../l10n/textos_moto.dart';
import '../../../rutas.dart';
import '../../settings/domain/cifrado.dart' show EstadoCifrado;

class MotoPantalla extends ConsumerWidget {
  const MotoPantalla({super.key});

  /// El manual la da en litros y en el surtidor se piensa en galones.
  static String _enAmbas(int ml) => [
    Formato.volumen(ml, UnidadVolumen.litro),
    Formato.galones(ml),
  ].join(' · ');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final moto = ref.watch(motoActivaProvider).value;
    if (moto == null) return const SizedBox.shrink();
    final tableros = ref.watch(tablerosProvider).value ?? const [];
    final cifrado = ref.watch(estadoCifradoProvider).value;
    final datos = [
      '${moto.marca} ${moto.modelo}',
      if (moto.anio != null) '${moto.anio}',
      if (moto.cilindrajeCc != null) '${moto.cilindrajeCc} cc',
      if (moto.transmision case final x?) textoTransmision(t, x),
      if (moto.alimentacion case final x?) textoAlimentacion(t, x),
    ];
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ListTile(
          leading: const Icon(Icons.two_wheeler),
          title: Text(moto.apodo),
          subtitle: Text(
            '${datos.join(' · ')}\n${t.tanque}: '
            '${moto.capacidadMl == null ? t.sinDato : _enAmbas(moto.capacidadMl!)}',
          ),
          isThreeLine: true,
          trailing: IconButton(
            tooltip: t.editarFicha,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(Rutas.editarMoto),
          ),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.speed),
          title: Text(t.cambieElTablero),
          subtitle: Text(t.cambieElTableroDetalle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Rutas.cambioTablero),
        ),
        ListTile(
          leading: const Icon(Icons.tips_and_updates_outlined),
          title: Text(t.consejos),
          subtitle: Text(t.consejosResumen),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Rutas.consejos),
        ),
        ListTile(
          leading: const Icon(Icons.sell_outlined),
          title: Text(t.compraYValor),
          subtitle: Text(t.compraYValorResumen),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Rutas.valor),
        ),
        ListTile(
          leading: const Icon(Icons.storefront_outlined),
          title: Text(t.venderOCompartir),
          subtitle: Text(t.venderOCompartirResumen),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Rutas.vender),
        ),
        ListTile(
          leading: const Icon(Icons.save_outlined),
          title: Text(t.respaldo),
          subtitle: Text(t.respaldoDetalle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Rutas.respaldo),
        ),
        ListTile(
          leading: const Icon(Icons.upload_file_outlined),
          title: Text(t.importarCsv),
          subtitle: Text(t.importarCsvResumen),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Rutas.importarCsv),
        ),
        ListTile(
          leading: const Icon(Icons.description_outlined),
          title: Text(t.documentosYMultas),
          subtitle: Text(switch (ref.watch(situacionLegalProvider)) {
            null => t.documentosYMultasDetalle,
            final s => [
              for (final (tipo, v) in s.obligatorios)
                t.docLinea(tipo.nombre, textoEstadoVigencia(t, v.estado)),
              textoMultas(t, s.multas),
            ].join('\n'),
          }),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Rutas.documentos),
        ),
        ListTile(
          leading: const Icon(Icons.event_repeat),
          title: Text(t.planes),
          subtitle: Text(t.planesDetalle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Rutas.planes),
        ),
        ListTile(
          leading: const Icon(Icons.tune),
          title: Text(t.trabajosDeLaMoto),
          subtitle: Text(t.trabajosDeLaMotoDetalle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Rutas.trabajos),
        ),
        ListTile(
          leading: const Icon(Icons.notifications_outlined),
          title: Text(t.avisos),
          subtitle: Text(t.avisosDetalle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(Rutas.avisos),
        ),
        // Solo donde hay un almacén seguro para la clave.
        if (cifrado case EstadoCifrado.enClaro || EstadoCifrado.cifrada)
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(t.cifrado),
            subtitle: Text(
              cifrado == EstadoCifrado.cifrada
                  ? t.cifradoActivado
                  : t.cifradoDesactivado,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Rutas.cifrado),
          ),
        if (tableros.length > 1) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              t.tableros,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          for (final x in tableros.reversed)
            ListTile(
              title: Text(
                '${t.tableroN(x.tramo.seq)}, '
                '${t.tableroDesde(Formato.fecha(x.desde))}',
              ),
              subtitle: Text(switch (x.tramo.lecturaFinalM) {
                null => t.tableroEnUso(Formato.km(x.tramo.lecturaInicialM)),
                final fin => t.tableroRetirado(
                  Formato.km(x.tramo.lecturaInicialM),
                  Formato.km(fin),
                ),
              }),
            ),
        ],
      ],
    );
  }
}
