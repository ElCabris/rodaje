import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../l10n/textos.g.dart';
import '../../../rutas.dart';
import '../domain/consumo_de_moto.dart';
import '../domain/tanqueada.dart';

String textoFalta(Textos t, FaltaParaConsumo falta) => switch (falta) {
  FaltaParaConsumo.primerTanqueLleno => t.faltaPrimerLleno,
  FaltaParaConsumo.otroTanqueLleno => t.faltaOtroLleno,
  FaltaParaConsumo.capacidadDelTanque => t.faltaCapacidad,
  FaltaParaConsumo.ventanaConfiable => t.faltaVentanaConfiable,
};

String _textoMarca(Textos t, Marca marca) => switch (marca) {
  Marca.faltaTanqueada => t.marcaFaltaTanqueada,
  Marca.saltoEstimado => t.marcaSaltoEstimado,
  Marca.saltoDesconocido => t.marcaSaltoDesconocido,
  Marca.llenoSinOdometro => t.marcaLlenoSinOdometro,
  Marca.distanciaNoPositiva => t.marcaDistanciaNoPositiva,
  Marca.distanciaCorta => t.marcaDistanciaCorta,
  Marca.volumenBajo => t.marcaVolumenBajo,
};

(IconData, String) _calidad(Textos t, Calidad c) => switch (c) {
  Calidad.definitiva => (Icons.check_circle_outline, t.calidadDefinitiva),
  Calidad.baja => (Icons.help_outline, t.calidadBaja),
  Calidad.estimada => (Icons.change_history, t.calidadEstimada),
  Calidad.invalida => (Icons.block, t.calidadInvalida),
};

String _kmGal(Rendimiento r) => Formato.numero(r.kmPorGalon, decimales: 1);

/// Consumo tanque a tanque, con su calidad y la cuenta completa.
class ConsumoPantalla extends ConsumerWidget {
  const ConsumoPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final c = ref.watch(consumoProvider);
    if (c == null) return const Center(child: CircularProgressIndicator());
    final cargas = {
      for (final x
          in ref.watch(tanqueadasProvider).value ?? <RegistroTanqueada>[])
        x.id: x,
    };
    final estimada = c.estimada.valor;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(padding: const EdgeInsets.all(16), child: _Promedio(c)),
        if (c.promedio.hayCifra) ...[
          if (c.autonomia?.valor case final a?)
            ListTile(
              leading: const Icon(Icons.route_outlined),
              title: Text(t.autonomia),
              subtitle: Text(_autonomia(t, a)),
            ),
          if (c.costoPorKm.valor case final costo?)
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: Text(t.combustiblePorKm),
              subtitle: Text(
                '${Formato.dinero(costo)} · '
                '${t.tanquesValidos(c.costoPorKm.n)}',
              ),
            ),
        ],
        if (c.abierta.desdeId != null && c.abierta.registros.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.hourglass_bottom),
            title: Text(t.tanqueEnCurso),
            subtitle: Text(
              [
                t.tanqueEnCursoDetalle(Formato.galones(c.abierta.ml)),
                if (estimada != null) t.tanqueEnCursoEstimado(_kmGal(estimada)),
              ].join('\n'),
            ),
          ),
        if (c.ventanas.isNotEmpty) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Semantics(
              header: true,
              child: Text(
                t.tanques,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
        ],
        for (final v in c.ventanas.reversed)
          _Tanque(v, cargas, capacidadConocida: c.capacidadConocida),
      ],
    );
  }

  String _autonomia(Textos t, Autonomia a) {
    final lleno = '${Formato.numero(a.llenoKm)} km';
    final reserva = a.hastaReservaKm;
    return reserva == null
        ? t.autonomiaValor(lleno)
        : t.autonomiaReserva(lleno, '${Formato.numero(reserva)} km');
  }
}

class _Promedio extends StatelessWidget {
  const _Promedio(this.c);
  final ConsumoDeMoto c;

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final estilo = Theme.of(context).textTheme;
    final r = c.promedio.valor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.consumoPromedio, style: estilo.labelLarge),
        if (r == null) ...[
          Text(textoFalta(t, c.falta!), style: estilo.titleMedium),
          if (c.falta == FaltaParaConsumo.capacidadDelTanque)
            FilledButton.tonal(
              onPressed: () => context.push(Rutas.editarMoto),
              child: Text(t.agregarCapacidad),
            ),
        ] else ...[
          Text('${_kmGal(r)} ${t.kmPorGalon}', style: estilo.headlineMedium),
          Text(
            t.otrasUnidades(
              Formato.numero(r.kmPorLitro, decimales: 1),
              Formato.numero(r.litrosPor100Km, decimales: 2),
            ),
          ),
          Text(t.tanquesValidos(c.promedio.n)),
        ],
      ],
    );
  }
}

class _Tanque extends StatelessWidget {
  const _Tanque(this.v, this.cargas, {required this.capacidadConocida});
  final Ventana v;
  final Map<String, RegistroTanqueada> cargas;
  final bool capacidadConocida;

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final (icono, calidad) = _calidad(t, v.calidad);
    final r = v.rendimiento;
    final razones = [
      for (final m in v.marcas)
        m == Marca.volumenBajo && !capacidadConocida
            ? t.marcaSinCapacidad
            : _textoMarca(t, m),
    ].join(', ');
    return ExpansionTile(
      leading: Icon(icono),
      title: Text(r == null ? calidad : '${_kmGal(r)} ${t.kmPorGalon}'),
      subtitle: Text(
        [
          if (cargas[v.id] case final x?) Formato.fecha(x.fecha),
          if (r != null) Formato.km(v.distanciaM),
          if (r != null && !v.esDefinitiva) calidad,
          if (razones.isNotEmpty) razones,
        ].join(' · '),
      ),
      shape: const Border(),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      childrenPadding: const EdgeInsets.fromLTRB(56, 0, 16, 16),
      children: [
        Text(t.comoSeCalculo, style: Theme.of(context).textTheme.labelLarge),
        Text(
          t.sumaDeCargas(
            [
              v.registros
                  .map((id) => cargas[id])
                  .nonNulls
                  .map((x) => Formato.galones(x.ml))
                  .join(' + '),
              if (v.registros.length > 1) Formato.galones(v.ml),
            ].join(' = '),
          ),
        ),
        Text(t.distanciaEntreLlenos(Formato.km(v.distanciaM))),
        if (r != null)
          Text(
            t.division(
              Formato.km(v.distanciaM),
              Formato.galones(v.ml),
              _kmGal(r),
            ),
          ),
      ],
    );
  }
}
