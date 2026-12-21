import 'package:flutter_test/flutter_test.dart';

import '../apoyo/app_de_prueba.dart';

const _manual =
    'Son consejos generales. Si el manual de tu moto dice otra cosa, '
    'manda el manual.';

void main() {
  Future<void> abrir(AppDePrueba app) async {
    await app.crearMoto();
    await app.tocar('Moto');
    await app.bajarHasta('Consejos');
    await app.tocar('Consejos');
  }

  testWidgets('los consejos siguen al uso y a la ficha de la moto', (
    tester,
  ) async {
    final app = await AppDePrueba.abrir(tester);
    await abrir(app);
    expect(find.text('Presión de las llantas'), findsOneWidget);
    expect(find.text('Para todas las motos'), findsWidgets);
    expect(find.text('Con lluvia'), findsNothing);

    await app.tocar('Lluvia');
    expect(find.text('Con lluvia'), findsOneWidget);
    expect(find.text('Porque la usas: lluvia'), findsOneWidget);
    await app.tocar('Con lluvia');
    expect(find.textContaining('Frena antes'), findsOneWidget);

    await app.tocar(find.textContaining('Completa la transmisión'));
    await app.elegir('Transmisión', 'Cadena');
    await app.tocar('Guardar');
    expect(find.text('Lubricar la cadena'), findsOneWidget);
    expect(find.text('Porque tu moto tiene cadena'), findsWidgets);
    await app.bajarHasta('Cadena con barro o lluvia');
    await app.bajarHasta(_manual);
    expect(tester.takeException(), isNull);
  });

  testWidgets('con el texto al 200 % nada se corta', (tester) async {
    final app = await AppDePrueba.abrir(tester, escala: 2);
    await abrir(app);
    await app.tocar('Con carga o parrillero');
    await app.bajarHasta(_manual);
    expect(tester.takeException(), isNull);
  });
}
