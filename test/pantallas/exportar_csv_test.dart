import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:rodaje/composicion.dart';

import '../apoyo/app_de_prueba.dart';

// Datos ficticios.
void main() {
  testWidgets('la vista previa es lo que se guarda, con la fórmula '
      'desactivada y la nota fuera', (tester) async {
    final guardados = <String, Uint8List>{};
    final app = await AppDePrueba.abrir(
      tester,
      cambios: [
        guardarArchivoProvider.overrideWithValue((nombre, bytes) async {
          guardados[nombre] = bytes;
          return true;
        }),
      ],
    );
    await app.crearMoto();
    await app.tocar('Registrar');
    await app.tocar('Aditivo');
    await app.escribir('¿Cuánto fue?', '18.000');
    await app.escribir('Producto', '=SUMA(A1:A9)');
    await app.tocar(find.textContaining('Más: '));
    await app.escribir('Nota', 'NOTA-PRIVADA');
    await app.tocar('Guardar');
    await app.esperarAviso();

    await app.tocar('Moto');
    await app.bajarHasta('Vender o compartir');
    await app.tocar('Vender o compartir');
    await app.tocar('Exportar a CSV');
    expect(find.textContaining("'=SUMA(A1:A9)"), findsOneWidget);
    expect(find.textContaining('NOTA-PRIVADA'), findsNothing);

    await app.tocar('Incluir las notas');
    expect(find.textContaining('NOTA-PRIVADA'), findsOneWidget);
    await app.tocar('Incluir las notas');

    await app.bajarHasta('Exportar');
    await app.tocar('Exportar');
    expect(find.text('Archivo guardado'), findsOneWidget);
    final bytes = guardados['rodaje-historial-2026-04-20.csv']!;
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    final texto = utf8.decode(bytes.sublist(3));
    expect(texto, startsWith('Fecha,Tipo,Odómetro (km)'));
    expect(texto, contains("'=SUMA(A1:A9)"));
    expect(texto, isNot(contains('NOTA-PRIVADA')));

    await app.subir();
    await app.tocar('Gastos (1)');
    expect(
      find.textContaining('Fecha,Categoría,Grupo,Importe (\$),Recurrente'),
      findsOneWidget,
    );
    expect(find.text('Incluir las notas'), findsNothing);

    // Los documentos: el número de póliza solo si se pide.
    await app.tocar('Documentos (0)');
    expect(
      find.textContaining(
        r'Documento,Desde,Vence,Entidad,Fecha de pago,Importe ($)',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Número'), findsNothing);
    await app.tocar('Incluir números de póliza o comparendo y notas');
    expect(find.textContaining('Número,Nota'), findsOneWidget);
    await app.tocar('Multas (0)');
    expect(
      find.textContaining(
        r'Fecha,Motivo,Valor ($),Estado,Fecha de pago,Importe ($),Número,Nota',
      ),
      findsOneWidget,
    );
  });
}
