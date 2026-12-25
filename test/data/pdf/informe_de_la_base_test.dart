@Timeout(Duration(seconds: 60))
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/fuel/domain/tanqueada.dart';
import 'package:rodaje/features/maintenance/domain/falla.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/report/domain/informe.dart';

import '../../apoyo/informe_de_prueba.dart';

// Datos ficticios. Todo se guarda en la base y se lee en el PDF: nada se arma
// a mano en el modelo del informe.
void main() {
  late InformeDePrueba i;
  setUp(() async => i = await InformeDePrueba.abrir());

  const porDefecto = SeleccionInforme();
  const limpiarFiltro = Trabajo('sistema.air_filter.clean');
  const cambiarFiltro = Trabajo('sistema.air_filter.replace');

  void expectTodos(String s, List<String> esperados) {
    for (final e in esperados) {
      expect(s, contains(e));
    }
  }

  test('dos trabajos, varios repuestos y descripción: sale todo', () async {
    await i.mantenimiento(
      BorradorIntervencion(
        fecha: Fecha(2026, 4, 2),
        tipo: TipoIntervencion.correctivo,
        lecturaM: kmAMetros(11000),
        trabajos: const [
          cambiarFiltro,
          Trabajo('sistema.oil_filter.replace', hallazgo: 'HALLAZGO-OCULTO'),
        ],
        repuestos: const [
          Repuesto(
            'Pastillas de freno',
            lado: Lado.delantero,
            marca: 'Marca ficticia',
            referencia: 'PF-123',
            cantidad: 2,
            importe: 4567800,
          ),
          Repuesto(
            'Aceite 20W-50',
            clase: ClaseRepuesto.lubricante,
            cantidad: 900,
            unidad: UnidadRepuesto.mililitro,
          ),
          Repuesto('Llanta', clase: ClaseRepuesto.llanta, lado: Lado.trasero),
          Repuesto('Espejo', lado: Lado.izquierdo),
        ],
        manoDeObra: 9876500,
        descripcion: 'Quedó suave y sin ruido.',
      ),
    );
    final s = await i.pdf();
    expectTodos(s, [
      '2 abr 2026 11.000 km Correctivo Cambiar filtro de aire; Cambiar filtro '
          'de aceite',
      'Repuestos: Pastillas de freno (adelante), Marca ficticia, ref. PF-123, '
          '2 unidades; Aceite 20W-50, 900 ml; Llanta (atrás), 1 unidad; '
          'Espejo (izquierdo), 1 unidad',
      'Descripción: Quedó suave y sin ruido.',
      'El propietario anotó observaciones en algunos trabajos que no se '
          'muestran en este informe.',
      'salen tal como los escribió',
    ]);
    // Ni el hallazgo ni lo que costó.
    for (final oculto in ['HALLAZGO-OCULTO', '45.678', '98.765']) {
      expect(s, isNot(contains(oculto)), reason: oculto);
    }
  });

  test('limpiar y cambiar la misma pieza se leen distinto', () async {
    await i.mantenimiento(
      BorradorIntervencion(
        fecha: Fecha(2026, 4, 2),
        trabajos: const [limpiarFiltro],
      ),
    );
    await i.mantenimiento(
      BorradorIntervencion(
        fecha: Fecha(2026, 5, 2),
        tipo: TipoIntervencion.revisionGeneral,
        trabajos: const [cambiarFiltro],
      ),
    );
    await i.mantenimiento(
      BorradorIntervencion(
        fecha: Fecha(2026, 6, 2),
        trabajos: const [limpiarFiltro, cambiarFiltro],
      ),
    );
    expectTodos(await i.pdf(), [
      '2 abr 2026 Preventivo Limpiar filtro de aire',
      '2 may 2026 Revisión general Cambiar filtro de aire',
      '2 jun 2026 Preventivo Limpiar filtro de aire; Cambiar filtro de aire',
    ]);
  });

  test('sin nada anotado, cada sección dice qué falta', () async {
    final s = await i.pdf(
      const SeleccionInforme()
          .alternar(SeccionInforme.consumo)
          .alternar(SeccionInforme.financiero),
    );
    expectTodos(s, [
      'Distancia recorrida No hay datos anotados',
      'Periodo registrado No hay datos anotados',
      'Mantenimientos anotados 0',
      'Último mantenimiento No hay datos anotados',
      'Mantenimientos vencidos Sin planes anotados',
      'No hay mantenimientos anotados.',
      'No hay tanqueadas anotadas.',
      'Todavía no hay gastos anotados.',
      'No hay fallas sin arreglar anotadas.',
      'No hay planes de mantenimiento anotados: no se puede saber si alguno '
          'está vencido.',
      'No hay fotos anotadas.',
    ]);
    // Solo los documentos se omitieron: lo demás no está.
    expect(s, contains('El propietario no incluyó: documentos y multas.'));
    expect('El propietario omitió esta sección.'.allMatches(s), hasLength(1));
    // Sin textos ni fotos del propietario no hay de qué advertir.
    expect(s, isNot(contains('salen tal como los escribió')));
    expect(s, isNot(contains('contenido de las imágenes')));
  });

  test('con 2 anuncios no hay valoración ni se dice por qué', () async {
    await i.anuncio(8000000);
    await i.anuncio(9000000);
    final s = await i.pdf(porDefecto.alternar(SeccionInforme.valoracion));
    expect(s, contains('Este informe no incluye valoración.'));
    expect('aloración'.allMatches(s), hasLength(1));
    for (final delatador in ['nuncio', 'insuficiente', r'$ 8.000.000']) {
      expect(s, isNot(contains(delatador)), reason: delatador);
    }
    // Con el tercero ya se puede.
    await i.anuncio(8500000);
    final con = await i.pdf(porDefecto.alternar(SeccionInforme.valoracion));
    expect(con, contains(r'$ 8.000.000 a $ 9.000.000'));
    expect(con, isNot(contains('no incluye valoración')));
    // Apagada, no se nota que hay con qué calcularla.
    expect(await i.pdf(), s);
  });

  BorradorTanqueada lleno(
    int dia,
    int km, {
    int mes = 5,
    bool completa = true,
  }) => BorradorTanqueada(
    fecha: Fecha(2026, mes, dia),
    lecturaM: kmAMetros(km),
    ml: galonesAMl(2),
    precioUnitario: aCentesimas(16543),
    completa: completa,
    estacion: 'ESTACION-OCULTA',
    nota: 'NOTA-OCULTA',
  );
  final conConsumo = porDefecto.alternar(SeccionInforme.consumo);

  test('el consumo: sin muestra lo dice; con ella, da las cifras', () async {
    await i.tanqueo(lleno(1, 10200));
    final sin = await i.pdf(conConsumo);
    expect(sin, contains('Muestra insuficiente'));
    expect(sin, isNot(contains('km/gal')));

    // Sin la capacidad ningún tanque llega a definitivo.
    await i.ponerCapacidad(galonesAMl(3));
    await i.tanqueo(lleno(10, 10400));
    await i.tanqueo(lleno(15, 10450, completa: false));
    await i.tanqueo(lleno(20, 10800));
    final con = await i.pdf(conConsumo);
    expectTodos(con, [
      'Consumo promedio 100,0 km/gal',
      'Tanques válidos 2',
      'Periodo medido 1 may 2026 - 20 may 2026',
      'Calidad del cálculo Definitivo para el periodo medido',
      'Autonomía estimada 300 km con el tanque lleno',
      'El propietario no incluyó la tabla de tanqueadas.',
    ]);
    expect(con, isNot(contains('Tanque lleno')));

    final tabla = await i.pdf(conConsumo.con(conTanqueadas: true));
    expectTodos(tabla, [
      'Fecha Km Cantidad Tanque lleno',
      '15 may 2026 10.450 km 2,00 gal no',
      '1 may 2026 10.200 km 2,00 gal sí',
    ]);
    for (final oculto in ['OCULTA', '16.543', r'$']) {
      expect(tabla, isNot(contains(oculto)), reason: oculto);
    }
  });

  test('un consumo antiguo dice hasta cuándo se midió', () async {
    await i.ponerCapacidad(galonesAMl(3));
    await i.tanqueo(lleno(1, 10200));
    await i.tanqueo(lleno(20, 10400));
    // Esta no cierra ningún tanque: no es una medición.
    await i.tanqueo(lleno(25, 10450, completa: false));
    await i.mantenimiento(
      BorradorIntervencion(
        fecha: Fecha(2026, 6, 2),
        lecturaM: kmAMetros(12000),
        trabajos: const [limpiarFiltro],
      ),
    );
    expectTodos(await i.pdf(conConsumo), [
      'Distancia recorrida 12.000 km · última lectura: 2 jun 2026',
      'Registros desde 1 may 2026, con 10.200 km',
      'Medido hasta el 20 may 2026, a los 10.400 km. No hay mediciones '
          'posteriores. El informe se generó 215 días después.',
    ]);
  });

  test('un consumo reciente no lleva ese aviso', () async {
    await i.ponerCapacidad(galonesAMl(3));
    await i.tanqueo(lleno(1, 10200, mes: 12));
    await i.tanqueo(lleno(10, 10400, mes: 12));
    await i.mantenimiento(
      BorradorIntervencion(
        fecha: Fecha(2026, 12, 20),
        lecturaM: kmAMetros(10900),
        trabajos: const [limpiarFiltro],
      ),
    );
    final s = await i.pdf(conConsumo);
    expect(s, contains('Consumo promedio 100,0 km/gal'));
    expect(s, contains('Definitivo para el periodo medido'));
    for (final aviso in ['Medido hasta', 'posteriores', 'días después']) {
      expect(s, isNot(contains(aviso)), reason: aviso);
    }
  });

  test('100 mantenimientos: están todos y en pocas páginas', () async {
    for (var n = 0; n < 100; n++) {
      await i.mantenimiento(
        BorradorIntervencion(
          fecha: Fecha(2026, 3, 1).masDias(n),
          trabajos: const [limpiarFiltro],
          repuestos: [if (n.isEven) Repuesto('Repuesto-$n')],
        ),
      );
    }
    final s = await i.pdf();
    expect('Limpiar filtro de aire'.allMatches(s), hasLength(100));
    for (var n = 0; n < 100; n += 2) {
      expect(s, contains('Repuesto-$n,'));
    }
    expect(s, contains('Mantenimientos anotados 100'));
    final paginas = int.parse(RegExp(r'Página 1 de (\d+)').firstMatch(s)![1]!);
    expect(paginas, lessThanOrEqualTo(6));
  });

  group('un texto de 5.000 caracteres', () {
    // Palabras numeradas: si falta una, o cambia de sitio, se nota.
    String largo(String letra) {
      final s = StringBuffer();
      for (var n = 1; s.length < 5000; n++) {
        s.write('$letra${'$n'.padLeft(4, '0')} ');
      }
      return '$s'.trim();
    }

    List<String> palabras(String s, String letra) => [
      for (final m in RegExp('$letra\\d{4}').allMatches(s)) m[0]!,
    ];

    test('en la nota, la descripción y el síntoma sale entero', () async {
      await i.mantenimiento(
        BorradorIntervencion(
          fecha: Fecha(2026, 4, 2),
          trabajos: const [limpiarFiltro],
          descripcion: largo('d'),
          nota: largo('n'),
        ),
      );
      await i.falla(
        BorradorFalla(fecha: Fecha(2026, 7, 1), sintoma: largo('s')),
      );
      final s = await i.pdf(const SeleccionInforme(conNotas: true));
      for (final letra in ['d', 'n', 's']) {
        expect(largo(letra).length, greaterThanOrEqualTo(4999));
        expect(palabras(s, letra), largo(letra).split(' '), reason: letra);
      }
    });

    test('empiece donde empiece en la página', () async {
      for (var n = 0; n < 45; n++) {
        await i.mantenimiento(
          BorradorIntervencion(
            fecha: Fecha(2026, 4, 1).masDias(n),
            trabajos: const [limpiarFiltro],
          ),
        );
        // Uno largo cada cierto número de renglones, para que el corte caiga
        // a distintas alturas.
        if (n % 9 == 0) {
          final letra = 'abcde'[n ~/ 9];
          await i.mantenimiento(
            BorradorIntervencion(
              fecha: Fecha(2026, 4, 1).masDias(n),
              descripcion: largo(letra),
            ),
          );
        }
      }
      final s = await i.pdf();
      for (final letra in 'abcde'.split('')) {
        expect(palabras(s, letra), largo(letra).split(' '), reason: letra);
      }
    });

    test('con muchos renglones cortos o una sola palabra', () async {
      await i.mantenimiento(
        BorradorIntervencion(
          fecha: Fecha(2026, 4, 2),
          descripcion: [for (var n = 0; n < 900; n++) 'r$n'].join('\n'),
          nota: 'W' * 5000,
        ),
      );
      final s = await i.pdf(const SeleccionInforme(conNotas: true));
      expect(RegExp(r'\br\d+\b').allMatches(s), hasLength(900));
      expect('W'.allMatches(s), hasLength(5000));
    });
  });

  test('el resumen no cuenta nada de una sección omitida', () async {
    await i.mantenimiento(
      BorradorIntervencion(
        fecha: Fecha(2026, 4, 2),
        lecturaM: kmAMetros(11000),
        trabajos: const [limpiarFiltro],
      ),
    );
    await i.falla(
      BorradorFalla(fecha: Fecha(2026, 7, 1), sintoma: 'Ruido al frenar'),
    );
    final completo = await i.pdf();
    expectTodos(completo, [
      'Resumen Distancia recorrida 11.000 km · última lectura: 2 abr 2026',
      'Periodo registrado 2 abr 2026 - 1 jul 2026',
      'Mantenimientos anotados 1',
      'Último mantenimiento 2 abr 2026 · 11.000 km · Preventivo',
      'Fallas sin arreglar 1',
    ]);

    final sinHistorial = await i.pdf(
      porDefecto.alternar(SeccionInforme.mantenimiento),
    );
    expect(sinHistorial, isNot(contains('Mantenimientos anotados')));
    expect(sinHistorial, isNot(contains('Último mantenimiento')));
    expect(sinHistorial, isNot(contains('Preventivo')));

    final sinPendientes = await i.pdf(
      porDefecto.alternar(SeccionInforme.pendientes),
    );
    expect(sinPendientes, isNot(contains('Fallas sin arreglar')));
    expect(sinPendientes, isNot(contains('vencidos')));

    final sinGeneral = await i.pdf(porDefecto.alternar(SeccionInforme.general));
    expect(sinGeneral, isNot(contains('Distancia recorrida')));
    expect(sinGeneral, isNot(contains('Periodo registrado')));
    expect(sinGeneral, isNot(contains('Ficticia')));

    final nada = await i.pdf(const SeleccionInforme(secciones: {}));
    expect(nada, isNot(contains('Resumen')));
  });
}
