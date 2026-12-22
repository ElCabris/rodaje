import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/composicion.dart';
import 'package:rodaje/features/settings/domain/cifrado.dart';

import '../apoyo/app_de_prueba.dart';

final class _CifradoDePrueba implements CifradoDeBase {
  _CifradoDePrueba([this.actual = EstadoCifrado.enClaro]);
  EstadoCifrado actual;
  Completer<void>? pausa;
  Exception? fallo;

  @override
  Future<EstadoCifrado> estado() async => actual;

  @override
  Future<void> activar() async {
    await pausa?.future;
    if (fallo != null) throw fallo!;
    actual = EstadoCifrado.cifrada;
  }

  @override
  Future<void> desactivar() async {
    await pausa?.future;
    if (fallo != null) throw fallo!;
    actual = EstadoCifrado.enClaro;
  }
}

void main() {
  Future<AppDePrueba> enCifrado(
    WidgetTester tester,
    _CifradoDePrueba cifrado, {
    double escala = 1,
  }) async {
    final app = await AppDePrueba.abrir(
      tester,
      escala: escala,
      cambios: [cifradoProvider.overrideWithValue(cifrado)],
    );
    await app.crearMoto();
    await app.tocar('Moto');
    await app.bajarHasta('Cifrado de los datos');
    expect(find.text('Desactivado'), findsOneWidget);
    await app.tocar('Cifrado de los datos');
    return app;
  }

  testWidgets('cifrar y descifrar, con aviso antes y progreso', (tester) async {
    final cifrado = _CifradoDePrueba()..pausa = Completer();
    final app = await enCifrado(tester, cifrado);
    expect(
      find.text(
        'Las fotos también se cifran, después de quitarles la ubicación y los '
        'datos de la cámara.',
      ),
      findsOneWidget,
    );

    await app.bajarHasta('Cifrar mis registros y fotos');
    await app.tocar('Cifrar mis registros y fotos');
    expect(find.text('¿Cifrar tus registros y fotos?'), findsOneWidget);
    // La rueda gira mientras trabaja: no hay que esperar a que se quede quieta.
    await tester.tap(find.text('Cifrar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('Cifrando tus registros y fotos. No cierres la app.'),
      findsOneWidget,
    );
    cifrado.pausa!.complete();
    cifrado.pausa = null;
    await tester.pumpAndSettle();
    expect(
      find.text('Tus registros y fotos quedaron cifrados'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Activado: tus registros y fotos están cifrados en este teléfono',
      ),
      findsOneWidget,
    );

    await app.tocar('Cifrar mis registros y fotos');
    expect(find.text('¿Quitar el cifrado?'), findsOneWidget);
    await app.tocar('Quitar el cifrado');
    expect(
      find.text('Tus registros y fotos quedaron sin cifrar'),
      findsOneWidget,
    );
    expect(cifrado.actual, EstadoCifrado.enClaro);
  });

  testWidgets('cancelar no cambia nada; un fallo lo dice', (tester) async {
    final cifrado = _CifradoDePrueba();
    final app = await enCifrado(tester, cifrado);
    await app.bajarHasta('Cifrar mis registros y fotos');
    await app.tocar('Cifrar mis registros y fotos');
    await app.tocar('Cancelar');
    expect(cifrado.actual, EstadoCifrado.enClaro);

    cifrado.fallo = Exception('ficticio');
    await app.tocar('Cifrar mis registros y fotos');
    await app.tocar('Cifrar');
    expect(
      find.text(
        'No se pudo cambiar el cifrado. Tus registros y fotos siguen como '
        'estaban.',
      ),
      findsOneWidget,
    );
    expect(find.text('Desactivado'), findsOneWidget);
  });

  testWidgets('sin almacén seguro no se ofrece', (tester) async {
    final app = await AppDePrueba.abrir(
      tester,
      cambios: [
        cifradoProvider.overrideWithValue(
          _CifradoDePrueba(EstadoCifrado.noDisponible),
        ),
      ],
    );
    await app.crearMoto();
    await app.tocar('Moto');
    await app.bajarHasta('Avisos');
    expect(find.text('Cifrado de los datos'), findsNothing);
  });

  testWidgets('a 200 % de texto no se corta nada', (tester) async {
    final app = await enCifrado(tester, _CifradoDePrueba(), escala: 2);
    await app.bajarHasta('Cifrar mis registros y fotos');
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}
