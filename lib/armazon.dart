import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'composicion.dart';
import 'features/garage/domain/moto.dart';
import 'l10n/textos.g.dart';
import 'rutas.dart';

/// Encabezado con la moto activa y barra inferior.
class Armazon extends ConsumerWidget {
  const Armazon({required this.rama, super.key});
  final StatefulNavigationShell rama;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final apodo = ref.watch(motoActivaProvider).value?.apodo ?? '';
    return Scaffold(
      appBar: AppBar(
        title: TextButton.icon(
          onPressed: () => _elegirMoto(context),
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_drop_down),
          label: Text(
            apodo,
            style: Theme.of(context).textTheme.titleLarge,
            overflow: TextOverflow.ellipsis,
            semanticsLabel: '$apodo. ${t.cambiarDeMoto}',
          ),
        ),
      ),
      body: rama,
      bottomNavigationBar: NavigationBar(
        selectedIndex: rama.currentIndex < _registrar
            ? rama.currentIndex
            : rama.currentIndex + 1,
        onDestinationSelected: (i) {
          if (i == _registrar) {
            _elegirRegistro(context);
            return;
          }
          final destino = i < _registrar ? i : i - 1;
          rama.goBranch(destino, initialLocation: destino == rama.currentIndex);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: t.navInicio,
          ),
          NavigationDestination(
            icon: const Icon(Icons.list_alt_outlined),
            selectedIcon: const Icon(Icons.list_alt),
            label: t.navHistorial,
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_circle, size: 32),
            label: t.navRegistrar,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights),
            label: t.navAnalisis,
          ),
          NavigationDestination(
            icon: const Icon(Icons.two_wheeler_outlined),
            selectedIcon: const Icon(Icons.two_wheeler),
            label: t.navMoto,
          ),
        ],
      ),
    );
  }

  /// Posición de «Registrar», que abre un menú en lugar de una sección.
  static const _registrar = 2;

  Future<void> _elegirRegistro(BuildContext context) async {
    final t = Textos.of(context);
    final ruta = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (final (icono, titulo, detalle, ruta) in [
                (
                  Icons.local_gas_station_outlined,
                  t.tipoTanqueada,
                  t.tanqueadaDetalle,
                  Rutas.tanqueada,
                ),
                (
                  Icons.build_outlined,
                  t.tipoMantenimiento,
                  t.mantenimientoDetalle,
                  Rutas.taller,
                ),
                (
                  Icons.report_outlined,
                  t.tipoFalla,
                  t.fallaDetalle,
                  Rutas.falla,
                ),
                (
                  Icons.receipt_long_outlined,
                  t.tipoGasto,
                  t.gastoDetalle,
                  Rutas.gasto,
                ),
                (
                  Icons.water_drop_outlined,
                  t.tipoLavada,
                  t.lavadaDetalle,
                  Rutas.lavada,
                ),
                (
                  Icons.science_outlined,
                  t.tipoAditivo,
                  t.aditivoDetalle,
                  Rutas.aditivo,
                ),
                (
                  Icons.speed,
                  t.soloOdometro,
                  t.soloOdometroDetalle,
                  Rutas.lectura,
                ),
              ])
                ListTile(
                  leading: Icon(icono),
                  title: Text(titulo),
                  subtitle: Text(detalle),
                  onTap: () => Navigator.pop(context, ruta),
                ),
            ],
          ),
        ),
      ),
    );
    if (ruta != null && context.mounted) await context.push(ruta);
  }

  Future<void> _elegirMoto(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const _SelectorDeMoto(),
  );
}

class _SelectorDeMoto extends ConsumerWidget {
  const _SelectorDeMoto();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final activa = ref.watch(motoActivaProvider).value?.id;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              t.motos,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final m in ref.watch(motosProvider).value ?? const <Moto>[])
            ListTile(
              leading: const Icon(Icons.two_wheeler),
              title: Text(m.apodo),
              subtitle: Text('${m.marca} ${m.modelo}'),
              trailing: m.id == activa ? const Icon(Icons.check) : null,
              selected: m.id == activa,
              onTap: () async {
                final entorno = await ref.read(entornoProvider.future);
                await entorno.motos.activar(m.id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(t.agregarMoto),
            onTap: () {
              Navigator.pop(context);
              context.push(Rutas.nuevaMoto);
            },
          ),
        ],
      ),
    );
  }
}

class PantallaCargando extends StatelessWidget {
  const PantallaCargando({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

/// La base no abrió. No se ofrece borrar nada: el archivo puede recuperarse.
class PantallaError extends ConsumerWidget {
  const PantallaError({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Textos.of(context);
    final error =
        ref.watch(entornoProvider).error ?? ref.watch(motoActivaProvider).error;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              spacing: 16,
              children: [
                const Icon(Icons.error_outline, size: 48),
                Text(
                  t.errorAlAbrir,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                Text(
                  t.errorAlAbrirDetalle('$error'),
                  textAlign: TextAlign.center,
                ),
                FilledButton(
                  onPressed: () => ref.invalidate(entornoProvider),
                  child: Text(t.reintentar),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
