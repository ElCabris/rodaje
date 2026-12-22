import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:motor/motor.dart';
import 'package:go_router/go_router.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/hallazgos.dart';
import '../../../data/csv/csv.dart';
import '../../../data/db/registros.dart' show nuevoId;
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_documentos.dart';
import '../../../l10n/textos_venta.dart';
import '../../expenses/domain/gasto.dart';
import '../domain/csv.dart';
import '../domain/importar.dart';

/// Trae tanqueadas, gastos o lecturas de un CSV a la moto activa. Nada se
/// escribe hasta que el usuario ve la vista previa y confirma.
class ImportarCsvPantalla extends ConsumerStatefulWidget {
  const ImportarCsvPantalla({super.key});

  @override
  ConsumerState<ImportarCsvPantalla> createState() =>
      _ImportarCsvPantallaState();
}

class _ImportarCsvPantallaState extends ConsumerState<ImportarCsvPantalla> {
  String? _nombre;
  ArchivoCsv? _archivo;
  Importador? _importador;
  Mapeo? _mapeo;
  String? _error;
  var _conDuplicados = false;
  var _importando = false;

  /// Filas de muestra para comprobar que las cifras se leyeron bien.
  static const _muestra = 3;

  /// Filas con problemas que se listan; el resto se resume en la cuenta.
  static const _maximoListadas = 50;

  Future<void> _elegir() async {
    final t = Textos.of(context);
    try {
      final elegido = await ref.read(elegirArchivoProvider)();
      if (elegido == null || !mounted) return;
      final (nombre, bytes) = elegido;
      _leer(t, nombre, bytes);
    } on CsvIlegible catch (e) {
      setState(() => _error = _textoIlegible(t, e.motivo));
    }
  }

  void _leer(Textos t, String nombre, Uint8List bytes) {
    try {
      final archivo = ArchivoCsv(leerCsv(bytes));
      final reconocido = reconocer(archivo, textosCsv(t));
      setState(() {
        _nombre = nombre;
        _archivo = reconocido == null ? null : archivo;
        _importador = reconocido?.$1;
        _mapeo = reconocido?.$1.mapear(archivo, reconocido.$2);
        _conDuplicados = false;
        _error = reconocido == null ? t.csvNoReconocido : null;
      });
    } on CsvIlegible catch (e) {
      setState(() {
        _nombre = nombre;
        _archivo = null;
        _error = _textoIlegible(t, e.motivo);
      });
    }
  }

  static String _textoIlegible(Textos t, MotivoCsvIlegible m) => switch (m) {
    MotivoCsvIlegible.vacio => t.csvVacio,
    MotivoCsvIlegible.comillasSinCerrar => t.csvComillas,
    MotivoCsvIlegible.muyGrande => t.csvMuyGrande,
  };

  Future<void> _importar(String motoId, List<FilaLista> filas) async {
    final t = Textos.of(context);
    final mensajero = ScaffoldMessenger.of(context);
    setState(() => _importando = true);
    try {
      final entorno = await ref.read(entornoProvider.future);
      final deshacer = await entorno.importacion.importar(motoId, filas);
      mensajero
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(t.importadosN(filas.length)),
            action: SnackBarAction(label: t.deshacer, onPressed: deshacer),
          ),
        );
      if (mounted) context.pop();
    } on Object {
      mensajero
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.importacionFallo)));
      if (mounted) setState(() => _importando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final moto = ref.watch(motoActivaProvider).value;
    final linea = ref.watch(lineaProvider).value;
    final tableros = ref.watch(tablerosProvider).value;
    final tanqueadas = ref.watch(tanqueadasProvider).value;
    final lineas = ref.watch(lineasCostoProvider).value;
    final categorias = ref.watch(categoriasProvider).value;
    final documentos = ref.watch(documentosProvider).value;
    final multas = ref.watch(multasProvider).value;
    final perfil = ref.watch(perfilRegionalProvider);
    if (moto == null ||
        linea == null ||
        tableros == null ||
        tanqueadas == null ||
        lineas == null ||
        categorias == null ||
        documentos == null ||
        multas == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final archivo = _archivo, mapeo = _mapeo;
    final previa = archivo == null || mapeo == null || mapeo.faltan.isNotEmpty
        ? null
        : vistaPrevia(
            archivo,
            mapeo,
            ContextoImportacion(
              hoy: ref.watch(hoyProvider)(),
              linea: linea,
              tableros: tableros,
              tanqueadas: tanqueadas,
              lineas: lineas,
              categorias: categorias,
              capacidadMl: moto.capacidadMl,
              documentos: documentos,
              multas: multas,
              perfil: perfil,
            ),
            textos: textosCsv(t),
            nuevoId: nuevoId,
            conDuplicados: _conDuplicados,
          );
    final nombres = {for (final c in categorias) c.codigo: c.nombre};
    final aImportar = previa?.aImportar ?? const <FilaLista>[];

    return Scaffold(
      appBar: AppBar(title: Text(t.importarCsv)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(t.importarExplicacion),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _importando ? null : _elegir,
            icon: const Icon(Icons.file_open_outlined),
            label: Text(t.elegirArchivo),
          ),
          if (_nombre case final nombre?)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.description_outlined),
              title: Text(nombre),
              subtitle: archivo == null
                  ? null
                  : Text(
                      '${t.filasEnArchivo(archivo.filas.length)} · '
                      '${mapeo!.propio ? t.csvDeRodaje : t.csvDeOtraApp}',
                    ),
            ),
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(error)),
                ],
              ),
            ),
          if (archivo != null && mapeo != null) ...[
            ..._mapeoEditable(t, archivo, mapeo),
            const Divider(height: 32),
            if (previa != null)
              ..._resumen(t, previa, nombres, perfil)
            else
              for (final f in mapeo.faltan)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.info_outline),
                  title: Text(_textoFalta(t, f)),
                ),
            const SizedBox(height: 16),
            if (_importando)
              Row(
                children: [
                  const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(),
                  ),
                  const SizedBox(width: 16),
                  Text(t.importando),
                ],
              )
            else
              FilledButton.icon(
                onPressed: aImportar.isEmpty
                    ? null
                    : () => _importar(moto.id, aImportar),
                icon: const Icon(Icons.download_done),
                label: Text(
                  aImportar.isEmpty
                      ? t.seImportaranN(0)
                      : t.importarN(aImportar.length),
                ),
              ),
          ],
        ],
      ),
    );
  }

  List<Widget> _mapeoEditable(Textos t, ArchivoCsv archivo, Mapeo mapeo) {
    final estilo = Theme.of(context).textTheme;
    // El tipo solo sirve para separar las lecturas del historial propio.
    final columnas = [
      for (final c in columnasDe[mapeo.clase]!)
        if (c != ColumnaCsv.tipo || mapeo.propio) c,
    ];
    return [
      const SizedBox(height: 8),
      Text(t.queContiene, style: estilo.titleMedium),
      const SizedBox(height: 8),
      if (clasesPropias.contains(mapeo.clase))
        Text(switch (mapeo.clase) {
          ClaseImportacion.documentos => t.claseDocumentos,
          _ => t.claseMultas,
        })
      else
        SegmentedButton<ClaseImportacion>(
          segments: [
            ButtonSegment(
              value: ClaseImportacion.tanqueadas,
              label: Text(t.claseTanqueadas),
            ),
            ButtonSegment(
              value: ClaseImportacion.gastos,
              label: Text(t.claseGastos),
            ),
            ButtonSegment(
              value: ClaseImportacion.lecturas,
              label: Text(t.claseLecturas),
            ),
          ],
          selected: {mapeo.clase},
          onSelectionChanged: _importando
              ? null
              : (s) => setState(
                  () => _mapeo = _importador!.mapear(archivo, s.single),
                ),
        ),
      const SizedBox(height: 16),
      Text(t.columnasDelArchivo, style: estilo.titleMedium),
      for (final c in columnas)
        Row(
          children: [
            Expanded(child: Text(textoColumnaCsv(t, c))),
            const SizedBox(width: 8),
            Flexible(
              child: DropdownButton<int?>(
                isExpanded: true,
                value: mapeo.columnas[c],
                onChanged: _importando
                    ? null
                    : (i) => setState(() {
                        final nuevo = mapeo.conColumna(c, i);
                        // Otra columna de fechas puede venir en otro orden.
                        _mapeo = c == ColumnaCsv.fecha
                            ? nuevo.con(ordenFecha: ordenFechaDe(archivo, i))
                            : nuevo;
                      }),
                items: [
                  DropdownMenuItem(value: null, child: Text(t.ningunaColumna)),
                  for (final (i, e) in archivo.encabezados.indexed)
                    DropdownMenuItem(
                      value: i,
                      child: Text(
                        e.isEmpty ? '${i + 1}' : e,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      if (!mapeo.propio &&
          ordenFechaImporta(archivo, mapeo.columnas[ColumnaCsv.fecha])) ...[
        const SizedBox(height: 16),
        Text(t.ordenFecha, style: estilo.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<OrdenFecha>(
          segments: [
            ButtonSegment(value: OrdenFecha.diaMes, label: Text(t.fechaDiaMes)),
            ButtonSegment(value: OrdenFecha.mesDia, label: Text(t.fechaMesDia)),
          ],
          selected: {mapeo.ordenFecha},
          onSelectionChanged: _importando
              ? null
              : (s) => setState(() => _mapeo = mapeo.con(ordenFecha: s.single)),
        ),
      ],
      if (!mapeo.propio) ...[
        const SizedBox(height: 16),
        Text(t.separadorDecimal, style: estilo.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<Decimales>(
          segments: [
            ButtonSegment(value: Decimales.coma, label: Text(t.decimalComa)),
            ButtonSegment(value: Decimales.punto, label: Text(t.decimalPunto)),
          ],
          selected: {mapeo.decimales},
          onSelectionChanged: _importando
              ? null
              : (s) => setState(() => _mapeo = mapeo.con(decimales: s.single)),
        ),
      ],
      if (mapeo.clase == ClaseImportacion.tanqueadas &&
          !mapeo.columnas.containsKey(ColumnaCsv.llena))
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: mapeo.llenaSiNoDice,
          onChanged: _importando
              ? null
              : (v) => setState(() => _mapeo = mapeo.con(llenaSiNoDice: v)),
          title: Text(t.llenaSiNoDice),
        ),
    ];
  }

  List<Widget> _resumen(
    Textos t,
    VistaPrevia previa,
    Map<String, String> nombres,
    PerfilRegional perfil,
  ) {
    final estilo = Theme.of(context).textTheme;
    String describir(FilaLista f) => _describir(t, f, nombres, perfil);
    final advertencias = previa.cuantas(EstadoFila.conAdvertencias);
    final duplicadas = previa.cuantas(EstadoFila.duplicada);
    final errores = previa.cuantas(EstadoFila.conErrores);
    final omitidas = previa.cuantas(EstadoFila.omitida);
    final muestra = previa.aImportar.take(_muestra).toList();
    final conProblemas = [
      for (final f in previa.filas)
        if (f.estado != EstadoFila.lista) f,
    ];
    Widget cuenta(IconData icono, String texto) => ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(icono),
      title: Text(texto),
    );
    return [
      Text(t.antesDeImportar, style: estilo.titleMedium),
      Semantics(
        liveRegion: true,
        child: cuenta(
          Icons.download_outlined,
          t.seImportaranN(previa.aImportar.length),
        ),
      ),
      if (advertencias > 0)
        cuenta(Icons.flag_outlined, t.conAdvertenciasN(advertencias)),
      if (duplicadas > 0) ...[
        cuenta(Icons.content_copy_outlined, t.duplicadasN(duplicadas)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _conDuplicados,
          onChanged: _importando
              ? null
              : (v) => setState(() => _conDuplicados = v),
          title: Text(t.importarDuplicados),
          subtitle: Text(t.importarDuplicadosDetalle),
        ),
      ],
      if (errores > 0) cuenta(Icons.block, t.conErroresN(errores)),
      if (omitidas > 0) cuenta(Icons.redo, t.omitidasN(omitidas)),
      if (muestra.isNotEmpty) ...[
        const SizedBox(height: 16),
        Text(t.asiQuedan, style: estilo.titleSmall),
        for (final f in muestra)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(describir(f)),
          ),
      ],
      if (conProblemas.isNotEmpty) ...[
        const SizedBox(height: 16),
        Text(t.filasConProblemas, style: estilo.titleSmall),
        for (final f in conProblemas.take(_maximoListadas))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(switch (f.estado) {
              EstadoFila.conErrores => Icons.block,
              EstadoFila.duplicada => Icons.content_copy_outlined,
              EstadoFila.omitida => Icons.redo,
              _ => Icons.flag_outlined,
            }),
            title: Text(
              [
                t.filaN(f.numero),
                if (f.contenido case final c?) describir(c),
              ].join(' · '),
            ),
            subtitle: Text(_motivos(t, f).join('\n')),
          ),
        if (conProblemas.length > _maximoListadas)
          Text('… ${conProblemas.length - _maximoListadas}'),
      ],
    ];
  }

  static String _describir(
    Textos t,
    FilaLista f,
    Map<String, String> nombres,
    PerfilRegional perfil,
  ) => switch (f) {
    TanqueadaLista(:final borrador, :final revision) => [
      Formato.fecha(borrador.fecha),
      if (borrador.lecturaM case final m?) Formato.km(m),
      Formato.volumen(revision.valores!.ml, borrador.unidad),
      Formato.dinero(revision.valores!.total),
    ].join(' · '),
    GastoListo(:final borrador) => [
      Formato.fecha(borrador.fecha),
      switch (borrador.detalle) {
        GastoGeneral(:final categoria) => nombres[categoria] ?? categoria,
        _ => '',
      },
      ?borrador.descripcion,
      Formato.dinero(borrador.importeConSigno ?? 0),
    ].join(' · '),
    LecturaLista(:final fecha, :final ubicacion) => [
      Formato.fecha(fecha),
      Formato.km(ubicacion.lecturaM ?? 0),
    ].join(' · '),
    DocumentoListo(:final borrador, :final pago) => [
      perfil.documento(borrador.tipo)?.nombre ??
          borrador.nombrePropio ??
          borrador.tipo,
      [
        if (borrador.desde case final d?) Formato.fecha(d),
        if (borrador.vence case final v?) Formato.fecha(v),
      ].join(' – '),
      if (pago case final p?) Formato.dinero(p.borrador.importeConSigno ?? 0),
    ].join(' · '),
    MultaLista(:final borrador, :final estado) => [
      Formato.fecha(borrador.fecha),
      ?borrador.motivo,
      if (borrador.valor case final v?) Formato.dinero(v),
      textoEstadoMulta(t, estado),
    ].join(' · '),
  };

  static List<String> _motivos(Textos t, FilaRevisada f) => [
    for (final p in f.problemas)
      switch (p.tipo) {
        TipoProblema.falta => t.problemaFalta(_columna(t, p.columna)),
        TipoProblema.noEsNumero => t.problemaNoEsNumero(
          _columna(t, p.columna),
          p.texto ?? '',
        ),
        TipoProblema.fechaIlegible => t.problemaFechaIlegible(p.texto ?? ''),
        TipoProblema.fechaInexistente => t.problemaFechaInexistente(
          p.texto ?? '',
        ),
        TipoProblema.valorDesconocido => t.problemaValorDesconocido(
          _columna(t, p.columna),
          p.texto ?? '',
        ),
        TipoProblema.fueraDeRango => t.problemaFueraDeRango(
          _columna(t, p.columna),
          p.texto ?? '',
        ),
        TipoProblema.sinCalcular => t.problemaSinCalcular,
      },
    for (final h in f.hallazgos) textoHallazgo(t, h.codigo),
    for (final n in f.notas)
      switch (n) {
        NotaDeFila.categoriaComoOtros => t.categoriaComoOtros,
        NotaDeFila.pagoVinculado => t.pagoVinculado,
      },
    if (f.omision case final o?)
      switch (o) {
        MotivoOmision.usaCsvTanqueadas => t.omitidaTanqueada,
        MotivoOmision.usaCsvGastos => t.omitidaGasto,
        MotivoOmision.noSeImporta => t.omitidaNoSeImporta,
      },
  ];

  static String _columna(Textos t, ColumnaCsv? c) =>
      c == null ? '' : textoColumnaCsv(t, c).toLowerCase();

  static String _textoFalta(Textos t, FaltaEnMapeo f) => switch (f) {
    FaltaEnMapeo.fecha => t.faltaColumnaFecha,
    FaltaEnMapeo.odometro => t.faltaColumnaOdometro,
    FaltaEnMapeo.importe => t.faltaColumnaImporte,
    FaltaEnMapeo.dosDeTres => t.faltaDosDeTres,
  };
}
