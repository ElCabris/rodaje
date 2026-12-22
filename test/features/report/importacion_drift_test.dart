import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/data/csv/csv.dart';
import 'package:rodaje/features/documents/data/documentos_drift.dart';
import 'package:rodaje/features/expenses/data/gastos_drift.dart';
import 'package:rodaje/features/fuel/data/combustible_drift.dart';
import 'package:rodaje/features/report/data/importacion_drift.dart';
import 'package:rodaje/features/report/domain/importar.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';
import 'package:rodaje/l10n/textos.g.dart';
import 'package:rodaje/l10n/textos_venta.dart';

import '../../apoyo/base_de_prueba.dart';

void main() {
  late BaseDePrueba p;
  late CombustibleDrift combustible;
  late GastosDrift gastos;
  late BitacoraDrift bitacora;
  late ImportacionDrift importacion;
  final textos = textosCsv(lookupTextos(const Locale('es')));
  var ids = 0;

  setUp(() async {
    p = await BaseDePrueba.abrir();
    await p.conMoto();
    combustible = CombustibleDrift(p.base, p.escritor);
    gastos = GastosDrift(p.base, p.escritor);
    bitacora = BitacoraDrift(p.base, p.escritor);
    importacion = ImportacionDrift(
      p.escritor,
      combustible,
      gastos,
      bitacora,
      DocumentosDrift(p.base, p.escritor),
    );
  });

  Future<VistaPrevia> previa(String csv) async {
    final archivo = ArchivoCsv(leerCsv(utf8.encode(csv)));
    final (importador, clase) = reconocer(archivo, textos)!;
    return vistaPrevia(
      archivo,
      importador.mapear(archivo, clase),
      ContextoImportacion(
        hoy: Fecha(2026, 12, 21),
        linea: await bitacora.observar('v1').first,
        tableros: [Tablero(tableroInicial, Fecha(2026, 3, 1))],
        tanqueadas: await combustible.observar('v1').first,
        lineas: await gastos.observarLineas('v1').first,
        categorias: await gastos.observarCategorias().first,
      ),
      textos: textos,
      nuevoId: () => '0190d3f0-0000-7000-8000-${'${++ids}'.padLeft(12, '0')}',
    );
  }

  Future<int> cuenta(String tabla) async =>
      (await p.base
              .customSelect('SELECT count(*) AS n FROM $tabla')
              .getSingle())
          .read<int>('n');

  const tanqueadas =
      'Fecha;Kilometraje;Galones;Total\n'
      '10/04/2026;10100;1,8;28.800\n'
      '10/04/2026;10050;1,5;24.000\n'
      '15/04/2026;10300;2;32.000\n';

  test('escribe las filas con sus ids, en orden y en change_log', () async {
    final antes = await cuenta('change_log');
    final v = await previa(tanqueadas);
    expect(v.aImportar, hasLength(3));
    await importacion.importar('v1', v.aImportar);

    final guardadas = await combustible.observar('v1').first;
    expect(guardadas.map((t) => t.lecturaM), [
      kmAMetros(10050),
      kmAMetros(10100),
      kmAMetros(10300),
    ]);
    expect(
      guardadas.map((t) => t.id).toSet(),
      v.aImportar.map((f) => f.id).toSet(),
    );
    // Registro, tanqueada y costo de cada una.
    expect(await cuenta('change_log') - antes, 9);

    // Volver a importar el mismo archivo no duplica nada.
    final otra = await previa(tanqueadas);
    expect(otra.cuantas(EstadoFila.duplicada), 3);
    expect(otra.aImportar, isEmpty);
  });

  test('si una fila falla no queda ninguna', () async {
    final v = await previa(tanqueadas);
    final filas = v.aImportar;
    // La última repite el id de la primera: la base la rechaza.
    final rota = filas.last as TanqueadaLista;
    final conError = [
      ...filas.take(2),
      TanqueadaLista(filas.first.id, rota.borrador, rota.revision),
    ];
    final antes = (await cuenta('entries'), await cuenta('change_log'));
    await expectLater(importacion.importar('v1', conError), throwsA(anything));
    expect((await cuenta('entries'), await cuenta('change_log')), antes);
    expect(await combustible.observar('v1').first, isEmpty);
  });

  test('lecturas y gastos, y deshacer la importación entera', () async {
    final lecturas = await previa(
      'Fecha;Kilometraje\n05/04/2026;10080\n20/04/2026;10400\n',
    );
    await importacion.importar('v1', lecturas.aImportar);
    final pagos = await previa(
      'Fecha;Categoría;Valor;Descripción\n'
      '06/04/2026;Parqueadero;3.000;Centro\n'
      '07/04/2026;Repuestos;-1.500;Devolución\n',
    );
    final deshacer = await importacion.importar('v1', pagos.aImportar);

    final linea = await bitacora.observar('v1').first;
    expect(linea.map((r) => (r.tipo, r.importe)), [
      (TipoRegistro.lectura, null),
      (TipoRegistro.gasto, 300000),
      (TipoRegistro.gasto, -150000),
      (TipoRegistro.lectura, null),
    ]);

    await deshacer();
    expect((await bitacora.observar('v1').first).map((r) => r.tipo), [
      TipoRegistro.lectura,
      TipoRegistro.lectura,
    ]);
  });
}
