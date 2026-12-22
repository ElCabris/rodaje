import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/core/fotos.dart';
import 'package:rodaje/features/documents/data/documentos_drift.dart';
import 'package:rodaje/features/documents/domain/documentos.dart';
import 'package:rodaje/features/expenses/data/gastos_drift.dart';
import 'package:rodaje/features/expenses/domain/gasto.dart';
import 'package:rodaje/features/garage/data/motos_drift.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';

import '../../apoyo/base_de_prueba.dart';

void main() {
  late BaseDePrueba p;
  late DocumentosDrift documentos;
  late GastosDrift gastos;
  late BitacoraDrift bitacora;
  late MotosDrift motos;
  final hoy = Fecha(2026, 12, 21);

  setUp(() async {
    p = await BaseDePrueba.abrir();
    await p.conMoto();
    documentos = DocumentosDrift(p.base, p.escritor);
    gastos = GastosDrift(p.base, p.escritor);
    bitacora = BitacoraDrift(p.base, p.escritor);
    motos = MotosDrift(p.base, p.escritor);
  });
  tearDown(() => p.base.close());

  Future<PagoNuevo> pagar(BorradorGasto g) async => revisarPago(
    g,
    hoy: hoy,
    linea: await bitacora.observar('v1').first,
    tableros: await motos.observarTableros('v1').first,
  );

  final soat = BorradorDocumento(
    tipo: 'soat',
    desde: Fecha(2026, 3, 15),
    vence: Fecha(2027, 3, 14),
    entidad: 'Aseguradora Ficticia',
    referencia: 'POLIZA-FICTICIA-1',
    nota: 'nota privada',
  );

  Future<PagoNuevo> pagoSoat() => pagar(
    gastoDeDocumento(
      soat,
      fecha: Fecha(2026, 3, 10),
      importe: aCentesimas(560000),
      categoria: 'insurance',
      descripcion: 'SOAT',
    ),
  );

  Future<List<LineaCosto>> lineas() => gastos.observarLineas('v1').first;
  Future<int> renglones() async =>
      (await p.base.select(p.base.changeLog).get()).length;

  group('documentos', () {
    test(
      'con su pago: el dinero queda solo en los gastos, repartido',
      () async {
        final id = await documentos.guardar('v1', soat, pago: await pagoSoat());

        final [d] = await documentos.observar('v1').first;
        expect(d.id, id);
        expect((d.tipo, d.desde, d.vence), ('soat', soat.desde, soat.vence));
        expect((d.entidad, d.referencia), (soat.entidad, soat.referencia));
        expect(d.pago?.importe, aCentesimas(560000));
        expect(d.pago?.fecha, Fecha(2026, 3, 10));

        final [l] = await lineas();
        expect(l.categoria, 'insurance');
        expect(l.importe, aCentesimas(560000));
        // Cubre del 15 de marzo al 14 de marzo siguiente, incluido.
        final reparto = l.reparto! as RepartoTiempo;
        expect(
          (reparto.desde, reparto.hasta),
          (Fecha(2026, 3, 15), Fecha(2027, 3, 15)),
        );
        final [r] = await bitacora.observar('v1').first;
        expect(r.titulo, 'SOAT');
        expect(r.importe, aCentesimas(560000));
      },
    );

    test('sin pago no inventa dinero', () async {
      await documentos.guardar('v1', soat);
      expect(await lineas(), isEmpty);
      expect((await documentos.observar('v1').first).single.pago, isNull);
    });

    test('todo queda en change_log, en la misma transacción', () async {
      final antes = await renglones();
      await documentos.guardar('v1', soat, pago: await pagoSoat());
      final log = await p.base.select(p.base.changeLog).get();
      expect(
        {for (final l in log.skip(antes)) l.tableName$},
        {'entries', 'cost_lines', 'vehicle_documents'},
      );
      final doc = await p.base.select(p.base.vehicleDocuments).getSingle();
      expect(doc.hlc, isNotEmpty);
      expect(doc.deviceId, 'prueba');
      expect(doc.id, matches(RegExp(r'^[0-9a-f-]{36}$')));
      expect(doc.id[14], '7', reason: 'UUIDv7');
    });

    test('una regla rota no escribe nada', () async {
      final antes = await renglones();
      final malo = await pagar(
        gastoDeDocumento(
          soat,
          fecha: hoy.masDias(5),
          importe: 1,
          categoria: 'insurance',
          descripcion: 'SOAT',
        ),
      );
      expect(malo.revision.sePuedeGuardar, isFalse, reason: 'fecha futura');
      await expectLater(
        documentos.guardar('v1', soat, pago: malo),
        throwsArgumentError,
      );
      await expectLater(
        documentos.guardar(
          'v1',
          const BorradorDocumento(tipo: codigoDocumentoPropio),
        ),
        throwsArgumentError,
      );
      expect(await renglones(), antes);
    });

    test('corregir, agregar el pago después y deshacer', () async {
      final id = await documentos.guardar('v1', soat);
      final otra = BorradorDocumento(
        tipo: 'soat',
        desde: soat.desde,
        vence: Fecha(2027, 3, 13),
        referencia: 'POLIZA-FICTICIA-2',
        fotos: const [Foto(sha256: _sha, mime: 'image/jpeg', bytes: 10)],
      );
      final deshacer = await documentos.editar(
        id,
        otra,
        pago: await pagoSoat(),
      );
      final leido = await documentos.leer(id);
      expect(leido.vence, Fecha(2027, 3, 13));
      expect(leido.referencia, 'POLIZA-FICTICIA-2');
      expect(leido.entidad, isNull);
      expect(leido.fotos.single.sha256, _sha);
      expect(await lineas(), hasLength(1));
      await expectLater(
        documentos.editar(id, otra, pago: await pagoSoat()),
        throwsStateError,
        reason: 'el pago que ya tiene se corrige como gasto',
      );

      await deshacer();
      expect((await documentos.leer(id)).vence, soat.vence);
      expect((await documentos.leer(id)).fotos, isEmpty);
      expect(await lineas(), isEmpty);
    });

    test('la foto es del documento y no de un registro', () async {
      final id = await documentos.guardar(
        'v1',
        const BorradorDocumento(
          tipo: 'rtm',
          vence: null,
          desde: null,
          fotos: [Foto(sha256: _sha, mime: 'image/jpeg', bytes: 10)],
        ).copiaCon(vence: Fecha(2027, 1, 1)),
      );
      final a = await p.base.select(p.base.attachments).getSingle();
      expect((a.documentId, a.entryId, a.kind), (id, null, 'document'));
    });

    test('borrar quita también su pago, y deshacer lo devuelve', () async {
      final id = await documentos.guardar('v1', soat, pago: await pagoSoat());
      final deshacer = await documentos.borrar(id);
      expect(await documentos.observar('v1').first, isEmpty);
      expect(await lineas(), isEmpty);
      await deshacer();
      expect(await documentos.observar('v1').first, hasLength(1));
      expect(await lineas(), hasLength(1));
    });

    test(
      'si se borra el gasto en la bitácora, el documento queda sin pago',
      () async {
        await documentos.guardar('v1', soat, pago: await pagoSoat());
        final [r] = await bitacora.observar('v1').first;
        await bitacora.borrar(r.id);
        expect((await documentos.observar('v1').first).single.pago, isNull);
      },
    );

    test('observarTodos trae los de cada moto', () async {
      await documentos.guardar('v1', soat);
      final [d] = await documentos.observarTodos().first;
      expect(d.motoId, 'v1');
    });
  });

  group('multas', () {
    final multa = BorradorMulta(
      fecha: Fecha(2026, 4, 1),
      motivo: 'C02',
      referencia: 'COMPARENDO-FICTICIO',
      valor: aCentesimas(604275),
    );

    Future<PagoNuevo> pagoMulta(Fecha fecha, num pesos) => pagar(
      gastoDeMulta(
        fecha: fecha,
        importe: aCentesimas(pesos),
        descripcion: 'Multa C02',
      ),
    );

    test('se anota pendiente y sin dinero', () async {
      await documentos.guardarMulta('v1', multa);
      final [m] = await documentos.observarMultas('v1').first;
      expect(m.estado, EstadoMulta.pendiente);
      expect(
        (m.motivo, m.referencia, m.valor),
        ('C02', multa.referencia, multa.valor),
      );
      expect(m.pago, isNull);
      expect(await lineas(), isEmpty);
    });

    test(
      'pagada crea un solo gasto de multas; anulada no deja dinero',
      () async {
        final id = await documentos.guardarMulta('v1', multa);
        await documentos.cambiarEstado(
          id,
          EstadoMulta.pagada,
          pago: await pagoMulta(Fecha(2026, 4, 20), 302137.5),
        );
        var [m] = await documentos.observarMultas('v1').first;
        expect(m.estado, EstadoMulta.pagada);
        expect(m.fechaPago, Fecha(2026, 4, 20));
        expect(m.pago?.importe, aCentesimas(302137.5));
        final [l] = await lineas();
        expect((l.categoria, l.recurrente), ('fine', false));

        // Pagar de nuevo reemplaza el pago: nunca hay dos.
        await documentos.cambiarEstado(
          id,
          EstadoMulta.pagada,
          pago: await pagoMulta(Fecha(2026, 4, 21), 604275),
        );
        expect((await lineas()).single.importe, aCentesimas(604275));

        for (final estado in [EstadoMulta.anulada, EstadoMulta.impugnada]) {
          await documentos.cambiarEstado(id, estado);
          [m] = await documentos.observarMultas('v1').first;
          expect((m.estado, m.fechaPago, m.pago), (estado, null, null));
          expect(await lineas(), isEmpty);
        }
      },
    );

    test('deshacer el pago devuelve el estado anterior', () async {
      final id = await documentos.guardarMulta('v1', multa);
      final deshacer = await documentos.cambiarEstado(
        id,
        EstadoMulta.pagada,
        pago: await pagoMulta(Fecha(2026, 4, 20), 604275),
      );
      await deshacer();
      final [m] = await documentos.observarMultas('v1').first;
      expect((m.estado, m.fechaPago), (EstadoMulta.pendiente, null));
      expect(await lineas(), isEmpty);
    });

    test('pagada exige su pago, de una fecha posible', () async {
      final id = await documentos.guardarMulta('v1', multa);
      await expectLater(
        documentos.cambiarEstado(id, EstadoMulta.pagada),
        throwsArgumentError,
      );
      await expectLater(
        documentos.cambiarEstado(
          id,
          EstadoMulta.anulada,
          pago: await pagoMulta(Fecha(2026, 4, 20), 1),
        ),
        throwsArgumentError,
      );
      await expectLater(
        documentos.cambiarEstado(
          id,
          EstadoMulta.pagada,
          pago: await pagoMulta(Fecha(2026, 3, 20), 1),
        ),
        throwsArgumentError,
      );
      expect(await lineas(), isEmpty);
    });

    test('se puede anotar ya pagada, en una sola transacción', () async {
      final antes = await renglones();
      await documentos.guardarMulta(
        'v1',
        multa,
        estado: (
          estado: EstadoMulta.pagada,
          pago: await pagoMulta(Fecha(2026, 4, 20), 604275),
        ),
      );
      final [m] = await documentos.observarMultas('v1').first;
      expect((m.estado, m.fechaPago), (EstadoMulta.pagada, Fecha(2026, 4, 20)));
      expect(await lineas(), hasLength(1));
      final log = (await p.base.select(p.base.changeLog).get()).skip(antes);
      expect({for (final l in log) l.hlc}.length, log.length);
    });

    test('corregir datos y estado juntos se deshace de una vez', () async {
      final id = await documentos.guardarMulta('v1', multa);
      final deshacer = await documentos.editarMulta(
        id,
        BorradorMulta(fecha: Fecha(2026, 4, 3), motivo: 'C35'),
        estado: (
          estado: EstadoMulta.pagada,
          pago: await pagoMulta(Fecha(2026, 4, 20), 100),
        ),
      );
      var [m] = await documentos.observarMultas('v1').first;
      expect((m.motivo, m.estado), ('C35', EstadoMulta.pagada));
      await deshacer();
      [m] = await documentos.observarMultas('v1').first;
      expect(
        (m.motivo, m.estado, m.fecha),
        ('C02', EstadoMulta.pendiente, multa.fecha),
      );
      expect(await lineas(), isEmpty);
    });

    test('sin estado nuevo, corregir no toca lo pagado', () async {
      final id = await documentos.guardarMulta('v1', multa);
      await documentos.cambiarEstado(
        id,
        EstadoMulta.pagada,
        pago: await pagoMulta(Fecha(2026, 4, 20), 100),
      );
      await documentos.editarMulta(
        id,
        BorradorMulta(fecha: multa.fecha, motivo: 'otro'),
      );
      final [m] = await documentos.observarMultas('v1').first;
      expect(
        (m.estado, m.pago?.importe),
        (EstadoMulta.pagada, aCentesimas(100)),
      );
      await expectLater(
        documentos.editarMulta(id, BorradorMulta(fecha: Fecha(2026, 4, 21))),
        throwsArgumentError,
        reason: 'la multa quedaría después de su pago',
      );
    });

    test('corregir y borrar con su pago', () async {
      final id = await documentos.guardarMulta('v1', multa);
      await documentos.editarMulta(
        id,
        BorradorMulta(fecha: Fecha(2026, 4, 2), valor: aCentesimas(500000)),
      );
      var [m] = await documentos.observarMultas('v1').first;
      expect(
        (m.fecha, m.motivo, m.valor),
        (Fecha(2026, 4, 2), null, aCentesimas(500000)),
      );
      await documentos.cambiarEstado(
        id,
        EstadoMulta.pagada,
        pago: await pagoMulta(Fecha(2026, 4, 20), 500000),
      );
      final deshacer = await documentos.borrarMulta(id);
      expect(await documentos.observarMultas('v1').first, isEmpty);
      expect(await lineas(), isEmpty);
      await deshacer();
      [m] = await documentos.observarMultas('v1').first;
      expect(m.estado, EstadoMulta.pagada);
      expect(await lineas(), hasLength(1));
    });
  });

  test('la situación de una moto según el perfil', () async {
    await documentos.guardar('v1', soat);
    await documentos.guardar(
      'v1',
      BorradorDocumento(
        tipo: codigoDocumentoPropio,
        nombrePropio: 'Permiso ficticio ',
        vence: Fecha(2026, 12, 1),
      ),
    );
    await documentos.guardarMulta(
      'v1',
      BorradorMulta(fecha: Fecha(2026, 4, 1), valor: aCentesimas(100000)),
    );
    final s = situacionLegal(
      await documentos.observar('v1').first,
      await documentos.observarMultas('v1').first,
      perfil: perfilColombia,
      hoy: hoy,
    );
    expect(
      [for (final (t, v) in s.obligatorios) (t.codigo, v.estado)],
      [('soat', EstadoVigencia.vigente), ('rtm', EstadoVigencia.sinBase)],
    );
    expect(s.propios.single.nombre, 'Permiso ficticio');
    expect(s.propios.single.clave, 'custom:permiso ficticio');
    expect(s.propios.single.vigencia.estado, EstadoVigencia.vencido);
    expect(s.multas.totalPendiente, aCentesimas(100000));
  });
}

const _sha = '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

extension on BorradorDocumento {
  BorradorDocumento copiaCon({Fecha? vence}) => BorradorDocumento(
    tipo: tipo,
    nombrePropio: nombrePropio,
    desde: desde,
    vence: vence ?? this.vence,
    entidad: entidad,
    referencia: referencia,
    nota: nota,
    fotos: fotos,
  );
}
