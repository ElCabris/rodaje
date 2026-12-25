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
            desde: Fecha(2026, 3, 1),
            registros: 3,
            mantenimientos: 1,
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
        : const [
            AnioFinanciero(2026, {GrupoCosto.mantenimiento: 12000000}),
          ],
    pendientes: omitidas.contains(SeccionInforme.pendientes)
        ? null
        : PendientesInforme([
            FallaInforme(
              fecha: Fecha(2026, 10, 1),
              sintoma: 'Ruido al frenar 🙃',
              gravedad: GravedadFalla.moderada,
              parte: ParteDeMoto.frenos,
            ),
          ], const []),
    valoracion: omitidas.contains(SeccionInforme.valoracion)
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
            faltan: 0,
            ajustes: const [Ajuste('Llanta trasera', -5)],
            desde: Fecha(2026, 10, 12),
            hasta: Fecha(2026, 12, 11),
            invertido: const {GrupoCosto.mantenimiento: 12000000},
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

  test('las secciones completas, con el valor y lo invertido aparte', () async {
    final s = await texto(completo());
    for (final esperado in [
      'Ficticia Uno 2022',
      'Distancia recorrida 15.000 km',
      '1 sep 2026 15.000 km Preventivo Cambiar llanta trasera (90/90)',
      'Consumo promedio 100,0 km/gal',
      'Ruido al frenar ?',
      'Frenos · Hay que revisarla pronto',
      r'$ 7.980.000 - $ 8.835.000',
      r'Según los anuncios $ 8.400.000 - $ 9.300.000',
      r'Llanta trasera, -5 % -$ 420.000 - -$ 465.000',
      'Con los ajustes del propietario',
      'Son precios pedidos en anuncios, no lo que se pagó.',
      'Dinero invertido',
      'No incluye lo que pagó al comprarla.',
      'Factura: Mantenimiento del 1 sep 2026',
      'Esta foto no se pudo incluir.',
    ]) {
      expect(s, contains(esperado));
    }
    expect(s, isNot(contains('omitió')));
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

  test('dice hasta cuándo se midió el consumo si ya es antiguo', () async {
    Future<String> con(ConsumoAntiguo? antiguo) => texto(
      InformeVenta(
        generado: hoy,
        omitidas: [
          for (final s in SeccionInforme.values)
            if (s != SeccionInforme.consumo) s,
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

  test('sin anuncios suficientes no inventa un rango', () async {
    final i = completo();
    final s = await texto(
      InformeVenta(
        generado: hoy,
        omitidas: const [],
        conNotas: false,
        valoracion: ValoracionInforme(
          vigentes: 2,
          faltan: 1,
          ajustes: const [],
          invertido: const {},
        ),
        general: i.general,
        mantenimiento: const MantenimientosInforme([]),
        consumo: const ConsumoInforme(hayTanqueadas: false),
        financiero: const [],
        pendientes: const PendientesInforme([], []),
        documentos: const DocumentosInforme(
          documentos: [],
          multasPendientes: 0,
        ),
        fotos: const [],
      ),
    );
    expect(s, contains('Datos insuficientes'));
    expect(s, contains('Anuncios vigentes: 2.'));
    expect(s, contains('No hay mantenimientos anotados.'));
    expect(s, contains('No hay reparaciones pendientes anotadas.'));
    expect(s, contains('Todavía no hay gastos anotados.'));
    expect(s, contains('Multas pendientes Ninguna declarada'));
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
