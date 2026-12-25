import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/data/pdf/informe_pdf.dart';
import 'package:rodaje/features/maintenance/domain/falla.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/report/domain/anuncios.dart';
import 'package:rodaje/features/report/domain/informe.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';
import 'package:rodaje/l10n/textos.g.dart';

import '../../apoyo/texto_pdf.dart';

// Datos ficticios.
void main() {
  final t = lookupTextos(const Locale('es'));
  final hoy = Fecha(2026, 12, 21);

  // Un PNG de 1×1 píxel.
  final png = base64.decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGP4z8DwHwAFAAH/'
    'iZk9HQAAAABJRU5ErkJggg==',
  );

  InformeVenta completo({
    List<SeccionInforme> omitidas = const [],
    bool conNotas = false,
    bool conValoracion = true,
  }) => InformeVenta(
    generado: hoy,
    omitidas: omitidas,
    conNotas: conNotas,
    general: omitidas.contains(SeccionInforme.general)
        ? null
        : GeneralInforme(
            marca: 'Ficticia',
            modelo: 'Uno',
            anio: 2022,
            cilindrajeCc: 150,
            distanciaM: kmAMetros(15000),
            lecturaM: kmAMetros(3000),
            leidoEl: Fecha(2026, 9, 1),
            inicioM: kmAMetros(12000),
            desde: Fecha(2026, 3, 1),
            hasta: Fecha(2026, 10, 1),
            registros: 3,
            tableros: 2,
          ),
    mantenimiento: omitidas.contains(SeccionInforme.mantenimiento)
        ? null
        : MantenimientosInforme([
            FilaMantenimiento(
              fecha: Fecha(2026, 9, 1),
              distanciaM: kmAMetros(15000),
              tipo: TipoIntervencion.preventivo,
              trabajos: const [
                Procedimiento(
                  id: 'p',
                  nombre: 'Llanta trasera (90/90)',
                  accion: Accion.reemplazar,
                ),
              ],
              nota: conNotas ? 'Nota-del-dueño' : null,
            ),
          ]),
    consumo: omitidas.contains(SeccionInforme.consumo)
        ? null
        : ConsumoInforme(
            hayTanqueadas: true,
            promedio: Resultado(
              Rendimiento(kmAMetros(300), galonesAMl(3)),
              calidad: Calidad.definitiva,
              n: 3,
            ),
            desde: Fecha(2026, 5, 1),
            hasta: Fecha(2026, 6, 1),
          ),
    financiero: omitidas.contains(SeccionInforme.financiero)
        ? null
        : FinancieroInforme(const [
            AnioFinanciero(2025, {GrupoCosto.mantenimiento: 2000000}),
            AnioFinanciero(2026, {
              GrupoCosto.mantenimiento: 10000000,
              GrupoCosto.operacion: 0,
            }),
          ], desde: Fecha(2025, 3, 1)),
    pendientes: omitidas.contains(SeccionInforme.pendientes)
        ? null
        : PendientesInforme(
            fallas: [
              FallaInforme(
                fecha: Fecha(2026, 10, 1),
                sintoma: 'Ruido al frenar 🙃',
                gravedad: GravedadFalla.moderada,
                parte: ParteDeMoto.frenos,
              ),
            ],
            vencidos: const [
              PlanVencido(
                Procedimiento(
                  id: 'p',
                  nombre: 'Aceite de motor',
                  accion: Accion.reemplazar,
                ),
                pasadoM: 400000,
              ),
            ],
            planes: 3,
            planesSinBase: 1,
          ),
    valoracion: !conValoracion
        ? null
        : ValoracionInforme(
            rango: const RangoVenta(
              bajo: 840000000,
              alto: 930000000,
              ajustes: {'Llanta trasera': (-42000000, -46500000)},
              ajustadoPorKm: false,
            ),
            bajaConfianza: true,
            vigentes: 3,
            ajustes: const [Ajuste('Llanta trasera', -5)],
            desde: Fecha(2026, 10, 12),
            hasta: Fecha(2026, 12, 11),
          ),
    documentos: omitidas.contains(SeccionInforme.documentos)
        ? null
        : DocumentosInforme(
            documentos: [
              (
                nombre: 'SOAT',
                estado: EstadoVigencia.proximo,
                vence: Fecha(2027, 1, 10),
              ),
              (
                nombre: 'Tecnomecánica',
                estado: EstadoVigencia.sinBase,
                vence: null,
              ),
              (
                nombre: 'Permiso ficticio',
                estado: EstadoVigencia.vencido,
                vence: null,
              ),
            ],
            multasPendientes: 2,
          ),
    fotos: omitidas.contains(SeccionInforme.fotos)
        ? null
        : [
            FotoInforme(
              fecha: Fecha(2026, 9, 1),
              tipo: TipoRegistro.mantenimiento,
              bytes: png,
              esFactura: true,
            ),
            FotoInforme(
              fecha: Fecha(2026, 9, 2),
              tipo: TipoRegistro.mantenimiento,
              bytes: Uint8List.fromList([1, 2, 3]),
            ),
          ],
  );

  Future<String> texto(InformeVenta i) async =>
      textoDelPdf(await generarInformePdf(i, t, comprimir: false));

  test('paraPdf cambia lo que Helvetica no dibuja', () {
    expect(paraPdf('−5 % – “sí” … ñandú'), '-5 % - "sí" ... ñandú');
    expect(paraPdf('ok 🙃'), 'ok ?');
  });

  test('dice quién declaró los datos y lo que nunca incluye', () async {
    final s = await texto(completo());
    expect(
      s,
      contains(
        'Los datos fueron anotados por el propietario y no '
        'están verificados por terceros.',
      ),
    );
    expect(
      s,
      contains(
        'Por privacidad no se incluyen los datos anotados como placa, VIN, '
        'estaciones, talleres, mecánicos ni direcciones. '
        'Tampoco las notas del propietario.',
      ),
    );
    expect(s, contains('Generado con Rodaje el 21 dic 2026.'));
  });

  test('con fotos, aclara que la exclusión no cubre las imágenes', () async {
    const aclaracion =
        'Esa exclusión cubre los datos escritos, no el contenido de las '
        'imágenes: una foto o una factura puede mostrarlos.';
    expect(await texto(completo()), contains(aclaracion));
    expect(
      await texto(completo(omitidas: [SeccionInforme.fotos])),
      isNot(contains(aclaracion)),
    );
  });

  test('sin valoración, solo lo dice en el aviso', () async {
    final s = await texto(completo(conValoracion: false));
    expect(s, contains('Este informe no incluye valoración.'));
    expect('aloración'.allMatches(s), hasLength(1));
    expect(s, isNot(contains('omitió')));
  });

  test('las secciones completas, con el valor y lo invertido aparte', () async {
    final s = await texto(completo());
    for (final esperado in [
      'Ficticia Uno 2022',
      'Resumen Distancia recorrida 15.000 km · última lectura: 1 sep 2026',
      '150 cc Distancia recorrida 15.000 km · última lectura: 1 sep 2026',
      'Registros desde 1 mar 2026, con 12.000 km',
      'Mantenimientos vencidos 1 vencido; de 1 plan faltan datos',
      '1 sep 2026 15.000 km Preventivo Cambiar llanta trasera (90/90)',
      'Consumo promedio 100,0 km/gal',
      'Cambiar aceite de motor: vencido hace 400 km',
      '1 plan no tiene datos suficientes para saber si venció.',
      'Ruido al frenar ?',
      'Frenos · Hay que revisarla pronto',
      r'$ 7.980.000 a $ 8.835.000',
      r'Según los anuncios $ 8.400.000 a $ 9.300.000',
      r'Llanta trasera, -5 % -$ 420.000 a -$ 465.000',
      'Con los ajustes del propietario',
      'Son precios pedidos en anuncios, no lo que se pagó.',
      'desde que empezó a anotar, el 1 mar 2025.',
      'No incluye lo que pagó al comprarla. Mantenimiento '
          r'$ 120.000 Operación $ 0 Total $ 120.000',
      // Un gasto de cero no es lo mismo que no haber anotado ninguno.
      r'2025 $ 20.000 Sin anotar $ 20.000',
      r'2026 $ 100.000 $ 0 $ 100.000',
      'Factura: Mantenimiento del 1 sep 2026',
      'Esta foto no se pudo incluir.',
    ]) {
      expect(s, contains(esperado));
    }
    expect(s, isNot(contains('omitió')));
    // Lo invertido va con el dinero, no con el valor.
    final orden = [
      for (final x in [
        'Historial financiero',
        'Dinero invertido',
        'Reparaciones pendientes',
        'Valor comercial estimado',
      ])
        s.indexOf(x),
    ];
    expect(orden, [...orden]..sort());
    expect(orden, isNot(contains(-1)));
  });

  test('lo invertido no se parte, esté donde esté en la página', () async {
    for (var filas = 0; filas < 40; filas++) {
      final s = await texto(
        InformeVenta(
          generado: hoy,
          omitidas: [
            for (final s in SeccionInforme.values)
              if (s != SeccionInforme.consumo &&
                  s != SeccionInforme.financiero &&
                  s != SeccionInforme.valoracion)
                s,
          ],
          conNotas: false,
          consumo: ConsumoInforme(
            hayTanqueadas: true,
            tanqueadas: [
              for (var n = 0; n < filas; n++)
                (fecha: hoy, distanciaM: null, ml: 5000, llena: true),
            ],
          ),
          financiero: completo().financiero,
        ),
      );
      // Entre el título y el total no hay ningún cambio de página.
      final bloque = RegExp(r'Dinero invertido.*?Total \$ 120\.000');
      expect(bloque.stringMatch(s), isNotNull, reason: '$filas filas');
      expect(bloque.stringMatch(s), isNot(contains('Página')));
    }
  });

  test('los documentos, declarados y sin números', () async {
    final s = await texto(completo());
    for (final esperado in [
      'Documentos y multas',
      'SOAT Por vencer, hasta el 10 ene 2027',
      'Tecnomecánica Sin vigencia declarada',
      'Permiso ficticio Vencido',
      'Multas pendientes Sí, 2 declaradas',
      'Declarado por el propietario: Rodaje no consulta a ninguna entidad.',
    ]) {
      expect(s, contains(esperado));
    }
  });

  test('nombra cada sección omitida en el aviso y en su lugar', () async {
    final s = await texto(
      completo(
        omitidas: [SeccionInforme.financiero, SeccionInforme.pendientes],
      ),
    );
    expect(
      s,
      contains(
        'El propietario no incluyó: historial financiero, reparaciones '
        'pendientes.',
      ),
    );
    expect('El propietario omitió esta sección.'.allMatches(s), hasLength(2));
    expect(s, isNot(contains('Ruido al frenar')));
  });

  test('distingue no tener planes, no deber nada y no saberlo', () async {
    Future<String> con({required int planes, int sinBase = 0}) => texto(
      InformeVenta(
        generado: hoy,
        omitidas: const [
          SeccionInforme.general,
          SeccionInforme.mantenimiento,
          SeccionInforme.consumo,
          SeccionInforme.financiero,
          SeccionInforme.documentos,
          SeccionInforme.fotos,
        ],
        conNotas: false,
        pendientes: PendientesInforme(planes: planes, planesSinBase: sinBase),
      ),
    );
    const nada = 'Ningún mantenimiento planeado está vencido.';
    const sinPlanes = 'No hay planes de mantenimiento anotados';
    const noSeSabe = '2 planes no tienen datos suficientes';

    final ninguno = await con(planes: 0);
    expect(ninguno, contains(sinPlanes));
    expect(ninguno, isNot(contains(nada)));

    final alDia = await con(planes: 2);
    expect(alDia, contains(nada));
    expect(alDia, isNot(contains(sinPlanes)));

    expect(ninguno, contains('Mantenimientos vencidos Sin planes anotados'));
    expect(alDia, contains('Mantenimientos vencidos 0 '));

    final sinBase = await con(planes: 2, sinBase: 2);
    expect(
      sinBase,
      contains('Mantenimientos vencidos De 2 planes faltan datos'),
    );
    expect(sinBase, contains(noSeSabe));
    expect(sinBase, isNot(contains(nada)));
  });

  test('dice hasta cuándo se midió el consumo si ya es antiguo', () async {
    Future<String> con(ConsumoAntiguo? antiguo) => texto(
      InformeVenta(
        generado: hoy,
        omitidas: [
          for (final s in SeccionInforme.values)
            if (s != SeccionInforme.consumo && s != SeccionInforme.valoracion)
              s,
        ],
        conNotas: false,
        consumo: ConsumoInforme(
          hayTanqueadas: true,
          promedio: Resultado(
            Rendimiento(kmAMetros(300), galonesAMl(3)),
            calidad: Calidad.definitiva,
            n: 3,
          ),
          desde: Fecha(2025, 5, 1),
          hasta: Fecha(2025, 6, 1),
          antiguo: antiguo,
        ),
      ),
    );
    const aviso =
        'Medido hasta el 1 jun 2025, a los 7.000 km. No hay mediciones '
        'posteriores.';
    const calidad = 'Calidad del cálculo Definitivo para el periodo medido';

    final reciente = await con(null);
    expect(reciente, contains(calidad));
    expect(reciente, isNot(contains('Medido hasta')));

    final siguio = await con(
      ConsumoAntiguo(hasta: Fecha(2025, 6, 1), distanciaM: kmAMetros(7000)),
    );
    expect(siguio, contains(calidad));
    expect(siguio, contains(aviso));
    expect(siguio, isNot(contains('días después')));

    final tarde = await con(
      ConsumoAntiguo(
        hasta: Fecha(2025, 6, 1),
        distanciaM: kmAMetros(7000),
        diasAlInforme: 1234,
      ),
    );
    expect(tarde, contains('$aviso El informe se generó 1.234 días después.'));
  });

  test('las fotos van de a dos y las facturas a todo el ancho', () async {
    FotoInforme foto({bool esFactura = false}) => FotoInforme(
      fecha: Fecha(2026, 9, 1),
      tipo: TipoRegistro.mantenimiento,
      bytes: png,
      esFactura: esFactura,
    );
    final crudo = latin1.decode(
      await generarInformePdf(
        InformeVenta(
          generado: hoy,
          omitidas: const [],
          conNotas: false,
          general: completo().general,
          mantenimiento: const MantenimientosInforme([]),
          consumo: const ConsumoInforme(hayTanqueadas: false),
          financiero: FinancieroInforme(const [], desde: hoy),
          pendientes: const PendientesInforme(),
          documentos: const DocumentosInforme(
            documentos: [],
            multasPendientes: 0,
          ),
          fotos: [foto(esFactura: true), foto(), foto()],
        ),
        t,
        comprimir: false,
      ),
    );
    // Cada imagen se dibuja con su matriz: ancho 0 0 alto x y.
    final anchos = [
      for (final m in RegExp(
        r'([\d.]+) 0 0 ([\d.]+) ([\d.]+) ([\d.]+) cm\s*/I\d+ Do',
      ).allMatches(crudo))
        double.parse(m[1]!),
    ];
    expect(anchos, hasLength(3), reason: crudo.length.toString());
    expect(anchos[0], closeTo(anchos[1], 1));
    expect(anchos[0], inInclusiveRange(240, 260));
    expect(anchos[2], greaterThan(500), reason: 'la factura');
  });

  test('la nota sale solo si el modelo la trae', () async {
    final s = await texto(completo(conNotas: true));
    expect(s, contains('Nota-del-dueño'));
    expect(s, isNot(contains('Tampoco las notas')));
  });

  test(
    'comprimido es un PDF válido, más pequeño y con el mismo texto',
    () async {
      final a = await generarInformePdf(completo(), t);
      final b = await generarInformePdf(completo(), t, comprimir: false);
      expect(latin1.decode(a.sublist(0, 5)), '%PDF-');
      expect(latin1.decode(a), contains('/FlateDecode'));
      expect(a.length, lessThan(b.length));
      expect(textoDelPdf(a), textoDelPdf(b));
    },
  );
}
