import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/composicion.dart';

void main() {
  testWidgets('al volver en otra fecha se recalcula lo que depende de hoy', (
    tester,
  ) async {
    var ahora = DateTime(2026, 4, 20, 23, 50);
    final contenedor = ProviderContainer(
      overrides: [relojProvider.overrideWithValue(() => ahora)],
    );
    addTearDown(contenedor.dispose);
    final vistos = <Fecha>[];
    contenedor.listen(
      hoyProvider,
      (_, hoy) => vistos.add(hoy()),
      fireImmediately: true,
    );

    Future<void> salirYVolver() async {
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      // Riverpod notifica con un temporizador, no en el mismo instante.
      await tester.pump(const Duration(milliseconds: 1));
    }

    await salirYVolver();
    expect(vistos, [Fecha(2026, 4, 20)], reason: 'es el mismo día');
    ahora = DateTime(2026, 4, 22, 8);
    await salirYVolver();
    expect(vistos, [Fecha(2026, 4, 20), Fecha(2026, 4, 22)]);
  });
}
