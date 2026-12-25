import 'dart:typed_data';

import 'package:motor/motor.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/formato.dart';
import '../../features/maintenance/domain/intervencion.dart'
    show Lado, UnidadRepuesto;
import '../../features/report/domain/informe.dart';
import '../../l10n/textos_documentos.dart';
import '../../l10n/textos.g.dart';
import '../../l10n/textos_analisis.dart';
import '../../l10n/textos_consumo.dart';
import '../../l10n/textos_moto.dart';
import '../../l10n/textos_registro.dart';
import '../../l10n/textos_taller.dart';
import '../../l10n/textos_venta.dart';

/// Lo que no está en Latin-1 y tiene un equivalente claro.
const _equivalentes = {
  '−': '-',
  '–': '-',
  '—': '-',
  '…': '...',
  '“': '"',
  '”': '"',
  '‘': "'",
  '’': "'",
  '≥': '>=',
  '≤': '<=',
  '\u{202F}': ' ',
  '\u{2009}': ' ',
};

/// La fuente del PDF (Helvetica, incluida en todo lector) solo dibuja
/// Latin-1. Cubre el español; lo demás, como un emoji, sale como `?`.
String paraPdf(String texto) => String.fromCharCodes([
  for (final r in texto.runes)
    ...switch (_equivalentes[String.fromCharCode(r)]) {
      final e? => e.codeUnits,
      null when r <= 0xFF => [r],
      null => '?'.codeUnits,
    },
]);

/// El informe en PDF, vectorial y sin red. Recibe un modelo ya anonimizado:
/// aquí no se oculta nada, porque nada privado llega.
///
/// [comprimir] en falso deja el texto legible en el archivo, para comprobar en
/// las pruebas que nada privado se coló.
Future<Uint8List> generarInformePdf(
  InformeVenta i,
  Textos t, {
  bool comprimir = true,
}) async {
  final doc = pw.Document(
    compress: comprimir,
    title: paraPdf(t.informeTitulo),
    creator: 'Rodaje',
    producer: 'Rodaje',
  );
  final p = _Piezas(t);
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      footer: (c) => pw.Container(
        alignment: pw.Alignment.centerRight,
        margin: const pw.EdgeInsets.only(top: 12),
        child: p.texto(
          '${t.informeDeclarado}  ${t.paginaDe(c.pageNumber, c.pagesCount)}',
          tamano: 8,
          gris: true,
        ),
      ),
      build: (_) => [
        p.texto(t.informeTitulo, tamano: 22, negrita: true),
        if (i.general case final g?)
          p.texto(
            [g.marca, g.modelo, if (g.anio != null) '${g.anio}'].join(' '),
            tamano: 14,
          ),
        pw.SizedBox(height: 12),
        ...p.resumen(i),
        p.aviso([
          t.informeGenerado(Formato.fecha(i.generado)),
          t.informeDeclarado,
          t.informeNoIncluyeNunca,
          if (!i.conNotas) t.informeSinNotas,
          if (i.conTextoLibre) t.informeTextoLibre,
          if (i.fotos?.isNotEmpty ?? false) t.informeConFotos,
          if (i.omitidas.isNotEmpty)
            t.informeOmitidas(
              i.omitidas.map((s) => p.seccion(s).toLowerCase()).join(', '),
            ),
          if (i.valoracion == null) t.informeSinValoracion,
        ]),
        for (final s in SeccionInforme.values)
          // La valoración que falta no deja hueco: el aviso ya lo dice.
          if (s != SeccionInforme.valoracion || i.valoracion != null) ...[
            pw.NewPage(freeSpace: p.espacio(s, i)),
            p.titulo(p.seccion(s)),
            if (i.omitidas.contains(s))
              p.texto(t.seccionOmitida, negrita: true)
            else
              ...switch (s) {
                SeccionInforme.general => p.general(i.general!),
                SeccionInforme.mantenimiento => p.mantenimiento(
                  i.mantenimiento!,
                ),
                SeccionInforme.consumo => p.consumo(i.consumo!),
                SeccionInforme.financiero => p.financiero(i.financiero!),
                SeccionInforme.pendientes => p.pendientes(i.pendientes!),
                SeccionInforme.documentos => p.documentos(i.documentos!),
                SeccionInforme.valoracion => p.valoracion(i.valoracion!),
                SeccionInforme.fotos => p.fotos(i.fotos!),
              },
          ],
      ],
    ),
  );
  return doc.save();
}

final class _Piezas {
  _Piezas(this.t);
  final Textos t;

  static const _gris = PdfColors.grey700;

  pw.Widget texto(
    String s, {
    double tamano = 10,
    bool negrita = false,
    bool gris = false,
    pw.TextAlign? alineado,
  }) => pw.Text(
    paraPdf(s),
    textAlign: alineado,
    style: pw.TextStyle(
      fontSize: tamano,
      fontWeight: negrita ? pw.FontWeight.bold : null,
      color: gris ? _gris : null,
    ),
  );

  /// Un texto de cualquier largo, que sigue en la página siguiente si no cabe.
  /// Solo se parte si va directo en la página, no dentro de una fila.
  pw.Widget parrafo(
    String s, {
    String? etiqueta,
    double tamano = 10,
    double sangria = 0,
  }) => pw.Padding(
    padding: pw.EdgeInsets.only(left: sangria),
    child: pw.RichText(
      overflow: pw.TextOverflow.span,
      text: pw.TextSpan(
        style: pw.TextStyle(fontSize: tamano),
        children: [
          if (etiqueta != null)
            pw.TextSpan(
              text: paraPdf('$etiqueta: '),
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          pw.TextSpan(text: paraPdf(s)),
        ],
      ),
    ),
  );

  pw.Widget titulo(String s) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 18, bottom: 6),
    child: texto(s, tamano: 14, negrita: true),
  );

  pw.Widget aviso(List<String> lineas) => pw.Container(
    width: double.infinity,
    padding: const pw.EdgeInsets.all(10),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.grey500),
      borderRadius: pw.BorderRadius.circular(4),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        for (final l in lineas)
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 1),
            child: texto(l, tamano: 9),
          ),
      ],
    ),
  );

  pw.Widget renglon(String concepto, String valor, {bool negrita = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(child: texto(concepto, negrita: negrita)),
            pw.ConstrainedBox(
              constraints: const pw.BoxConstraints(maxWidth: 330),
              child: texto(
                valor,
                negrita: negrita,
                alineado: pw.TextAlign.right,
              ),
            ),
          ],
        ),
      );

  /// [anchas] son las columnas de texto: se reparten lo que sobra.
  pw.Widget tabla(
    List<String> encabezados,
    List<List<String>> filas, {
    Set<int> anchas = const {},
  }) => pw.TableHelper.fromTextArray(
    columnWidths: {
      for (var i = 0; i < encabezados.length; i++)
        i: anchas.contains(i)
            ? const pw.FlexColumnWidth()
            : const pw.IntrinsicColumnWidth(),
    },
    headerAlignment: pw.Alignment.centerLeft,
    headers: [for (final e in encabezados) paraPdf(e)],
    data: [
      for (final f in filas) [for (final c in f) paraPdf(c)],
    ],
    headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
    cellStyle: const pw.TextStyle(fontSize: 9),
    cellAlignment: pw.Alignment.centerLeft,
    headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
    border: pw.TableBorder.all(color: PdfColors.grey400, width: .5),
  );

  /// El sitio que debe quedar en la página para empezar una sección ahí: que
  /// el título no quede solo al final.
  double espacio(SeccionInforme s, InformeVenta i) => switch (s) {
    SeccionInforme.fotos when i.fotos?.any((f) => !f.esFactura) ?? false =>
      _altoFoto + 80,
    SeccionInforme.fotos when i.fotos?.isNotEmpty ?? false => _altoFactura + 70,
    _ => 90,
  };

  /// Lee solo lo que el informe incluye: de una sección omitida no hay nada
  /// que mostrar aquí.
  List<pw.Widget> resumen(InformeVenta i) {
    final InformeVenta(:general, :mantenimiento, :pendientes) = i;
    final filas = [
      if (general != null) ...[
        renglon(t.filaDistancia, _distancia(general) ?? t.sinDatosAnotados),
        renglon(t.filaPeriodo, _periodo(general.desde, general.hasta)),
      ],
      if (mantenimiento != null) ...[
        renglon(t.filaMantenimientos, '${mantenimiento.filas.length}'),
        renglon(
          t.filaUltimoMantenimiento,
          switch (mantenimiento.filas.firstOrNull) {
            null => t.sinDatosAnotados,
            final f => [
              Formato.fecha(f.fecha),
              if (f.distanciaM case final m?) Formato.km(m),
              if (f.tipo case final x?) textoTipoCorto(t, x),
            ].join(' · '),
          },
        ),
      ],
      if (pendientes != null) ...[
        renglon(t.informeFallas, '${pendientes.fallas.length}'),
        renglon(t.planesVencidos, _vencidos(pendientes)),
      ],
    ];
    return [
      if (filas.isNotEmpty) ...[
        pw.Container(
          padding: const pw.EdgeInsets.fromLTRB(10, 8, 10, 8),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey200,
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              texto(t.informeResumen, tamano: 12, negrita: true),
              pw.SizedBox(height: 2),
              ...filas,
            ],
          ),
        ),
        pw.SizedBox(height: 10),
      ],
    ];
  }

  String _periodo(Fecha? desde, Fecha? hasta) => switch ((desde, hasta)) {
    (final a?, final b?) when a == b => Formato.fecha(a),
    (final a?, final b?) => '${Formato.fecha(a)} – ${Formato.fecha(b)}',
    _ => t.sinDatosAnotados,
  };

  /// Con la fecha en que se leyó: puede no ser de hoy.
  String? _distancia(GeneralInforme g) => switch ((g.distanciaM, g.leidoEl)) {
    (null, _) => null,
    (final m?, null) => Formato.km(m),
    (final m?, final f?) => t.distanciaLeida(Formato.km(m), Formato.fecha(f)),
  };

  String _vencidos(PendientesInforme p) => switch (p.planesSinBase) {
    _ when p.planes == 0 => t.sinPlanesAnotados,
    0 => '${p.vencidos.length}',
    final n when n == p.planes => t.vencidosSinBase(n),
    final n => t.resumenVencidos(p.vencidos.length, n),
  };

  /// Solo el estado y hasta cuándo: ni números, ni entidades, ni valores.
  List<pw.Widget> documentos(DocumentosInforme d) => [
    for (final x in d.documentos)
      renglon(x.nombre, switch ((x.estado, x.vence)) {
        (EstadoVigencia.sinBase, _) => t.informeDocSinDeclarar,
        (final e, final vence?) => t.informeDocHasta(
          textoEstadoVigencia(t, e),
          Formato.fecha(vence),
        ),
        (final e, null) => textoEstadoVigencia(t, e),
      }),
    renglon(t.informeMultasPendientes, t.informeMultasN(d.multasPendientes)),
    pw.SizedBox(height: 6),
    texto(t.informeDocumentosDeclarado, tamano: 9, gris: true),
  ];

  String seccion(SeccionInforme s) => switch (s) {
    SeccionInforme.general => t.seccionGeneral,
    SeccionInforme.mantenimiento => t.seccionMantenimiento,
    SeccionInforme.consumo => t.seccionConsumo,
    SeccionInforme.financiero => t.seccionFinanciero,
    SeccionInforme.pendientes => t.seccionPendientes,
    SeccionInforme.documentos => t.seccionDocumentos,
    SeccionInforme.valoracion => t.seccionValoracion,
    SeccionInforme.fotos => t.seccionFotos,
  };

  /// Con «a» y no con guion, que se confunde con un signo menos.
  String _rango(int a, int b) => '${Formato.dinero(a)} a ${Formato.dinero(b)}';

  String _conSigno(int c) =>
      c < 0 ? Formato.dinero(c) : '+${Formato.dinero(c)}';

  List<pw.Widget> general(GeneralInforme g) => [
    renglon(t.filaMarcaModelo, '${g.marca} ${g.modelo}'),
    if (g.anio != null) renglon(t.filaAnio, '${g.anio}'),
    if (g.cilindrajeCc != null)
      renglon(t.filaCilindraje, '${g.cilindrajeCc} cc'),
    if (g.transmision != null)
      renglon(t.filaTransmision, textoTransmision(t, g.transmision!)),
    if (g.alimentacion != null)
      renglon(t.filaAlimentacion, textoAlimentacion(t, g.alimentacion!)),
    if (_distancia(g) case final d?) renglon(t.filaDistancia, d),
    if (g.tableros > 1 && g.lecturaM != null) ...[
      renglon(t.filaTablero, Formato.km(g.lecturaM!)),
      renglon(t.filaTableros, '${g.tableros}'),
    ],
    if (g.desde case final f?)
      renglon(
        t.filaDesde,
        g.inicioM == null
            ? Formato.fecha(f)
            : t.desdeConKm(Formato.fecha(f), Formato.km(g.inicioM!)),
      ),
    renglon(t.filaRegistros, '${g.registros}'),
    if (g.tableros > 1) ...[
      pw.SizedBox(height: 4),
      texto(t.distanciaConTableros, tamano: 9, gris: true),
    ],
  ];

  static const _anchoFecha = 58.0, _anchoKm = 62.0, _anchoTipo = 80.0;
  static const _sangria = _anchoFecha + _anchoKm + _anchoTipo;

  /// Las columnas de un mantenimiento, para recorrerlos de un vistazo.
  pw.Widget _columnas(
    String fecha,
    String km,
    String tipo,
    pw.Widget queSeHizo, {
    bool negrita = false,
  }) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.SizedBox(
        width: _anchoFecha,
        child: texto(fecha, tamano: 9, negrita: negrita),
      ),
      pw.SizedBox(
        width: _anchoKm,
        child: texto(km, tamano: 9, negrita: negrita),
      ),
      pw.SizedBox(
        width: _anchoTipo,
        child: texto(tipo, tamano: 9, negrita: negrita),
      ),
      pw.Expanded(child: queSeHizo),
    ],
  );

  List<pw.Widget> mantenimiento(MantenimientosInforme m) => [
    if (m.hayObservaciones) ...[
      texto(t.informeObservaciones, tamano: 9, gris: true),
      pw.SizedBox(height: 4),
    ],
    if (m.filas.isEmpty)
      texto(t.sinMantenimientos)
    else ...[
      pw.Container(
        color: PdfColors.grey200,
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: _columnas(
          t.colFecha,
          t.colKm,
          t.colTipo,
          texto(t.colQueSeHizo, tamano: 9, negrita: true),
          negrita: true,
        ),
      ),
      for (final f in m.filas) ..._bloque(f),
    ],
  ];

  /// Un mantenimiento. No es la fila de una tabla porque esas no se parten:
  /// con una nota más larga que la página, `pdf` crearía páginas sin fin.
  List<pw.Widget> _bloque(FilaMantenimiento f) {
    final lineas = <(String?, String)>[
      if (f.trabajos.isNotEmpty)
        (
          null,
          [for (final p in f.trabajos) textoProcedimiento(t, p)].join('; '),
        ),
      if (f.repuestos.isNotEmpty)
        (t.repuestos, f.repuestos.map(_repuesto).join('; ')),
      if (f.descripcion case final d?) (t.descripcion, d),
      if (f.nota case final n?) (t.nota, n),
    ];
    pw.Widget linea((String?, String) l, {double sangria = 0}) =>
        parrafo(l.$2, etiqueta: l.$1, tamano: 9, sangria: sangria);
    // Lo primero va junto a la fecha, salvo que sea tan largo que haya que
    // poder partirlo.
    final arriba = lineas.isNotEmpty && _renglones(lineas.first.$2) <= 6;
    final partes = [
      pw.SizedBox(height: 3),
      _columnas(
        Formato.fecha(f.fecha),
        f.distanciaM == null ? '' : Formato.km(f.distanciaM!),
        f.tipo == null ? '' : textoTipoCorto(t, f.tipo!),
        arriba ? linea(lineas.first) : pw.SizedBox(),
      ),
      for (final l in lineas.skip(arriba ? 1 : 0)) linea(l, sangria: _sangria),
      pw.Divider(height: 4, thickness: .4, color: PdfColors.grey400),
    ];
    final alto = lineas.fold(0, (n, l) => n + _renglones(l.$2));
    return alto > 30
        ? partes
        : [
            pw.Inseparable(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: partes,
              ),
            ),
          ];
  }

  /// Cuántos renglones ocupa un texto junto a las columnas, por lo alto.
  int _renglones(String s) =>
      s.split('\n').fold(0, (n, x) => n + 1 + x.length ~/ 55);

  String _repuesto(RepuestoInforme r) => [
    r.lado == null ? r.nombre : '${r.nombre} (${_posicion(r.lado!)})',
    ?r.marca,
    if (r.referencia case final x?) t.referenciaDe(x),
    r.cantidad == 1 && r.unidad == UnidadRepuesto.unidad
        ? t.unaUnidad
        : '${Formato.exacto(r.cantidad)} ${textoUnidad(t, r.unidad)}',
  ].join(', ');

  /// «Adelante» y no «delantero», que no concuerda con «pastillas».
  String _posicion(Lado l) => switch (l) {
    Lado.delantero => t.posicionAdelante,
    Lado.trasero => t.posicionAtras,
    Lado.izquierdo || Lado.derecho => textoLado(t, l).toLowerCase(),
  };

  List<pw.Widget> consumo(ConsumoInforme c) {
    if (!c.hayTanqueadas) return [texto(t.informeSinTanqueadas)];
    return [
      if (c.promedio case final p?) ...[
        renglon(t.consumoPromedio, textoRendimiento(t, p.valor!)),
        renglon(t.filaTanquesValidos, '${p.n}'),
        renglon(t.filaPeriodoMedido, _periodo(c.desde, c.hasta)),
        renglon(t.filaCalidad, t.calidadDelPeriodo(textoCalidad(t, p.calidad))),
        if (c.autonomia case final a?)
          renglon(t.filaAutonomia, textoAutonomia(t, a)),
        if (c.antiguo case final a?) ...[
          pw.SizedBox(height: 4),
          texto(
            [
              t.consumoMedidoHasta(
                Formato.fecha(a.hasta),
                Formato.km(a.distanciaM),
              ),
              if (a.diasAlInforme case final d?)
                t.consumoInformeDespues(Formato.numero(d)),
            ].join(' '),
            tamano: 9,
            negrita: true,
          ),
        ],
        pw.SizedBox(height: 4),
        texto(t.informeConsumoDetalle, tamano: 9, gris: true),
      ] else
        texto(t.informeSinMuestra),
      pw.SizedBox(height: 8),
      if (c.tanqueadas case final filas?) ...[
        texto(t.informeTanqueadas, negrita: true),
        pw.SizedBox(height: 4),
        tabla(
          [t.colFecha, t.colKm, t.cantidad, t.colTanqueLleno],
          anchas: {0, 1, 2, 3},
          [
            for (final x in filas)
              [
                Formato.fecha(x.fecha),
                x.distanciaM == null ? '' : Formato.km(x.distanciaM!),
                Formato.galones(x.ml, decimales: 2),
                x.llena ? t.si : t.no,
              ],
          ],
        ),
      ] else
        texto(t.informeSinTablaTanqueadas, tamano: 9, gris: true),
    ];
  }

  List<pw.Widget> financiero(FinancieroInforme f) {
    final anios = f.anios, invertido = f.invertido;
    final grupos = [
      for (final g in GrupoCosto.values)
        if (invertido.containsKey(g)) g,
    ];
    if (anios.isEmpty) return [texto(t.sinGastosAnotados)];
    return [
      texto(t.financieroDetalle, tamano: 9, gris: true),
      pw.SizedBox(height: 6),
      tabla(
        [t.colAnio, for (final g in grupos) textoGrupo(t, g), t.total],
        [
          for (final a in anios)
            [
              '${a.anio}',
              for (final g in grupos)
                switch (a.porGrupo[g]) {
                  final x? => Formato.dinero(x),
                  null => t.gastoSinAnotar,
                },
              Formato.dinero(a.total),
            ],
        ],
      ),
      // Entero en una página: un total suelto en la siguiente no dice nada.
      pw.Inseparable(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(height: 12),
            texto(t.dineroInvertido, tamano: 12, negrita: true),
            texto(
              t.informeInvertidoDetalle(Formato.fecha(f.desde)),
              tamano: 9,
              gris: true,
            ),
            texto(t.informeSinCompra, tamano: 9, gris: true),
            pw.SizedBox(height: 4),
            for (final g in grupos)
              renglon(textoGrupo(t, g), Formato.dinero(invertido[g]!)),
            renglon(
              t.total,
              Formato.dinero(invertido.values.fold(0, (s, x) => s + x)),
              negrita: true,
            ),
          ],
        ),
      ),
    ];
  }

  List<pw.Widget> pendientes(PendientesInforme p) {
    String cuanto(PlanVencido v) => [
      if (v.pasadoM case final m?) Formato.km(m),
      if (v.pasadoDias case final d?) t.diasN(d),
    ].join(' / ');
    return [
      texto(t.informeFallas, negrita: true),
      if (p.fallas.isEmpty) texto(t.informeSinFallas),
      for (final f in p.fallas) ...[
        parrafo(f.sintoma, etiqueta: Formato.fecha(f.fecha)),
        texto(
          [
            if (f.parte != null) textoParte(t, f.parte!),
            textoGravedad(t, f.gravedad),
          ].join(' · '),
          tamano: 9,
          gris: true,
        ),
        pw.SizedBox(height: 3),
      ],
      pw.SizedBox(height: 8),
      texto(t.planesVencidos, negrita: true),
      if (p.planes == 0) texto(t.informeSinPlanes),
      if (p.vencidos.isEmpty && p.planesSinBase < p.planes)
        texto(t.informeNadaVencido),
      for (final v in p.vencidos)
        texto(
          '${textoProcedimiento(t, v.procedimiento)}'
          '${cuanto(v).isEmpty ? '' : ': ${t.informeVencidoHace(cuanto(v))}'}',
        ),
      if (p.planesSinBase > 0)
        texto(t.informePlanesSinBase(p.planesSinBase), tamano: 9, gris: true),
    ];
  }

  List<pw.Widget> valoracion(ValoracionInforme v) {
    final r = v.rango;
    return [
      texto(t.valorComercial, negrita: true),
      texto(_rango(r.bajoFinal, r.altoFinal), tamano: 16, negrita: true),
      if (v.desde != null && v.hasta != null)
        texto(
          t.anunciosEntre(
            v.vigentes,
            Formato.fecha(v.desde!),
            Formato.fecha(v.hasta!),
          ),
        ),
      texto(
        v.bajaConfianza
            ? t.rangoMinMax(v.vigentes)
            : t.rangoPercentiles(v.vigentes),
      ),
      if (v.odometroM != null)
        texto(t.informeAjustadoPorKm(Formato.km(v.odometroM!))),
      if (r.ajustes.isNotEmpty) ...[
        pw.SizedBox(height: 4),
        renglon(t.deMercado, _rango(r.bajo, r.alto)),
        for (final a in v.ajustes)
          if (r.ajustes[a.etiqueta.trim()] case (final b, final c))
            renglon(
              t.ajusteDe(a.etiqueta, textoPorcentaje(a.porcentaje)),
              '${_conSigno(b)} a ${_conSigno(c)}',
            ),
        renglon(
          t.informeConAjustes,
          _rango(r.bajoFinal, r.altoFinal),
          negrita: true,
        ),
      ],
      texto(t.preciosPedidos, gris: true),
    ];
  }

  static const _altoFoto = 300.0, _altoFactura = 665.0;

  /// Las fotos van de a dos. Cada factura, sola y a todo el ancho, para que se
  /// pueda leer.
  List<pw.Widget> fotos(List<FotoInforme> fotos) {
    if (fotos.isEmpty) return [texto(t.informeSinFotos)];
    final sueltas = [
      for (final f in fotos)
        if (!f.esFactura) f,
    ];
    return [
      for (var i = 0; i < sueltas.length; i += 2)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 12),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(child: _foto(sueltas[i], _altoFoto)),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: i + 1 < sueltas.length
                    ? _foto(sueltas[i + 1], _altoFoto)
                    : pw.SizedBox(),
              ),
            ],
          ),
        ),
      for (final f in fotos)
        if (f.esFactura)
          pw.Inseparable(
            child: pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 12),
              child: _foto(f, _altoFactura),
            ),
          ),
    ];
  }

  pw.Widget _foto(FotoInforme f, double alto) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      _imagen(f.bytes, alto),
      pw.SizedBox(height: 4),
      texto(
        (f.esFactura ? t.facturaDe : t.fotoDe)(
          textoTipoRegistro(t, f.tipo),
          Formato.fecha(f.fecha),
        ),
        tamano: 9,
        gris: true,
      ),
    ],
  );

  pw.Widget _imagen(Uint8List? bytes, double alto) {
    if (bytes == null) return texto(t.fotoIlegible);
    try {
      return pw.Image(
        pw.MemoryImage(bytes),
        height: alto,
        fit: pw.BoxFit.contain,
      );
    } on Object {
      return texto(t.fotoIlegible);
    }
  }
}
