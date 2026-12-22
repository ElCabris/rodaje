import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/data/csv/csv.dart';
import 'package:rodaje/features/documents/data/documentos_drift.dart';
import 'package:rodaje/features/documents/domain/documentos.dart';
import 'package:rodaje/features/expenses/data/gastos_drift.dart';
import 'package:rodaje/features/expenses/domain/gasto.dart';
import 'package:rodaje/features/expenses/domain/revisar_gasto.dart';
import 'package:rodaje/features/fuel/data/combustible_drift.dart';
import 'package:rodaje/features/report/data/importacion_drift.dart';
import 'package:rodaje/features/report/domain/csv.dart';
import 'package:rodaje/features/report/domain/importar.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';
import 'package:rodaje/l10n/textos.g.dart';
import 'package:rodaje/l10n/textos_venta.dart';

import '../../apoyo/base_de_prueba.dart';

// Datos ficticios.
void main() {
  final t = lookupTextos(const Locale('es'));
  final textos = textosCsv(t);
  final hoy = Fecha(2026, 12, 21);
  final tableros = [Tablero(tableroInicial, Fecha(2026, 3, 1))];
  late BaseDePrueba p;
  late DocumentosDrift documentos;
  late GastosDrift gastos;
  late BitacoraDrift bitacora;
  late ImportacionDrift importacion;
  var ids = 0;

  setUp(() async {
    p = await BaseDePrueba.abrir();
    await p.conMoto();
    documentos = DocumentosDrift(p.base, p.escritor);
    gastos = GastosDrift(p.base, p.escritor);
    bitacora = BitacoraDrift(p.base, p.escritor);
    importacion = ImportacionDrift(
      p.escritor,
      CombustibleDrift(p.base, p.escritor),
      gastos,
      bitacora,
      documentos,
    );
  });

  Future<PagoNuevo> pago(BorradorGasto g) async => revisarPago(
    g,
    hoy: hoy,
    linea: await bitacora.observar('v1').first,
    tableros: tableros,
  );

  String csv(TablaCsv tabla) => utf8.decode(
    escribirCsv(
      [for (final c in tabla.columnas) textoColumnaCsv(t, c)],
      [
        for (final f in tabla.filas) [for (final x in f) celdaCsv(t, x)],
      ],
    ),
  );

  Future<String> csvDocumentos() async => csv(
    tablaDocumentos(
      await documentos.observar('v1').first,
      perfilColombia,
      conPrivados: true,
    ),
  );

  Future<String> csvMultas() async => csv(
    tablaMultas(await documentos.observarMultas('v1').first, conPrivados: true),
  );

  Future<VistaPrevia> previa(String texto) async {
    final archivo = ArchivoCsv(leerCsv(utf8.encode(texto)));
    final (importador, clase) = reconocer(archivo, textos)!;
    return vistaPrevia(
      archivo,
      importador.mapear(archivo, clase),
      ContextoImportacion(
        hoy: hoy,
        linea: await bitacora.observar('v1').first,
        tableros: tableros,
        lineas: await gastos.observarLineas('v1').first,
        categorias: await gastos.observarCategorias().first,
        documentos: await documentos.observar('v1').first,
        multas: await documentos.observarMultas('v1').first,
      ),
      textos: textos,
      nuevoId: () => '0190d3f0-0000-7000-8000-${'${++ids}'.padLeft(12, '0')}',
    );
  }

  /// Las líneas de costo que cuentan: las de gastos que siguen en la bitácora.
  Future<int> lineasVivas() async =>
      (await p.base
              .customSelect(
                'SELECT count(*) AS n FROM cost_lines c '
                'JOIN entries e ON e.id = c.entry_id '
                'WHERE c.deleted_at IS NULL AND e.deleted_at IS NULL',
              )
              .getSingle())
          .read<int>('n');

  const soat = BorradorDocumento(
    tipo: 'soat',
    entidad: 'Aseguradora Ficticia',
    referencia: 'POL-123',
    nota: 'Nota del SOAT',
  );
  final soatConFechas = BorradorDocumento(
    tipo: soat.tipo,
    desde: Fecha(2026, 3, 1),
    vence: Fecha(2027, 2, 28),
    entidad: soat.entidad,
    referencia: soat.referencia,
    nota: soat.nota,
  );

  Future<void> anotar() async {
    await documentos.guardar(
      'v1',
      soatConFechas,
      pago: await pago(
        gastoDeDocumento(
          soatConFechas,
          fecha: Fecha(2026, 3, 1),
          importe: aCentesimas(400000),
          categoria: 'insurance',
          descripcion: 'SOAT',
        ),
      ),
    );
    await documentos.guardar(
      'v1',
      BorradorDocumento(
        tipo: codigoDocumentoPropio,
        nombrePropio: '=1+1 permiso',
        vence: Fecha(2026, 12, 31),
      ),
    );
    await documentos.guardarMulta(
      'v1',
      BorradorMulta(
        fecha: Fecha(2026, 5, 1),
        motivo: '@SUMA(A1)',
        referencia: 'COMP-9',
        valor: aCentesimas(604275),
        nota: 'Nota de la multa',
      ),
      estado: (
        estado: EstadoMulta.pagada,
        pago: await pago(
          gastoDeMulta(
            fecha: Fecha(2026, 5, 10),
            importe: aCentesimas(604275),
            descripcion: 'Multa',
          ),
        ),
      ),
    );
    await documentos.guardarMulta(
      'v1',
      BorradorMulta(
        fecha: Fecha(2026, 6, 1),
        motivo: 'Mal parqueo',
        valor: aCentesimas(300000),
      ),
      estado: (estado: EstadoMulta.impugnada, pago: null),
    );
  }

  test('ida y vuelta: no se pierde nada, ni se duplica el dinero', () async {
    await anotar();
    final docs = await csvDocumentos();
    final multas = await csvMultas();
    // Neutralizado: la hoja de cálculo no lo toma por fórmula.
    expect(docs, contains("'=1+1 permiso"));
    expect(multas, contains("'@SUMA(A1)"));

    final antes = await documentos.observar('v1').first;
    final antesMultas = await documentos.observarMultas('v1').first;
    for (final d in antes) {
      await documentos.borrar(d.id);
    }
    for (final m in antesMultas) {
      await documentos.borrarMulta(m.id);
    }
    expect(await lineasVivas(), 0);

    final v = await previa(docs);
    expect(v.cuantas(EstadoFila.lista), 2);
    await importacion.importar('v1', v.aImportar);
    final w = await previa(multas);
    expect(w.cuantas(EstadoFila.lista), 2);
    await importacion.importar('v1', w.aImportar);

    final ahora = await documentos.observar('v1').first;
    expect(
      [
        for (final d in ahora)
          (d.tipo, d.nombrePropio, d.desde, d.vence, d.entidad, d.referencia),
      ],
      [
        for (final d in antes)
          (d.tipo, d.nombrePropio, d.desde, d.vence, d.entidad, d.referencia),
      ],
    );
    expect(ahora.last.nombrePropio, '=1+1 permiso');
    final s = ahora.firstWhere((d) => d.tipo == 'soat');
    expect(
      (s.nota, s.pago!.fecha, s.pago!.importe),
      ('Nota del SOAT', Fecha(2026, 3, 1), aCentesimas(400000)),
    );

    final ahoraMultas = await documentos.observarMultas('v1').first;
    expect(
      [
        for (final m in ahoraMultas)
          (m.fecha, m.motivo, m.referencia, m.valor, m.estado, m.fechaPago),
      ],
      [
        for (final m in antesMultas)
          (m.fecha, m.motivo, m.referencia, m.valor, m.estado, m.fechaPago),
      ],
    );
    final pagada = ahoraMultas.firstWhere(
      (m) => m.estado == EstadoMulta.pagada,
    );
    expect(pagada.pago!.importe, aCentesimas(604275));
    expect(await lineasVivas(), 2);

    // Otra vez el mismo archivo: todo repetido, nada se importa.
    final otra = await previa(docs);
    expect(otra.cuantas(EstadoFila.duplicada), 2);
    expect(otra.aImportar, isEmpty);
    final otraMultas = await previa(multas);
    expect(otraMultas.cuantas(EstadoFila.duplicada), 2);
  });

  test(
    'un pago que ya estaba en los gastos se vincula, no se anota otra vez',
    () async {
      await anotar();
      final docs = await csvDocumentos();
      final multas = await csvMultas();
      for (final d in await documentos.observar('v1').first) {
        await documentos.borrar(d.id);
      }
      for (final m in await documentos.observarMultas('v1').first) {
        await documentos.borrarMulta(m.id);
      }
      // Como si antes se hubiera importado el CSV de gastos.
      for (final g in [
        BorradorGasto(
          fecha: Fecha(2026, 3, 1),
          detalle: const GastoGeneral('insurance'),
          importe: aCentesimas(400000),
        ),
        BorradorGasto(
          fecha: Fecha(2026, 5, 10),
          detalle: const GastoGeneral('fine'),
          importe: aCentesimas(604275),
          recurrente: false,
        ),
      ]) {
        await gastos.guardar(
          'v1',
          g,
          revisarGasto(
            g,
            hoy: hoy,
            linea: await bitacora.observar('v1').first,
            tableros: tableros,
          ),
        );
      }
      final lineas = await gastos.observarLineas('v1').first;
      expect(await lineasVivas(), 2);

      final v = await previa(docs);
      final soatFila = v.filas.firstWhere(
        (f) => (f.contenido! as DocumentoListo).borrador.tipo == 'soat',
      );
      expect(soatFila.notas, [NotaDeFila.pagoVinculado]);
      await importacion.importar('v1', v.aImportar);
      await importacion.importar('v1', (await previa(multas)).aImportar);

      expect(await lineasVivas(), 2, reason: 'ningún pago nuevo');
      final s = (await documentos.observar('v1').first).firstWhere(
        (d) => d.tipo == 'soat',
      );
      expect(
        s.pago!.lineaId,
        lineas.firstWhere((l) => l.categoria == 'insurance').id,
      );
      final m = (await documentos.observarMultas('v1').first).firstWhere(
        (m) => m.estado == EstadoMulta.pagada,
      );
      expect(
        (m.fechaPago, m.pago!.lineaId),
        (
          Fecha(2026, 5, 10),
          lineas.firstWhere((l) => l.categoria == 'fine').id,
        ),
      );
    },
  );

  test('lo que no cuadra se explica fila por fila', () async {
    final docs = await previa(
      'Documento,Desde,Vence\n'
      'SOAT,2026-03-01,2026-02-01\n'
      ',2026-03-01,2027-02-28\n'
      'Permiso ficticio,,\n'
      'Tecnomecánica,2026-03-01,2027-02-28\n',
    );
    expect(
      [for (final f in docs.filas) f.problemas],
      [
        [
          const ProblemaDeFila(
            TipoProblema.fueraDeRango,
            columna: ColumnaCsv.vence,
            texto: '2026-02-01',
          ),
        ],
        [
          const ProblemaDeFila(
            TipoProblema.falta,
            columna: ColumnaCsv.documento,
            texto: '',
          ),
        ],
        [
          const ProblemaDeFila(
            TipoProblema.falta,
            columna: ColumnaCsv.vence,
            texto: '',
          ),
        ],
        isEmpty,
      ],
    );
    expect((docs.aImportar.single as DocumentoListo).borrador.tipo, 'rtm');

    final multas = await previa(
      r'Fecha,Motivo,Valor ($),Estado,Fecha de pago,Importe ($)'
      '\n'
      '2026-05-01,Uno,100,Rara,,\n'
      '2026-05-01,Dos,100,Pagada,,\n'
      '2026-05-01,Tres,100,Pagada,2026-04-01,100\n'
      '2026-05-01,Cuatro,,,,\n',
    );
    expect(
      [for (final f in multas.filas) f.problemas.map((x) => x.tipo)],
      [
        [TipoProblema.valorDesconocido],
        [TipoProblema.falta],
        [TipoProblema.fueraDeRango],
        isEmpty,
      ],
    );
    // Sin estado es pendiente, como al anotarla.
    expect(
      (multas.aImportar.single as MultaLista).estado,
      EstadoMulta.pendiente,
    );
  });
}
