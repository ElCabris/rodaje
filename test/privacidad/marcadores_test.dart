@Timeout(Duration(seconds: 10))
library;

import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/composicion.dart';
import 'package:rodaje/data/csv/csv.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/pdf/informe_pdf.dart';
import 'package:rodaje/features/documents/domain/documentos.dart';
import 'package:rodaje/features/expenses/domain/gasto.dart';
import 'package:rodaje/features/expenses/domain/revisar_gasto.dart';
import 'package:rodaje/features/fuel/domain/revisar.dart';
import 'package:rodaje/features/fuel/domain/tanqueada.dart';
import 'package:rodaje/features/maintenance/domain/falla.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/maintenance/domain/revisar_intervencion.dart';
import 'package:rodaje/features/report/domain/anuncios.dart';
import 'package:rodaje/features/report/domain/csv.dart';
import 'package:rodaje/features/report/domain/informe.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';
import 'package:rodaje/l10n/textos.g.dart';
import 'package:rodaje/l10n/textos_venta.dart';

import '../apoyo/base_de_prueba.dart';
import '../apoyo/fotos_de_prueba.dart';
import '../apoyo/texto_pdf.dart';

/// docs/06: un informe con marcadores en cada campo sensible, y ninguno puede
/// aparecer en el PDF ni en el CSV. Los marcadores no tienen espacios para
/// que el PDF, que escribe palabra por palabra, los guarde enteros.
const _siempreFuera = [
  'PLACA-SECRETA',
  'VIN-SECRETO',
  'TALLER-SECRETO',
  'MECANICO-SECRETO',
  'DIRECCION-SECRETA',
  'FUENTE-SECRETA',
  'APODO-SECRETO',
  // Lo que se encontró en un trabajo: el informe solo dice que hay algo.
  'HALLAZGO-SECRETO',
];
const _notas = ['NOTA-MANTENIMIENTO', 'NOTA-TANQUEO', 'NOTA-GASTO'];
const _estacion = 'ESTACION-SECRETA';

/// Números de póliza y de comparendo y sus notas: nunca en el informe. La
/// aseguradora y el motivo tampoco: el informe solo lleva el estado.
const _deDocumentos = [
  'POLIZA-SECRETA',
  'COMPARENDO-SECRETO',
  'NOTA-DOCUMENTO',
  'NOTA-MULTA',
];
const _soloEstado = ['ASEGURADORA-SECRETA', 'MOTIVO-SECRETO'];

void main() {
  final t = lookupTextos(const Locale('es'));
  final hoy = Fecha(2026, 12, 21);
  late BaseDePrueba p;
  late ProviderContainer c;

  setUp(() async {
    p = await BaseDePrueba.abrir();
    await p.conMoto();
    await p.escritor.transaccion(
      (e) => e.actualizar(
        p.base.vehicles,
        'v1',
        const VehiclesCompanion(
          nickname: Value('APODO-SECRETO'),
          licensePlate: Value('PLACA-SECRETA'),
          vin: Value('VIN-SECRETO'),
        ),
      ),
    );
    final entorno = await Entorno.abrir(p.base);
    c = ProviderContainer(
      overrides: [
        entornoProvider.overrideWith((_) => entorno),
        hoyProvider.overrideWithValue(() => hoy),
        fotosProvider.overrideWithValue(FotosDePrueba()),
      ],
    );
    addTearDown(c.dispose);
    // Sin quien los escuche, los providers se pausan y no ven los cambios.
    c.listen(datosInformeProvider, (_, _) {});
    c.listen(tanqueadasProvider, (_, _) {});
    c.listen(categoriasProvider, (_, _) {});

    Future<T> listo<T extends Object>(Provider<T?> provider) async {
      final hecho = Completer<T>();
      final sub = c.listen(provider, (_, v) {
        if (v != null && !hecho.isCompleted) hecho.complete(v);
      }, fireImmediately: true);
      try {
        return await hecho.future.timeout(const Duration(seconds: 5));
      } finally {
        sub.close();
      }
    }

    Future<RevisionContexto> contexto() async {
      final d = await listo(datosInformeProvider);
      return (linea: d.linea, tableros: d.tableros);
    }

    var ctx = await contexto();
    final servicio = BorradorIntervencion(
      fecha: Fecha(2026, 4, 2),
      lecturaM: kmAMetros(11000),
      descripcion: 'TrabajoVisible',
      taller: 'TALLER-SECRETO',
      mecanico: 'MECANICO-SECRETO',
      nota: 'NOTA-MANTENIMIENTO',
      manoDeObra: aCentesimas(50000),
    );
    await entorno.taller.guardar(
      'v1',
      servicio,
      revisarIntervencion(
        servicio,
        hoy: hoy,
        linea: ctx.linea,
        tableros: ctx.tableros,
      ),
    );
    ctx = await contexto();
    final conPartes = BorradorIntervencion(
      fecha: Fecha(2026, 4, 3),
      lecturaM: kmAMetros(11100),
      tipo: TipoIntervencion.correctivo,
      trabajos: const [
        Trabajo('sistema.air_filter.clean', hallazgo: 'HALLAZGO-SECRETO'),
      ],
      repuestos: [
        Repuesto(
          'RepuestoVisible',
          marca: 'MarcaVisible',
          referencia: 'RefVisible',
          importe: aCentesimas(7654321),
        ),
      ],
      taller: 'TALLER-SECRETO',
      mecanico: 'MECANICO-SECRETO',
    );
    await entorno.taller.guardar(
      'v1',
      conPartes,
      revisarIntervencion(
        conPartes,
        hoy: hoy,
        linea: ctx.linea,
        tableros: ctx.tableros,
      ),
    );
    // La dirección no se puede escribir desde la app: se pone a mano.
    await p.escritor.transaccion((e) async {
      for (final l in await p.base.select(p.base.places).get()) {
        await e.actualizar(
          p.base.places,
          l.id,
          const PlacesCompanion(address: Value('DIRECCION-SECRETA')),
        );
      }
    });

    ctx = await contexto();
    final tanqueo = BorradorTanqueada(
      fecha: Fecha(2026, 5, 1),
      lecturaM: kmAMetros(11500),
      ml: galonesAMl(2),
      precioUnitario: aCentesimas(16543),
      completa: true,
      estacion: _estacion,
      nota: 'NOTA-TANQUEO',
    );
    await entorno.combustible.guardar(
      'v1',
      tanqueo,
      revisarTanqueada(
        tanqueo,
        hoy: hoy,
        linea: ctx.linea,
        tableros: ctx.tableros,
        previas: const [],
        capacidadMl: null,
      ),
    );

    ctx = await contexto();
    final gasto = BorradorGasto(
      fecha: Fecha(2026, 6, 1),
      detalle: const GastoGeneral('parking'),
      importe: aCentesimas(5000),
      descripcion: 'GastoVisible',
      nota: 'NOTA-GASTO',
    );
    await entorno.gastos.guardar(
      'v1',
      gasto,
      revisarGasto(gasto, hoy: hoy, linea: ctx.linea, tableros: ctx.tableros),
    );

    ctx = await contexto();
    final falla = BorradorFalla(
      fecha: Fecha(2026, 7, 1),
      sintoma: 'FallaVisible',
      nota: 'NOTA-FALLA',
    );
    await entorno.fallas.guardar(
      'v1',
      falla,
      revisarFalla(falla, hoy: hoy, linea: ctx.linea, tableros: ctx.tableros),
    );

    for (final precio in [8000000, 8500000, 9000000]) {
      await entorno.anuncios.agregar(
        'v1',
        DatosAnuncio(
          vistoEl: Fecha(2026, 12, 1),
          precio: aCentesimas(precio),
          fuente: 'FUENTE-SECRETA',
        ),
      );
    }

    await entorno.documentos.guardar(
      'v1',
      BorradorDocumento(
        tipo: 'soat',
        desde: Fecha(2026, 3, 1),
        vence: Fecha(2027, 2, 28),
        entidad: 'ASEGURADORA-SECRETA',
        referencia: 'POLIZA-SECRETA',
        nota: 'NOTA-DOCUMENTO',
      ),
    );
    await entorno.documentos.guardarMulta(
      'v1',
      BorradorMulta(
        fecha: Fecha(2026, 8, 1),
        motivo: 'MOTIVO-SECRETO',
        referencia: 'COMPARENDO-SECRETO',
        valor: aCentesimas(604275),
        nota: 'NOTA-MULTA',
      ),
    );
  });

  Future<DatosInforme> datos() async {
    for (var i = 0; i < 100; i++) {
      final d = c.read(datosInformeProvider);
      if (d != null &&
          d.anuncios.length == 3 &&
          d.fallas.isNotEmpty &&
          d.tanqueadas.isNotEmpty &&
          d.mantenimientos.length == 2 &&
          d.legal?.multas.pendientes == 1) {
        return d;
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    throw StateError('Los datos del informe no cargaron');
  }

  final todo = SeleccionInforme(
    secciones: SeccionInforme.values.toSet(),
    conTanqueadas: true,
  );

  Future<String> pdf(SeleccionInforme s) async => latin1.decode(
    await generarInformePdf(
      armarInforme(await datos(), s, hoy: hoy),
      t,
      comprimir: false,
    ),
  );

  test('el PDF no lleva ningún dato privado, aunque se incluya todo', () async {
    final s = await pdf(todo);
    expectSinComprimir(s);
    // Y el que de verdad se comparte, comprimido, tiene lo mismo.
    final compartido = await generarInformePdf(
      armarInforme(await datos(), todo, hoy: hoy),
      t,
    );
    expect(textoDelPdf(compartido), textoDelPdf(latin1.encode(s)));
    for (final m in [
      ..._siempreFuera,
      ..._notas,
      ..._deDocumentos,
      ..._soloEstado,
      _estacion,
      'NOTA-FALLA',
      // El precio del galón y lo que costó un repuesto.
      '16.543',
      '7.654.321',
    ]) {
      expect(s, isNot(contains(m)), reason: m);
    }
    // Control: lo que sí se comparte se encuentra en el mismo archivo.
    for (final visible in [
      'TrabajoVisible',
      'RepuestoVisible',
      'MarcaVisible',
      'RefVisible',
      'observaciones',
      'FallaVisible',
      'Ficticia',
      'SOAT',
      'declarada',
    ]) {
      expect(s, contains(visible), reason: visible);
    }
  });

  test('cada sección, sola, no trae nada de las demás', () async {
    const propio = {
      SeccionInforme.general: ['Ficticia', 'Registros anotados'],
      SeccionInforme.mantenimiento: [
        'TrabajoVisible',
        'RepuestoVisible',
        'Mantenimientos anotados',
        'observaciones',
      ],
      SeccionInforme.consumo: ['2,00 gal', 'Muestra insuficiente'],
      SeccionInforme.financiero: ['Dinero invertido', r'$ 7.704.321'],
      SeccionInforme.pendientes: ['FallaVisible', 'Fallas sin arreglar'],
      SeccionInforme.documentos: ['SOAT', 'Multas pendientes'],
      SeccionInforme.valoracion: ['Valor comercial', r'$ 8.000.000'],
    };
    for (final sola in propio.keys) {
      final s = textoDelPdf(
        latin1.encode(
          await pdf(SeleccionInforme(secciones: {sola}, conTanqueadas: true)),
        ),
      );
      for (final MapEntry(key: seccion, value: marcas) in propio.entries) {
        for (final m in marcas) {
          expect(
            s.contains(m),
            seccion == sola,
            reason: '«$m» con solo ${sola.name}',
          );
        }
      }
    }
  });

  test('la nota del mantenimiento sale solo si se pide', () async {
    final s = await pdf(todo.con(conNotas: true));
    expect(s, contains('NOTA-MANTENIMIENTO'));
    for (final m in [..._siempreFuera, ..._deDocumentos, _estacion]) {
      expect(s, isNot(contains(m)), reason: m);
    }
  });

  Future<String> csv(ConjuntoCsv conjunto, {required bool conPrivados}) async {
    final d = await datos();
    final tanqueadas = await c.read(tanqueadasProvider.future);
    final categorias = await c.read(categoriasProvider.future);
    final tabla = switch (conjunto) {
      ConjuntoCsv.historial => tablaHistorial(
        d.linea,
        conPrivados: conPrivados,
      ),
      ConjuntoCsv.gastos => tablaGastos(d.lineas, {
        for (final k in categorias) k.codigo: k,
      }),
      ConjuntoCsv.tanqueadas => tablaTanqueadas(
        tanqueadas,
        conPrivados: conPrivados,
      ),
      ConjuntoCsv.documentos => tablaDocumentos(
        await c.read(documentosProvider.future),
        perfilColombia,
        conPrivados: conPrivados,
      ),
      ConjuntoCsv.multas => tablaMultas(
        await c.read(multasProvider.future),
        conPrivados: conPrivados,
      ),
    };
    return utf8.decode(
      escribirCsv(
        [for (final col in tabla.columnas) textoColumnaCsv(t, col)],
        [
          for (final f in tabla.filas) [for (final x in f) celdaCsv(t, x)],
        ],
      ),
    );
  }

  test('ningún CSV lleva datos privados por defecto', () async {
    for (final conjunto in ConjuntoCsv.values) {
      final s = await csv(conjunto, conPrivados: false);
      for (final m in [
        ..._siempreFuera,
        ..._notas,
        ..._deDocumentos,
        _estacion,
        'NOTA-FALLA',
      ]) {
        expect(s, isNot(contains(m)), reason: '$m en ${conjunto.name}');
      }
    }
    // Control: los documentos y las multas sí salen, sin lo privado.
    expect(
      await csv(ConjuntoCsv.documentos, conPrivados: false),
      contains('SOAT'),
    );
    expect(
      await csv(ConjuntoCsv.multas, conPrivados: false),
      contains('MOTIVO-SECRETO'),
    );
    // Control: el historial sí trae lo que se comparte.
    expect(
      await csv(ConjuntoCsv.historial, conPrivados: false),
      allOf(contains('TrabajoVisible'), contains('GastoVisible')),
    );
  });

  test(
    'con lo privado pedido salen notas y estación, nunca lo demás',
    () async {
      final historial = await csv(ConjuntoCsv.historial, conPrivados: true);
      final tanqueadas = await csv(ConjuntoCsv.tanqueadas, conPrivados: true);
      expect(historial, allOf([for (final n in _notas) contains(n)]));
      expect(tanqueadas, contains(_estacion));
      final documentos = await csv(ConjuntoCsv.documentos, conPrivados: true);
      final multas = await csv(ConjuntoCsv.multas, conPrivados: true);
      expect(
        documentos,
        allOf(contains('POLIZA-SECRETA'), contains('NOTA-DOCUMENTO')),
      );
      expect(
        multas,
        allOf(contains('COMPARENDO-SECRETO'), contains('NOTA-MULTA')),
      );
      for (final s in [historial, tanqueadas, documentos, multas]) {
        for (final m in _siempreFuera) {
          expect(s, isNot(contains(m)), reason: m);
        }
      }
    },
  );
}

typedef RevisionContexto = ({List<Registro> linea, List<Tablero> tableros});
