import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/documents/domain/documentos.dart';
import 'package:rodaje/features/garage/domain/moto.dart';
import 'package:rodaje/features/maintenance/domain/falla.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/planner/domain/agenda.dart';
import 'package:rodaje/features/planner/domain/plan_de_moto.dart';
import 'package:rodaje/features/report/domain/anuncios.dart';
import 'package:rodaje/features/report/domain/informe.dart';
import 'package:rodaje/features/report/domain/valoracion.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';

// Datos ficticios.
void main() {
  final hoy = Fecha(2026, 12, 21);
  const moto = Moto(
    id: 'm',
    apodo: 'APODO-PRIVADO',
    marca: 'Ficticia',
    modelo: 'Uno',
    anio: 2022,
    cilindrajeCc: 150,
  );
  final linea = [
    Registro(
      id: 'r1',
      tipo: TipoRegistro.lectura,
      fecha: Fecha(2026, 3, 1),
      orden: 1000,
      lecturaM: kmAMetros(10000),
      totalM: kmAMetros(10000),
    ),
    Registro(
      id: 'r2',
      tipo: TipoRegistro.mantenimiento,
      fecha: Fecha(2026, 5, 1),
      orden: 1000,
      lecturaM: kmAMetros(12000),
      totalM: kmAMetros(12000),
      detalle: 'Cambiar aceite del motor',
      nota: 'NOTA-PRIVADA',
      importe: 12000000,
    ),
    Registro(
      id: 'r3',
      tipo: TipoRegistro.mantenimiento,
      fecha: Fecha(2026, 9, 1),
      orden: 1000,
      lecturaM: kmAMetros(15000),
      totalM: kmAMetros(15000),
      detalle: 'Revisar frenos',
    ),
  ];
  final lineas = [
    LineaCosto(
      id: 'l1',
      fecha: Fecha(2025, 12, 30),
      categoria: 'soat',
      grupo: GrupoCosto.propiedad,
      importe: 36500000,
    ),
    LineaCosto(
      id: 'l2',
      fecha: Fecha(2026, 5, 1),
      categoria: 'labor',
      grupo: GrupoCosto.mantenimiento,
      importe: 12000000,
    ),
  ];
  final anuncios = [
    for (final (i, (dias, pesos)) in [
      (10, 8900000),
      (40, 8400000),
      (70, 9300000),
      (400, 7000000),
    ].indexed)
      Anuncio(
        id: 'a$i',
        vistoEl: hoy.masDias(-dias),
        precio: pesos * 100,
        fuente: 'FUENTE-PRIVADA',
      ),
  ];
  final aceite = const Procedimiento(
    id: 'p',
    nombre: 'Aceite de motor',
    accion: Accion.reemplazar,
  );
  final agenda = Agenda(
    planes: [
      PlanEnAgenda(
        PlanDeMoto(
          id: 'plan',
          motoId: 'm',
          procedimiento: aceite,
          regla: Plan(procedimientoId: 'p', intervaloM: kmAMetros(3000)),
        ),
        const SituacionPlan(estado: EstadoPlan.vencido, restanteM: -400000),
      ),
    ],
  );
  final detalles = {
    'r2': DetalleMantenimiento(
      tipo: TipoIntervencion.correctivo,
      trabajos: [aceite],
      repuestos: const [RepuestoInforme('Aceite', marca: 'Marca ficticia')],
      descripcion: 'Descripción libre',
      conObservaciones: true,
    ),
    'r3': const DetalleMantenimiento(tipo: TipoIntervencion.revisionGeneral),
  };
  FotoDeMoto foto(String letra, int mes) => FotoDeMoto(
    sha256: letra * 64,
    mime: 'image/jpeg',
    fecha: Fecha(2026, mes, 1),
    tipo: TipoRegistro.mantenimiento,
  );

  final legal = situacionLegal(
    [
      Documento(
        id: 'd1',
        motoId: 'm',
        tipo: 'soat',
        desde: Fecha(2026, 3, 1),
        vence: Fecha(2027, 2, 28),
        entidad: 'ASEGURADORA-PRIVADA',
        referencia: 'POLIZA-PRIVADA',
        nota: 'NOTA-DOC-PRIVADA',
      ),
      Documento(
        id: 'd2',
        motoId: 'm',
        tipo: codigoDocumentoPropio,
        nombrePropio: 'Permiso ficticio',
        desde: Fecha(2026, 1, 1),
      ),
    ],
    [
      Multa(
        id: 'x1',
        motoId: 'm',
        fecha: Fecha(2026, 8, 1),
        estado: EstadoMulta.pendiente,
        motivo: 'MOTIVO-PRIVADO',
        referencia: 'COMPARENDO-PRIVADO',
        valor: 60427500,
      ),
      Multa(
        id: 'x2',
        motoId: 'm',
        fecha: Fecha(2026, 2, 1),
        estado: EstadoMulta.anulada,
      ),
    ],
    perfil: perfilColombia,
    hoy: hoy,
  );

  InformeVenta armar(SeleccionInforme s, {bool conLegal = true}) =>
      armarInforme(
        DatosInforme(
          moto: moto,
          linea: linea,
          tableros: const [],
          fallas: [
            Falla(
              id: 'f1',
              fecha: Fecha(2026, 10, 1),
              sintoma: 'Ruido al frenar',
              gravedad: GravedadFalla.moderada,
              parte: ParteDeMoto.frenos,
            ),
            Falla(
              id: 'f2',
              fecha: Fecha(2026, 4, 1),
              sintoma: 'Ya arreglada',
              gravedad: GravedadFalla.leve,
              reparacionId: 'r2',
            ),
          ],
          agenda: agenda,
          lineas: lineas,
          valoracion: valorar(anuncios: anuncios, ajustes: const [], hoy: hoy),
          anuncios: anuncios,
          ajustes: const [Ajuste('Llanta trasera por cambiar', -5)],
          fotos: [foto('a', 9), foto('b', 5)],
          mantenimientos: detalles,
          legal: conLegal ? legal : null,
        ),
        s,
        hoy: hoy,
        bytes: {'b' * 64: Uint8List(4)},
      );

  test('pedir las fotos sin elegir ninguna es omitirlas', () {
    final i = armar(const SeleccionInforme().alternar(SeccionInforme.fotos));
    expect((i.fotos, i.omitidas.last), (null, SeccionInforme.fotos));
  });

  test('una foto que no se pudo leer sale sin contenido', () {
    final i = armar(
      SeleccionInforme(fotos: {'a' * 64}).alternar(SeccionInforme.fotos),
    );
    expect(i.fotos!.single.bytes, isNull);
  });

  test('por defecto: sin lo financiero, los documentos ni las fotos', () {
    final i = armar(const SeleccionInforme());
    expect(i.omitidas, [
      SeccionInforme.financiero,
      SeccionInforme.documentos,
      SeccionInforme.fotos,
    ]);
    expect((i.financiero, i.documentos), (null, null));
    expect(i.fotos, isNull);
    final g = i.general!;
    expect(
      (g.marca, g.modelo, g.anio, g.cilindrajeCc),
      ('Ficticia', 'Uno', 2022, 150),
    );
    expect(
      (g.distanciaM, g.desde, g.registros, g.mantenimientos),
      (kmAMetros(15000), Fecha(2026, 3, 1), 3, 2),
    );
    final filas = i.mantenimiento!.filas;
    expect(
      [for (final m in filas) m.fecha],
      [Fecha(2026, 9, 1), Fecha(2026, 5, 1)],
      reason: 'del más reciente al más antiguo',
    );
    expect(filas.every((m) => m.nota == null), isTrue);
  });

  test('cada mantenimiento lleva todo lo suyo en campos propios', () {
    final m = armar(const SeleccionInforme()).mantenimiento!;
    final f = m.filas.last;
    expect(f.tipo, TipoIntervencion.correctivo);
    expect(f.trabajos.single.accion, Accion.reemplazar);
    expect(f.repuestos.single.marca, 'Marca ficticia');
    expect(f.descripcion, 'Descripción libre');
    expect(m.hayObservaciones, isTrue);
  });

  test('sin el historial no se dice nada de él', () {
    final i = armar(
      const SeleccionInforme(conNotas: true)
          .alternar(SeccionInforme.mantenimiento)
          .alternar(SeccionInforme.pendientes),
    );
    expect(i.mantenimiento, isNull);
    expect(i.conNotas, isFalse, reason: 'no hay notas que incluir');
    expect(i.conTextoLibre, isFalse, reason: 'la descripción no viaja');
  });

  test('lo pendiente: fallas sin arreglar y planes vencidos', () {
    final p = armar(const SeleccionInforme()).pendientes!;
    expect([for (final f in p.fallas) f.sintoma], ['Ruido al frenar']);
    expect(p.planes.single.procedimiento.nombre, 'Aceite de motor');
    expect(p.planes.single.pasadoM, 400000);
  });

  test('la valoración, con lo invertido aparte y sin el precio de compra', () {
    final v = armar(const SeleccionInforme()).valoracion!;
    expect((v.rango!.bajo, v.rango!.alto), (840000000, 930000000));
    expect((v.vigentes, v.bajaConfianza), (3, true));
    expect((v.desde, v.hasta), (hoy.masDias(-70), hoy.masDias(-10)));
    expect(v.invertido, {
      GrupoCosto.propiedad: 36500000,
      GrupoCosto.mantenimiento: 12000000,
    });
    expect(v.ajustes.single.porcentaje, -5);
  });

  test('quitar las reparaciones pendientes las nombra como omitidas', () {
    final i = armar(
      const SeleccionInforme().alternar(SeccionInforme.pendientes),
    );
    expect(i.pendientes, isNull);
    expect(i.omitidas, contains(SeccionInforme.pendientes));
  });

  test('las notas y lo financiero solo si se piden', () {
    final i = armar(
      SeleccionInforme(conNotas: true, fotos: {'b' * 64, 'z' * 64})
          .alternar(SeccionInforme.financiero)
          .alternar(SeccionInforme.documentos)
          .alternar(SeccionInforme.fotos),
    );
    expect(i.mantenimiento!.filas.last.nota, 'NOTA-PRIVADA');
    expect(
      [for (final a in i.financiero!) (a.anio, a.total)],
      [(2025, 36500000), (2026, 12000000)],
    );
    expect(
      [for (final f in i.fotos!) f.fecha],
      [Fecha(2026, 5, 1)],
      reason: 'solo la elegida; la que ya no existe no sale',
    );
    expect(i.fotos!.single.bytes, hasLength(4));
    expect(i.omitidas, isEmpty);
  });

  test('los documentos: estado y vencimiento, y cuántas multas pendientes', () {
    final d = armar(
      const SeleccionInforme().alternar(SeccionInforme.documentos),
    ).documentos!;
    expect(d.documentos, [
      (
        nombre: 'SOAT',
        estado: EstadoVigencia.vigente,
        vence: Fecha(2027, 2, 28),
      ),
      (nombre: 'Tecnomecánica', estado: EstadoVigencia.sinBase, vence: null),
      (nombre: 'Permiso ficticio', estado: EstadoVigencia.sinBase, vence: null),
    ]);
    // La anulada no cuenta; el valor y el número no viajan.
    expect(d.multasPendientes, 1);
  });

  test('sin la situación cargada, los documentos salen como omitidos', () {
    final i = armar(
      const SeleccionInforme().alternar(SeccionInforme.documentos),
      conLegal: false,
    );
    expect(i.documentos, isNull);
    expect(i.omitidas, contains(SeccionInforme.documentos));
  });
}
