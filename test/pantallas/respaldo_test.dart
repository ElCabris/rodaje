import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/composicion.dart';
import 'package:rodaje/features/settings/domain/respaldo.dart';

import '../apoyo/app_de_prueba.dart';

final class _Lista implements RestauracionLista {
  var descartada = false;
  @override
  void descartar() => descartada = true;
  @override
  ResumenRespaldo get resumen => ResumenRespaldo(
    creado: DateTime.utc(2026, 3, 9, 15),
    motos: const ['La Negra', 'La Roja'],
    registros: 23,
    desde: Fecha(2026, 3, 1),
    hasta: Fecha(2026, 3, 8),
  );
}

/// La lectura y escritura reales se prueban en test/data/respaldo.
final class _Falsos implements Respaldos {
  final exportadas = <String?>[];
  final lista = _Lista();
  String? contrasena = 'secreta-ficticia';
  Exception? fallo;
  var aplicada = false;

  /// Se completa desde la prueba para ver la pantalla a mitad de camino.
  Completer<void>? pausa;

  @override
  Future<bool> exportar({String? contrasena, AlAvanzar? alAvanzar}) async {
    exportadas.add(contrasena);
    alAvanzar?.call(EtapaRespaldo.leer);
    alAvanzar?.call(EtapaRespaldo.cifrar);
    await pausa?.future;
    return true;
  }

  @override
  Future<Uint8List?> elegirArchivo() async => Uint8List(1);

  @override
  Future<RestauracionLista> preparar(
    Uint8List _, {
    String? contrasena,
    AlAvanzar? alAvanzar,
  }) async {
    alAvanzar?.call(EtapaRespaldo.abrir);
    if (fallo case final f?) throw f;
    if (contrasena == null && this.contrasena != null) {
      throw const FaltaContrasena();
    }
    if (contrasena != this.contrasena) throw const ContrasenaErrada();
    return lista;
  }

  @override
  Future<void> aplicar(RestauracionLista _) async => aplicada = true;
}

void main() {
  late _Falsos falsos;

  Future<AppDePrueba> abrir(WidgetTester tester, {bool conMoto = true}) async {
    falsos = _Falsos();
    final app = await AppDePrueba.abrir(
      tester,
      cambios: [respaldosProvider.overrideWithValue(falsos)],
    );
    if (conMoto) {
      await app.crearMoto();
      await app.tocar('Moto');
      await app.tocar('Respaldo');
    } else {
      await app.tocar('Restaurar un respaldo');
    }
    return app;
  }

  testWidgets('exige una contraseña larga y repetida igual', (tester) async {
    final app = await abrir(tester);
    await app.escribir('Contraseña', 'corta');
    await app.escribir('Repite la contraseña', 'otra');
    await app.tocar(find.text('Crear respaldo').last);
    expect(find.text('Usa al menos 8 caracteres'), findsOneWidget);
    expect(find.text('Las contraseñas no coinciden'), findsOneWidget);
    expect(falsos.exportadas, isEmpty);

    await app.escribir('Contraseña', 'larga y ficticia');
    await app.escribir('Repite la contraseña', 'larga y ficticia');
    await app.tocar(find.text('Crear respaldo').last);
    expect(falsos.exportadas, ['larga y ficticia']);
    expect(find.text('Respaldo comprobado y guardado'), findsOneWidget);
    expect(find.text('larga y ficticia'), findsNothing);
  });

  testWidgets('dice en qué paso va mientras trabaja', (tester) async {
    final app = await abrir(tester);
    falsos.pausa = Completer();
    await app.escribir('Contraseña', 'larga y ficticia');
    await app.escribir('Repite la contraseña', 'larga y ficticia');
    await tester.tap(find.text('Crear respaldo').last);
    await tester.pump();
    expect(find.text('Paso 3 de 4'), findsOneWidget);
    expect(find.text('Cifrando con tu contraseña'), findsOneWidget);
    expect(find.textContaining('No cierres la app'), findsOneWidget);

    falsos.pausa!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Cifrando con tu contraseña'), findsNothing);
    expect(find.text('Respaldo comprobado y guardado'), findsOneWidget);
  });

  testWidgets('sin contraseña hay que confirmarlo', (tester) async {
    final app = await abrir(tester);
    await app.tocar('Sin contraseña');
    await app.tocar(find.text('Crear respaldo').last);
    await app.tocar('Cancelar');
    expect(falsos.exportadas, isEmpty);
    await app.tocar(find.text('Crear respaldo').last);
    await app.tocar('Crear sin contraseña');
    expect(falsos.exportadas, [null]);
  });

  testWidgets('restaurar pide la contraseña y confirma antes', (tester) async {
    final app = await abrir(tester);
    await app.tocar('Elegir archivo');
    await app.escribir('Contraseña', 'errada');
    await app.tocar('Abrir');
    expect(find.textContaining('no es correcta'), findsOneWidget);
    await app.escribir('Contraseña', 'secreta-ficticia');
    await app.tocar('Abrir');
    expect(find.text('Respaldo del 9 mar 2026'), findsOneWidget);
    expect(find.textContaining('La Negra, La Roja'), findsOneWidget);
    expect(find.textContaining('23 registros'), findsOneWidget);
    expect(falsos.aplicada, isFalse);
    await app.tocar('Reemplazar');
    expect(falsos.aplicada, isTrue);
    expect(find.text('Respaldo restaurado'), findsOneWidget);
  });

  testWidgets('cancelar descarta lo preparado', (tester) async {
    final app = await abrir(tester);
    falsos.contrasena = null;
    await app.tocar('Elegir archivo');
    await app.tocar('Cancelar');
    expect(falsos.lista.descartada, isTrue);
    expect(falsos.aplicada, isFalse);
  });

  testWidgets('explica por qué un archivo no sirve', (tester) async {
    final app = await abrir(tester);
    for (final (fallo, texto) in [
      (const NoEsRespaldo(), 'no es un respaldo'),
      (const RespaldoMasNuevo(), 'Actualiza Rodaje'),
      (const RespaldoDanado('faltan filas'), 'faltan filas'),
      (Exception('disco lleno'), 'sigue como estaba'),
    ]) {
      falsos.fallo = fallo;
      await app.tocar('Elegir archivo');
      expect(find.textContaining(texto), findsOneWidget);
    }
  });

  testWidgets('un teléfono nuevo puede empezar por restaurar', (tester) async {
    final app = await abrir(tester, conMoto: false);
    expect(find.text('Crear respaldo'), findsNothing);
    falsos.contrasena = null;
    await app.tocar('Elegir archivo');
    expect(find.text('Respaldo del 9 mar 2026'), findsOneWidget);
  });
}
