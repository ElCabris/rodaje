import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/data/csv/csv.dart';
import 'package:rodaje/features/expenses/domain/gasto.dart';
import 'package:rodaje/features/fuel/domain/tanqueada.dart';
import 'package:rodaje/features/report/domain/csv.dart';
import 'package:rodaje/features/report/domain/importar.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';
import 'package:rodaje/l10n/textos.g.dart';
import 'package:rodaje/l10n/textos_venta.dart';

import '../../apoyo/base_de_prueba.dart' show tableroInicial;

final _t = lookupTextos(const Locale('es'));
final _textos = textosCsv(_t);
final _tableros = [Tablero(tableroInicial, Fecha(2026, 3, 1))];
const _categorias = [
  CategoriaGasto('fuel', 'Combustible', GrupoCosto.combustible),
  CategoriaGasto('part', 'Repuestos', GrupoCosto.mantenimiento),
  CategoriaGasto('parking', 'Parqueadero', GrupoCosto.operacion),
  CategoriaGasto('other', 'Otros', GrupoCosto.operacion),
];

ArchivoCsv _archivo(String texto) => ArchivoCsv(leerCsv(utf8.encode(texto)));

/// Lo mismo que guarda la pantalla de exportar.
ArchivoCsv _exportado(TablaCsv tabla) => ArchivoCsv(
  leerCsv(
    escribirCsv(
      [for (final c in tabla.columnas) textoColumnaCsv(_t, c)],
      [
        for (final f in tabla.filas) [for (final c in f) celdaCsv(_t, c)],
      ],
    ),
  ),
);

VistaPrevia _previa(
  ArchivoCsv archivo, {
  Mapeo? mapeo,
  List<Registro> linea = const [],
  List<RegistroTanqueada> tanqueadas = const [],
  List<LineaCosto> lineas = const [],
  bool conDuplicados = false,
}) {
  var n = 0;
  final reconocido = reconocer(archivo, _textos)!;
  return vistaPrevia(
    archivo,
    mapeo ?? reconocido.$1.mapear(archivo, reconocido.$2),
    ContextoImportacion(
      hoy: Fecha(2026, 12, 21),
      linea: linea,
      tableros: _tableros,
      tanqueadas: tanqueadas,
      lineas: lineas,
      categorias: _categorias,
    ),
    textos: _textos,
    nuevoId: () => 'i${++n}',
    conDuplicados: conDuplicados,
  );
}

void main() {
  group('formato propio', () {
    test('una tanqueada exportada vuelve igual, con la estación que tenía '
        'un apóstrofo de más', () {
      final original = RegistroTanqueada(
        id: 'x',
        fecha: Fecha(2026, 4, 15),
        ml: galonesAMl(1.8),
        completa: false,
        total: 2880000,
        precioUnitario: 1600000,
        lecturaM: kmAMetros(10145),
        totalM: kmAMetros(10145),
        nivelDespuesPct: 70,
        faltaAnterior: true,
        estacion: '=Estación de prueba',
      );
      final archivo = _exportado(
        tablaTanqueadas([original], conPrivados: true),
      );
      expect(archivo.filas.single, contains("'=Estación de prueba"));
      expect(reconocer(archivo, _textos)!.$2, ClaseImportacion.tanqueadas);

      final fila = _previa(archivo).filas.single;
      expect(fila.estado, EstadoFila.lista);
      final b = (fila.contenido! as TanqueadaLista).borrador;
      expect(b.fecha, original.fecha);
      expect(b.ml, original.ml);
      expect(b.total, original.total);
      expect(b.precioUnitario, original.precioUnitario);
      expect(b.unidad, UnidadVolumen.galon);
      expect(b.completa, isFalse);
      expect(b.nivelDespuesPct, 70);
      expect(b.faltaAnterior, isTrue);
      expect(b.lecturaM, original.lecturaM);
      expect(b.estacion, '=Estación de prueba');
    });

    test('el apóstrofo solo se quita en una exportación propia', () {
      final archivo = _archivo(
        "Fecha,Galones,Total,Estación\n2026-04-15,1.8,28800,'=Otra\n",
      );
      final fila = _previa(
        archivo,
        mapeo: const ImportadorGenerico()
            .mapear(archivo, ClaseImportacion.tanqueadas)
            .con(decimales: Decimales.punto),
      ).filas.single;
      expect((fila.contenido! as TanqueadaLista).borrador.estacion, "'=Otra");
      expect(sinNeutralizar("'=SUMA(A1)"), '=SUMA(A1)');
      expect(sinNeutralizar("'hola"), "'hola");
    });

    test('del historial salen las lecturas y el resto se omite con su '
        'motivo', () {
      Registro r(TipoRegistro tipo, int dia, {int? km}) => Registro(
        id: '$dia',
        tipo: tipo,
        fecha: Fecha(2026, 4, dia),
        orden: 0,
        lecturaM: km == null ? null : kmAMetros(km),
        totalM: km == null ? null : kmAMetros(km),
      );
      final archivo = _exportado(
        tablaHistorial([
          r(TipoRegistro.lectura, 1, km: 10000),
          r(TipoRegistro.tanqueada, 2, km: 10100),
          r(TipoRegistro.gasto, 3),
          r(TipoRegistro.mantenimiento, 4, km: 10200),
          r(TipoRegistro.lectura, 5, km: 10300),
        ]),
      );
      final filas = _previa(archivo).filas;
      expect(filas.map((f) => f.estado), [
        EstadoFila.lista,
        EstadoFila.omitida,
        EstadoFila.omitida,
        EstadoFila.omitida,
        EstadoFila.lista,
      ]);
      expect(filas.map((f) => f.omision), [
        null,
        MotivoOmision.usaCsvTanqueadas,
        MotivoOmision.usaCsvGastos,
        MotivoOmision.noSeImporta,
        null,
      ]);
      expect(filas.map((f) => f.numero), [2, 3, 4, 5, 6]);
    });
  });

  group('otro programa', () {
    test('columnas por su nombre, y lo que falta para poder importar', () {
      final completo = _archivo('Date;Odometer;Gallons;Price;Total\n');
      expect(
        const ImportadorGenerico().detectar(completo),
        ClaseImportacion.tanqueadas,
      );
      final m = const ImportadorGenerico().mapear(
        completo,
        ClaseImportacion.tanqueadas,
      );
      expect(m.columnas, {
        ColumnaCsv.fecha: 0,
        ColumnaCsv.odometro: 1,
        ColumnaCsv.galones: 2,
        ColumnaCsv.precioUnitario: 3,
        ColumnaCsv.total: 4,
      });
      expect(m.faltan, isEmpty);

      final pobre = _archivo('Fecha;Galones\n');
      expect(
        const ImportadorGenerico()
            .mapear(pobre, ClaseImportacion.tanqueadas)
            .faltan,
        {FaltaEnMapeo.dosDeTres},
      );
      expect(
        const ImportadorGenerico()
            .mapear(pobre, ClaseImportacion.gastos)
            .faltan,
        {FaltaEnMapeo.importe},
      );
      expect(const Mapeo(clase: ClaseImportacion.lecturas).faltan, {
        FaltaEnMapeo.fecha,
        FaltaEnMapeo.odometro,
      });
      expect(
        const ImportadorGenerico().detectar(_archivo('Nombre;Total\n')),
        isNull,
      );
    });

    test('una columna lleva un solo dato', () {
      final m = const Mapeo(
        clase: ClaseImportacion.gastos,
        columnas: {ColumnaCsv.fecha: 0, ColumnaCsv.importe: 1},
      ).conColumna(ColumnaCsv.detalle, 1);
      expect(m.columnas, {ColumnaCsv.fecha: 0, ColumnaCsv.detalle: 1});
      expect(m.conColumna(ColumnaCsv.detalle, null).columnas, {
        ColumnaCsv.fecha: 0,
      });
    });

    test('coma decimal y punto de miles, como en Colombia', () {
      final archivo = _archivo(
        'Fecha;Kilometraje;Galones;Precio por galón;Total\n'
        r'15/04/2026;10.145;1,8;$ 16.000;$ 28.800'
        '\n'
        '20/04/2026;10.300,5;2,25;16.000,50;36.001,13\n',
      );
      final m = const ImportadorGenerico().mapear(
        archivo,
        ClaseImportacion.tanqueadas,
      );
      expect(m.decimales, Decimales.coma);
      final [a, b] = _previa(archivo, mapeo: m).filas;
      final ta = (a.contenido! as TanqueadaLista).borrador;
      expect(ta.fecha, Fecha(2026, 4, 15));
      expect(ta.lecturaM, kmAMetros(10145));
      expect(ta.ml, galonesAMl(1.8));
      expect(ta.precioUnitario, 1600000);
      expect(ta.total, 2880000);
      final tb = (b.contenido! as TanqueadaLista).borrador;
      expect(tb.lecturaM, 10300500);
      expect(tb.precioUnitario, 1600050);
      expect(tb.total, 3600113);
    });

    test('con coma decimal, «1.8» no se lee como dieciocho', () {
      final archivo = _archivo('Fecha;Galones;Total\n15/04/2026;1.8;28.800\n');
      final fila = _previa(
        archivo,
        mapeo: const ImportadorGenerico()
            .mapear(archivo, ClaseImportacion.tanqueadas)
            .con(decimales: Decimales.coma),
      ).filas.single;
      expect(fila.estado, EstadoFila.conErrores);
      expect(fila.problemas, [
        const ProblemaDeFila(
          TipoProblema.noEsNumero,
          columna: ColumnaCsv.galones,
          texto: '1.8',
        ),
      ]);
    });

    test('el separador decimal se decide por las cifras sin duda', () {
      expect(
        decimalesDe(_archivo('a\n1.800\n2.5\n3.75\n'), [0]),
        Decimales.punto,
      );
      expect(decimalesDe(_archivo('a\n1.800\n2,5\n'), [0]), Decimales.coma);
      // Si todas pueden ser miles, como en Colombia.
      expect(decimalesDe(_archivo('a\n1.800\n28.800\n'), [0]), Decimales.coma);
    });

    test('el orden de la fecha se decide por las que no dejan duda', () {
      // Así exporta una app en inglés: primero el mes.
      final ingles = _archivo(
        'Date,Odometer\n'
        '03/04/2026,10100\n'
        '04/20/2026,10200\n',
      );
      expect(ordenFechaImporta(ingles, 0), isTrue);
      final m = const ImportadorGenerico().mapear(
        ingles,
        ClaseImportacion.lecturas,
      );
      expect(m.ordenFecha, OrdenFecha.mesDia);
      expect(
        [for (final f in _previa(ingles, mapeo: m).filas) f.contenido!.fecha],
        [Fecha(2026, 3, 4), Fecha(2026, 4, 20)],
      );

      // La misma columna leída al revés: la segunda fecha no existe.
      final alReves = _previa(
        ingles,
        mapeo: m.con(ordenFecha: OrdenFecha.diaMes),
      ).filas;
      expect(alReves.first.contenido!.fecha, Fecha(2026, 4, 3));
      expect(alReves.last.problemas.single.tipo, TipoProblema.fechaInexistente);

      expect(
        ordenFechaDe(_archivo('Fecha\n20/04/2026\n03/04/2026\n'), 0),
        OrdenFecha.diaMes,
      );
      // Si ninguna lo dice, primero el día, como en Colombia.
      expect(
        ordenFechaDe(_archivo('Fecha\n03/04/2026\n'), 0),
        OrdenFecha.diaMes,
      );
      expect(ordenFechaImporta(_archivo('Fecha\n2026-04-03\n'), 0), isFalse);
    });
  });

  group('cada fila', () {
    test('fechas que no existen, ilegibles, vacías o futuras', () {
      final archivo = _archivo(
        'Fecha;Kilometraje\n'
        '30/02/2026;10100\n'
        'mañana;10200\n'
        ';10300\n'
        '2027-01-05;10400\n'
        '2026-04-15 08:30;10500\n',
      );
      final filas = _previa(archivo).filas;
      expect(filas.map((f) => f.problemas.map((p) => p.tipo).toList()), [
        [TipoProblema.fechaInexistente],
        [TipoProblema.fechaIlegible],
        [TipoProblema.falta],
        isEmpty,
        isEmpty,
      ]);
      expect(filas[3].estado, EstadoFila.conErrores);
      expect(filas[3].hallazgos.map((h) => h.codigo), [Codigo.v2]);
      expect(filas[4].estado, EstadoFila.lista);
    });

    test('una tanqueada repetida en el archivo o ya guardada no se importa, '
        'salvo que se pida', () {
      final archivo = _archivo(
        'Fecha;Galones;Total\n'
        '15/04/2026;1,8;28.800\n'
        '15/04/2026;1,8;28.800\n'
        '20/04/2026;2;32.000\n',
      );
      final ya = RegistroTanqueada(
        id: 'ya',
        fecha: Fecha(2026, 4, 20),
        ml: galonesAMl(2),
        completa: true,
        total: 3200000,
      );
      final previa = _previa(archivo, tanqueadas: [ya]);
      expect(previa.filas.map((f) => f.estado), [
        EstadoFila.lista,
        EstadoFila.duplicada,
        EstadoFila.duplicada,
      ]);
      expect(previa.aImportar.map((f) => f.id), ['i1']);

      final todas = _previa(archivo, tanqueadas: [ya], conDuplicados: true);
      expect(todas.aImportar, hasLength(3));
      expect(
        (todas.aImportar[1] as TanqueadaLista).revision.hallazgos.map(
          (h) => h.codigo,
        ),
        contains(Codigo.l6),
      );
    });

    test('una lectura que retrocede bloquea, contra lo guardado y contra el '
        'mismo archivo', () {
      final archivo = _archivo(
        'Fecha;Kilometraje\n'
        '10/04/2026;10100\n'
        '12/04/2026;10050\n'
        '25/04/2026;10600\n',
      );
      final guardada = Registro(
        id: 'g',
        tipo: TipoRegistro.lectura,
        fecha: Fecha(2026, 4, 20),
        orden: 0,
        tableroId: 's1',
        lecturaM: kmAMetros(10500),
        totalM: kmAMetros(10500),
      );
      final filas = _previa(archivo, linea: [guardada]).filas;
      expect(filas.map((f) => f.estado), [
        EstadoFila.lista,
        EstadoFila.conErrores,
        EstadoFila.lista,
      ]);
      expect(filas[1].hallazgos.map((h) => h.codigo), [Codigo.l1]);
    });

    test('gastos: categoría por su nombre, otros si no se conoce, reembolso '
        'si es negativo y el combustible por su propio CSV', () {
      final archivo = _exportado(
        tablaGastos(
          [
            LineaCosto(
              id: 'a',
              fecha: Fecha(2026, 4, 2),
              categoria: 'part',
              grupo: GrupoCosto.mantenimiento,
              importe: 4500000,
            ),
            LineaCosto(
              id: 'b',
              fecha: Fecha(2026, 4, 3),
              categoria: 'fuel',
              grupo: GrupoCosto.combustible,
              importe: 2880000,
            ),
            LineaCosto(
              id: 'c',
              fecha: Fecha(2026, 4, 4),
              categoria: 'nueva',
              grupo: GrupoCosto.operacion,
              importe: -150000,
              recurrente: false,
            ),
          ],
          {for (final k in _categorias) k.codigo: k}
            ..['nueva'] = const CategoriaGasto(
              'nueva',
              'Algo nuevo',
              GrupoCosto.operacion,
            ),
        ),
      );
      final filas = _previa(archivo).filas;
      expect(filas.map((f) => f.estado), [
        EstadoFila.lista,
        EstadoFila.omitida,
        EstadoFila.conAdvertencias,
      ]);
      final repuesto = (filas[0].contenido! as GastoListo).borrador;
      expect((repuesto.detalle as GastoGeneral).categoria, 'part');
      expect(repuesto.importe, 4500000);
      expect(filas[1].omision, MotivoOmision.usaCsvTanqueadas);
      final reembolso = (filas[2].contenido! as GastoListo).borrador;
      expect((reembolso.detalle as GastoGeneral).categoria, 'other');
      expect(reembolso.esReembolso, isTrue);
      expect(reembolso.importeConSigno, -150000);
      expect(reembolso.recurrente, isFalse);
      expect(filas[2].notas, [NotaDeFila.categoriaComoOtros]);
    });

    test('un pago del mismo día y valor ya anotado es un posible duplicado, '
        'aunque venga de un mantenimiento', () {
      final archivo = _archivo(
        'Fecha;Categoría;Valor\n02/04/2026;Repuestos;45.000\n',
      );
      final fila = _previa(
        archivo,
        lineas: [
          LineaCosto(
            id: 'm',
            fecha: Fecha(2026, 4, 2),
            categoria: 'part',
            grupo: GrupoCosto.mantenimiento,
            importe: 4500000,
          ),
        ],
      ).filas.single;
      expect(fila.estado, EstadoFila.duplicada);
      expect(fila.seImporta, isFalse);
    });

    test('cifras que no lo son, o en cero, son errores de la fila', () {
      final archivo = _archivo(
        'Fecha;Galones;Total\n15/04/2026;=1+1;28.800\n16/04/2026;0;28.800\n',
      );
      final filas = _previa(archivo).filas;
      expect(filas.map((f) => f.problemas.single.tipo), [
        TipoProblema.noEsNumero,
        TipoProblema.fueraDeRango,
      ]);
    });
  });
}
