import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/documents/domain/documentos.dart';
import 'package:rodaje/features/fuel/domain/consumo_de_moto.dart';
import 'package:rodaje/features/fuel/domain/tanqueada.dart';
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
  final sinBase = PlanEnAgenda(
    PlanDeMoto(
      id: 'plan2',
      motoId: 'm',
      procedimiento: aceite,
      regla: Plan(procedimientoId: 'p', intervaloM: kmAMetros(3000)),
    ),
    const SituacionPlan(estado: EstadoPlan.sinBase),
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
  // Tres llenos: dos tanques de 100 km con 1 galón.
  final tanqueadas = [
    for (var i = 0; i < 3; i++)
      RegistroTanqueada(
        id: 't$i',
        fecha: Fecha(2026, 6, 1 + i),
        ml: galonesAMl(1),
        completa: true,
        total: 1600000,
        totalM: kmAMetros(12000 + 100 * i),
        estacion: 'ESTACION-PRIVADA',
      ),
  ];
  final tableros = [
    Tablero(
      TramoOdometro(
        id: 's1',
        seq: 1,
        lecturaInicialM: kmAMetros(10000),
        aperturaM: kmAMetros(10000),
      ),
      Fecha(2026, 3, 1),
    ),
  ];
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

  InformeVenta armar(
    SeleccionInforme s, {
    bool conLegal = true,
    List<Anuncio>? conAnuncios,
    List<FotoDeMoto>? conFotos,
    List<RegistroTanqueada>? conTanqueadas,
    Agenda? conAgenda,
    List<Registro>? conLinea,
    Fecha? elDia,
  }) => armarInforme(
    DatosInforme(
      moto: moto,
      linea: conLinea ?? linea,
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
      agenda: conAgenda ?? agenda,
      lineas: lineas,
      valoracion: valorar(
        anuncios: conAnuncios ?? anuncios,
        ajustes: const [],
        hoy: hoy,
      ),
      anuncios: conAnuncios ?? anuncios,
      ajustes: const [Ajuste('Llanta trasera por cambiar', -5)],
      fotos: conFotos ?? [foto('a', 9), foto('b', 5)],
      mantenimientos: detalles,
      tanqueadas: conTanqueadas ?? tanqueadas,
      consumo: analizarConsumo(
        tanqueadas: conTanqueadas ?? tanqueadas,
        tableros: tableros,
        capacidadMl: galonesAMl(3),
      ),
      legal: conLegal ? legal : null,
    ),
    s,
    hoy: elDia ?? hoy,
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

  test('una foto marcada como factura llega como factura', () {
    final i = armar(
      SeleccionInforme(
        fotos: {'a' * 64, 'b' * 64},
        facturas: {'b' * 64, 'z' * 64},
      ).alternar(SeccionInforme.fotos),
    );
    expect([for (final f in i.fotos!) f.esFactura], [false, true]);
  });

  test('sin fotos guardadas no hay nada que omitir', () {
    for (final s in [
      const SeleccionInforme(),
      const SeleccionInforme().alternar(SeccionInforme.fotos),
    ]) {
      final i = armar(s, conFotos: const []);
      expect(i.fotos, isEmpty);
      expect(i.omitidas, isNot(contains(SeccionInforme.fotos)));
    }
  });

  test('por defecto, solo la moto, sus mantenimientos y lo pendiente', () {
    final i = armar(const SeleccionInforme());
    expect(i.omitidas, [
      SeccionInforme.consumo,
      SeccionInforme.financiero,
      SeccionInforme.documentos,
      SeccionInforme.fotos,
    ], reason: 'la valoración que falta no se cuenta como omitida');
    expect((i.consumo, i.financiero, i.documentos), (null, null, null));
    expect((i.valoracion, i.fotos), (null, null));
    final g = i.general!;
    expect(
      (g.marca, g.modelo, g.anio, g.cilindrajeCc),
      ('Ficticia', 'Uno', 2022, 150),
    );
    expect(
      (g.distanciaM, g.desde, g.hasta, g.registros),
      (kmAMetros(15000), Fecha(2026, 3, 1), Fecha(2026, 9, 1), 3),
    );
    expect((g.leidoEl, g.inicioM), (Fecha(2026, 9, 1), kmAMetros(10000)));
    final filas = i.mantenimiento!.filas;
    expect(
      [for (final m in filas) m.fecha],
      [Fecha(2026, 9, 1), Fecha(2026, 5, 1)],
      reason: 'del más reciente al más antiguo',
    );
    expect(filas.every((m) => m.nota == null), isTrue);
  });

  test('los km se fechan con su lectura, no con el último registro', () {
    Registro gasto(Fecha f) => Registro(
      id: 'g${f.mes}',
      tipo: TipoRegistro.gasto,
      fecha: f,
      orden: 1000,
    );
    final g = armar(
      const SeleccionInforme(),
      conLinea: [gasto(Fecha(2026, 2, 1)), ...linea, gasto(Fecha(2026, 11, 1))],
    ).general!;
    expect((g.hasta, g.leidoEl), (Fecha(2026, 11, 1), Fecha(2026, 9, 1)));
    expect(
      (g.desde, g.inicioM),
      (Fecha(2026, 2, 1), null),
      reason: 'no se sabe con cuántos km empezó',
    );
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
    final p = armar(
      const SeleccionInforme(),
      conAgenda: Agenda(planes: [...agenda.planes, sinBase]),
    ).pendientes!;
    expect([for (final f in p.fallas) f.sintoma], ['Ruido al frenar']);
    expect(p.vencidos.single.procedimiento.nombre, 'Aceite de motor');
    expect(p.vencidos.single.pasadoM, 400000);
    expect((p.planes, p.planesSinBase), (2, 1));
  });

  test('sin planes se sabe que no los hay', () {
    final p = armar(
      const SeleccionInforme(),
      conAgenda: const Agenda(planes: []),
    ).pendientes!;
    expect(p.planes, 0);
    expect(p.vencidos, isEmpty);
  });

  test('la valoración, solo si se pide', () {
    final v = armar(
      const SeleccionInforme().alternar(SeccionInforme.valoracion),
    ).valoracion!;
    expect((v.rango.bajo, v.rango.alto), (840000000, 930000000));
    expect((v.vigentes, v.bajaConfianza), (3, true));
    expect((v.desde, v.hasta), (hoy.masDias(-70), hoy.masDias(-10)));
    expect(v.ajustes.single.porcentaje, -5);
  });

  test('con 2 anuncios no hay valoración, ni pidiéndola', () {
    final i = armar(
      const SeleccionInforme().alternar(SeccionInforme.valoracion),
      conAnuncios: anuncios.take(2).toList(),
    );
    expect(i.valoracion, isNull);
    expect(i.omitidas, isNot(contains(SeccionInforme.valoracion)));
  });

  test('el consumo, con las cifras de siempre y la tabla solo si se pide', () {
    final pedido = const SeleccionInforme().alternar(SeccionInforme.consumo);
    final c = armar(pedido).consumo!;
    expect(c.promedio!.valor!.kmPorGalon, closeTo(100, .1));
    expect((c.promedio!.n, c.promedio!.calidad), (2, Calidad.definitiva));
    expect((c.desde, c.hasta), (Fecha(2026, 6, 1), Fecha(2026, 6, 3)));
    expect(c.autonomia!.llenoKm, closeTo(300, .5));
    expect(c.tanqueadas, isNull);

    final t = armar(pedido.con(conTanqueadas: true)).consumo!.tanqueadas!;
    expect([for (final x in t) x.fecha.dia], [3, 2, 1]);
    expect(t.first, (
      fecha: Fecha(2026, 6, 3),
      distanciaM: kmAMetros(12200),
      ml: galonesAMl(1),
      llena: true,
    ));
    expect(
      armar(const SeleccionInforme(conTanqueadas: true)).consumo,
      isNull,
      reason: 'la tabla sola no trae el consumo',
    );
  });

  group('la última medición del consumo, a los 12.200 km del 3 de junio,', () {
    final medida = Fecha(2026, 6, 3);
    ConsumoAntiguo? antiguo({
      required int lecturaDias,
      required int km,
      int? informeDias,
    }) => armar(
      const SeleccionInforme().alternar(SeccionInforme.consumo),
      conLinea: [
        Registro(
          id: 'r',
          tipo: TipoRegistro.lectura,
          fecha: medida.masDias(lecturaDias),
          orden: 1000,
          lecturaM: kmAMetros(km),
          totalM: kmAMetros(km),
        ),
      ],
      elDia: medida.masDias(informeDias ?? lecturaDias),
    ).consumo!.antiguo;

    test('es reciente hasta 90 días y 1.000 km después', () {
      expect(antiguo(lecturaDias: 0, km: 12200), isNull);
      expect(antiguo(lecturaDias: 90, km: 13200), isNull);
    });

    test('es antigua si la moto siguió más de 1.000 km', () {
      final a = antiguo(lecturaDias: 10, km: 13201)!;
      expect((a.hasta, a.distanciaM), (medida, kmAMetros(12200)));
      expect(a.diasAlInforme, isNull, reason: 'el informe es de esos días');
    });

    test('es antigua si hay lecturas más de 90 días después', () {
      expect(antiguo(lecturaDias: 91, km: 12201)!.diasAlInforme, 91);
    });

    test('es antigua si el informe se hace mucho después', () {
      final a = antiguo(lecturaDias: 0, km: 12200, informeDias: 200)!;
      expect(a.diasAlInforme, 200);
    });
  });

  test('sin muestra suficiente el consumo no lleva cifra', () {
    final pedido = const SeleccionInforme().alternar(SeccionInforme.consumo);
    final uno = armar(
      pedido,
      conTanqueadas: tanqueadas.take(1).toList(),
    ).consumo!;
    expect((uno.hayTanqueadas, uno.promedio), (true, null));
    expect((uno.autonomia, uno.desde, uno.hasta), (null, null, null));
    expect(uno.antiguo, isNull);
    expect(armar(pedido, conTanqueadas: []).consumo!.hayTanqueadas, isFalse);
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
          .alternar(SeccionInforme.consumo)
          .alternar(SeccionInforme.financiero)
          .alternar(SeccionInforme.documentos)
          .alternar(SeccionInforme.fotos),
    );
    expect(i.mantenimiento!.filas.last.nota, 'NOTA-PRIVADA');
    expect(
      [for (final a in i.financiero!.anios) (a.anio, a.total)],
      [(2025, 36500000), (2026, 12000000)],
    );
    expect(i.financiero!.desde, Fecha(2026, 3, 1));
    expect(
      i.financiero!.anios.first.porGrupo.keys,
      [GrupoCosto.propiedad],
      reason: 'un grupo sin gastos ese año no va en cero',
    );
    expect(i.financiero!.invertido, {
      GrupoCosto.propiedad: 36500000,
      GrupoCosto.mantenimiento: 12000000,
    });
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
