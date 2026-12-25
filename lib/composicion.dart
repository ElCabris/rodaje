import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:motor/motor.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'core/fotos.dart';
import 'data/adjuntos/igualar_cifrado.dart';
import 'data/adjuntos/almacen.dart';
import 'data/adjuntos/fotos_del_telefono.dart';
import 'data/adjuntos/sin_uso.dart';
import 'data/db/ajustes.dart';
import 'data/db/apertura.dart';
import 'data/db/base.dart';
import 'data/db/cifrado.dart';
import 'data/db/escritura.dart';
import 'data/db/llavero.dart';
import 'data/db/registros.dart';
import 'features/analysis/data/alertas_drift.dart';
import 'features/analysis/domain/alertas.dart';
import 'features/analysis/domain/propiedad.dart';
import 'features/documents/data/documentos_drift.dart';
import 'features/documents/domain/documentos.dart';
import 'features/expenses/data/gastos_drift.dart';
import 'features/expenses/domain/gasto.dart';
import 'features/expenses/domain/resumen_gastos.dart';
import 'features/fuel/data/combustible_drift.dart';
import 'features/fuel/domain/consumo_de_moto.dart';
import 'features/fuel/domain/tanqueada.dart';
import 'features/garage/data/motos_drift.dart';
import 'features/garage/domain/moto.dart';
import 'features/maintenance/data/fallas_drift.dart';
import 'features/maintenance/data/taller_drift.dart';
import 'features/maintenance/domain/falla.dart';
import 'features/maintenance/domain/intervencion.dart';
import 'features/maintenance/domain/trabajos_de_moto.dart';
import 'features/planner/data/planes_drift.dart';
import 'features/planner/domain/agenda.dart';
import 'features/planner/domain/plan_de_moto.dart';
import 'features/settings/data/avisos_drift.dart';
import 'features/settings/data/cifrado_en_archivo.dart';
import 'features/settings/data/respaldos_en_archivo.dart';
import 'features/settings/domain/cifrado.dart';
import 'features/settings/domain/recordatorio.dart';
import 'data/csv/csv.dart';
import 'features/report/domain/importar.dart';
import 'features/report/data/importacion_drift.dart';
import 'features/report/data/anuncios_drift.dart';
import 'features/report/data/fotos_de_moto_drift.dart';
import 'features/report/data/mantenimientos_de_moto_drift.dart';
import 'features/report/domain/anuncios.dart';
import 'features/report/domain/informe.dart';
import 'features/report/domain/valoracion.dart';
import 'features/settings/domain/respaldo.dart';
import 'features/timeline/data/bitacora_drift.dart';
import 'features/timeline/domain/registro.dart';

/// Único sitio donde las pantallas se encuentran con la base de datos. Ellas
/// solo conocen las interfaces de `domain`.

final archivoBaseProvider = FutureProvider<File>((_) async {
  final carpeta = await getApplicationSupportDirectory();
  return File(p.join(carpeta.path, 'rodaje.db'));
});

/// La base abierta y lo que cuelga de ella. Tras restaurar un respaldo se
/// invalida, y todo lo demás se vuelve a leer.
final llaveroProvider = Provider<Llavero>((_) => const LlaveroDelSistema());

/// La clave con que se abre la base, o `null` si está en claro. Lo decide el
/// propio archivo, no un ajuste: así nunca se usa la clave equivocada.
final claveBaseProvider = FutureProvider<ClaveBase?>((ref) async {
  final archivo = await ref.watch(archivoBaseProvider.future);
  if (!estaCifrada(archivo)) return null;
  return await ref.read(llaveroProvider).leer() ?? (throw const BaseIlegible());
});

final entornoProvider = FutureProvider<Entorno>((ref) async {
  final archivo = await ref.watch(archivoBaseProvider.future);
  final clave = await ref.watch(claveBaseProvider.future);
  // Lo que dejó un cambio de cifrado interrumpido puede estar en claro.
  borrarCambiosInterrumpidos(archivo);
  final entorno = await Entorno.abrir(await abrirBase(archivo, clave: clave));
  ref.onDispose(entorno.base.close);
  // Al abrir no hay ningún formulario con fotos a medio guardar.
  await borrarFotosSinUso(entorno.base, archivo);
  await igualarCifradoDeFotos(
    archivo,
    clave: clave,
    llavero: ref.read(llaveroProvider),
  );
  return entorno;
});

final class Entorno {
  Entorno._(this.base, Escritor escritor)
    : motos = MotosDrift(base, escritor),
      bitacora = BitacoraDrift(base, escritor),
      combustible = CombustibleDrift(base, escritor),
      gastos = GastosDrift(base, escritor),
      taller = TallerDrift(base, escritor),
      fallas = FallasDrift(base, escritor),
      planes = PlanesDrift(base, escritor),
      alertas = AlertasDrift(base, escritor),
      anuncios = AnunciosDrift(base, escritor),
      documentos = DocumentosDrift(base, escritor),
      mantenimientos = MantenimientosDeMotoDrift(base),
      avisos = AvisosDrift(base),
      importacion = ImportacionDrift(
        escritor,
        CombustibleDrift(base, escritor),
        GastosDrift(base, escritor),
        BitacoraDrift(base, escritor),
        DocumentosDrift(base, escritor),
      );

  static Future<Entorno> abrir(BaseRodaje base) async {
    final ajustes = Ajustes(base);
    var dispositivo = await ajustes.leer(Ajustes.dispositivo);
    if (dispositivo == null) {
      dispositivo = nuevoId();
      await ajustes.guardar(Ajustes.dispositivo, dispositivo);
    }
    return Entorno._(
      base,
      await Escritor.crear(base, dispositivo: dispositivo),
    );
  }

  final BaseRodaje base;
  final RepositorioMotos motos;
  final RepositorioBitacora bitacora;
  final RepositorioCombustible combustible;
  final RepositorioGastos gastos;
  final RepositorioTaller taller;
  final RepositorioFallas fallas;
  final RepositorioPlanes planes;
  final RepositorioAlertas alertas;
  final RepositorioAnuncios anuncios;
  final RepositorioDocumentos documentos;
  final MantenimientosDeMoto mantenimientos;
  final RepositorioAvisos avisos;
  final DestinoImportacion importacion;
}

final relojProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// La app puede quedar días en segundo plano. Al volver en otra fecha se
/// recalcula todo lo que depende de ella: un plan pudo vencer mientras tanto.
final hoyProvider = Provider<Fecha Function()>((ref) {
  final reloj = ref.watch(relojProvider);
  Fecha hoy() => Fecha.deInstante(reloj());
  final dia = hoy();
  final ciclo = AppLifecycleListener(
    onResume: () {
      if (hoy() != dia) ref.invalidateSelf();
    },
  );
  ref.onDispose(ciclo.dispose);
  return hoy;
});

final motosProvider = StreamProvider<List<Moto>>((ref) async* {
  yield* (await ref.watch(entornoProvider.future)).motos.observar();
});

final motoActivaProvider = StreamProvider<Moto?>((ref) async* {
  yield* (await ref.watch(entornoProvider.future)).motos.observarActiva();
});

final _idActivaProvider = Provider<String?>(
  (ref) => ref.watch(motoActivaProvider.select((m) => m.value?.id)),
);

/// Datos de la moto activa. Al cambiar de moto se vuelven a consultar.
StreamProvider<List<T>> _deLaActiva<T>(
  Stream<List<T>> Function(Entorno e, String motoId) consulta,
) => StreamProvider<List<T>>((ref) async* {
  final id = ref.watch(_idActivaProvider);
  final entorno = await ref.watch(entornoProvider.future);
  if (id != null) yield* consulta(entorno, id);
});

final tablerosProvider = _deLaActiva((e, id) => e.motos.observarTableros(id));
final lineaProvider = _deLaActiva((e, id) => e.bitacora.observar(id));

final tanqueadasProvider = _deLaActiva((e, id) => e.combustible.observar(id));

/// `null` mientras se cargan los datos.
final consumoProvider = Provider<ConsumoDeMoto?>((ref) {
  final moto = ref.watch(motoActivaProvider).value;
  final tanqueadas = ref.watch(tanqueadasProvider).value;
  final tableros = ref.watch(tablerosProvider).value;
  if (moto == null || tanqueadas == null || tableros == null) return null;
  return analizarConsumo(
    tanqueadas: tanqueadas,
    tableros: tableros,
    capacidadMl: moto.capacidadMl,
    reservaMl: moto.reservaMl,
  );
});

final categoriasProvider = StreamProvider<List<CategoriaGasto>>((ref) async* {
  yield* (await ref.watch(entornoProvider.future)).gastos.observarCategorias();
});

final lineasCostoProvider = _deLaActiva((e, id) => e.gastos.observarLineas(id));

final valorProvider = StreamProvider<ValorDeMoto>((ref) async* {
  final id = ref.watch(_idActivaProvider);
  final entorno = await ref.watch(entornoProvider.future);
  if (id != null) yield* entorno.motos.observarValor(id);
});

/// Costo total de propiedad de la moto activa. `null` mientras se cargan los
/// datos.
final propiedadProvider = Provider<AnalisisPropiedad?>((ref) {
  final valor = ref.watch(valorProvider).value;
  final lineas = ref.watch(lineasCostoProvider).value;
  final linea = ref.watch(lineaProvider).value;
  final tableros = ref.watch(tablerosProvider).value;
  if (valor == null || lineas == null || linea == null || tableros == null) {
    return null;
  }
  return analizarPropiedad(
    valor: valor,
    lineas: lineas,
    linea: linea,
    tableros: tableros,
  );
});

final anunciosProvider = _deLaActiva((e, id) => e.anuncios.observar(id));

final documentosProvider = _deLaActiva((e, id) => e.documentos.observar(id));

/// Los de todas las motos, para los avisos.
final documentosDeTodasProvider = StreamProvider<List<Documento>>((ref) async* {
  yield* (await ref.watch(entornoProvider.future)).documentos.observarTodos();
});
final multasProvider = _deLaActiva((e, id) => e.documentos.observarMultas(id));

/// Moneda y documentos periódicos del país. La app nació en Colombia; otro
/// país sería otro perfil, sin tocar la base ni el cálculo.
final perfilRegionalProvider = Provider<PerfilRegional>((_) => perfilColombia);

/// Documentos y multas de la moto activa. `null` mientras se cargan.
final situacionLegalProvider = Provider<SituacionLegal?>((ref) {
  final documentos = ref.watch(documentosProvider).value;
  final multas = ref.watch(multasProvider).value;
  if (documentos == null || multas == null) return null;
  return situacionLegal(
    documentos,
    multas,
    perfil: ref.watch(perfilRegionalProvider),
    hoy: ref.watch(hoyProvider)(),
  );
});
final ajustesVentaProvider = _deLaActiva(
  (e, id) => e.anuncios.observarAjustes(id),
);

/// Rango de venta de la moto activa con sus anuncios. `null` mientras se
/// cargan: al cambiar de moto no se mezclan los anuncios de una con el año de
/// la otra.
final valoracionProvider = Provider<Valoracion?>((ref) {
  T? listo<T>(AsyncValue<T> v) => v.isLoading ? null : v.value;
  final moto = listo(ref.watch(motoActivaProvider));
  final anuncios = listo(ref.watch(anunciosProvider));
  final ajustes = listo(ref.watch(ajustesVentaProvider));
  final linea = listo(ref.watch(lineaProvider));
  if (moto == null || anuncios == null || ajustes == null || linea == null) {
    return null;
  }
  return valorar(
    anuncios: anuncios,
    ajustes: ajustes,
    hoy: ref.watch(hoyProvider)(),
    anio: moto.anio,
    odometroM: [for (final r in linea) ?r.totalM].lastOrNull,
  );
});

final fotosDeMotoProvider = FutureProvider<FotosDeMoto>(
  (ref) async => FotosDeMotoDrift(
    (await ref.watch(entornoProvider.future)).base,
    ref.watch(fotosProvider),
  ),
);

/// Las fotos de la moto activa, para elegir cuáles van en el informe.
final fotosParaInformeProvider = StreamProvider<List<FotoDeMoto>>((ref) async* {
  final id = ref.watch(_idActivaProvider);
  final fotos = await ref.watch(fotosDeMotoProvider.future);
  if (id != null) yield* fotos.observar(id);
});

final _mantenimientosParaInformeProvider =
    StreamProvider<Map<String, DetalleMantenimiento>>((ref) async* {
      final id = ref.watch(_idActivaProvider);
      final entorno = await ref.watch(entornoProvider.future);
      if (id != null) yield* entorno.mantenimientos.observar(id);
    });

/// Lo que el informe de venta puede usar de la moto activa, todavía con lo
/// privado. `null` mientras se cargan los datos.
final datosInformeProvider = Provider<DatosInforme?>((ref) {
  T? listo<T>(AsyncValue<T> v) => v.isLoading ? null : v.value;
  final moto = listo(ref.watch(motoActivaProvider));
  final linea = listo(ref.watch(lineaProvider));
  final tableros = listo(ref.watch(tablerosProvider));
  final fallas = listo(ref.watch(fallasProvider));
  final lineas = listo(ref.watch(lineasCostoProvider));
  final anuncios = listo(ref.watch(anunciosProvider));
  final ajustes = listo(ref.watch(ajustesVentaProvider));
  final fotos = listo(ref.watch(fotosParaInformeProvider));
  final mantenimientos = listo(ref.watch(_mantenimientosParaInformeProvider));
  final tanqueadas = listo(ref.watch(tanqueadasProvider));
  final consumo = ref.watch(consumoProvider);
  final agendas = ref.watch(agendasProvider);
  final valoracion = ref.watch(valoracionProvider);
  final legal = ref.watch(situacionLegalProvider);
  if (moto == null ||
      linea == null ||
      tableros == null ||
      fallas == null ||
      lineas == null ||
      anuncios == null ||
      ajustes == null ||
      fotos == null ||
      mantenimientos == null ||
      tanqueadas == null ||
      consumo == null ||
      agendas == null ||
      valoracion == null ||
      legal == null) {
    return null;
  }
  return DatosInforme(
    moto: moto,
    linea: linea,
    tableros: tableros,
    fallas: fallas,
    agenda: agendas[moto.id],
    lineas: lineas,
    valoracion: valoracion,
    anuncios: anuncios,
    ajustes: ajustes,
    fotos: fotos,
    mantenimientos: mantenimientos,
    consumo: consumo,
    tanqueadas: tanqueadas,
    legal: legal,
  );
});

/// El mes en curso. `null` mientras se cargan los datos.
final resumenDelMesProvider = Provider<ResumenGastos?>((ref) {
  final lineas = ref.watch(lineasCostoProvider).value;
  final linea = ref.watch(lineaProvider).value;
  if (lineas == null || linea == null) return null;
  final hoy = ref.watch(hoyProvider)();
  return resumirGastos(
    lineas: lineas,
    linea: linea,
    periodo: Periodo.mes(hoy.anio, hoy.mes),
  );
});

final procedimientosProvider = StreamProvider<List<Procedimiento>>((
  ref,
) async* {
  final entorno = await ref.watch(entornoProvider.future);
  yield* entorno.taller.observarProcedimientos();
});

final procedimientosPorIdProvider = Provider<Map<String, Procedimiento>>(
  (ref) => {
    for (final p
        in ref.watch(procedimientosProvider).value ?? const <Procedimiento>[])
      p.id: p,
  },
);

final _decisionesProvider = StreamProvider<Map<String, bool>>((ref) async* {
  final id = ref.watch(_idActivaProvider);
  final entorno = await ref.watch(entornoProvider.future);
  if (id != null) yield* entorno.taller.observarDecisiones(id);
});

/// Lo que se ofrece al anotar un mantenimiento o un plan de la moto activa.
/// `null` mientras se cargan los datos.
final trabajosProvider = Provider<TrabajosDeMoto?>((ref) {
  final moto = ref.watch(motoActivaProvider).value;
  final todos = ref.watch(procedimientosProvider).value;
  final decisiones = ref.watch(_decisionesProvider).value;
  final realizaciones = ref.watch(_realizacionesProvider).value;
  final planes = ref.watch(_planesProvider).value;
  if (moto == null ||
      todos == null ||
      decisiones == null ||
      realizaciones == null ||
      planes == null) {
    return null;
  }
  return trabajosDe(
    moto,
    todos,
    decisiones: decisiones,
    usados: {
      for (final r in realizaciones[moto.id] ?? const <Realizacion>[])
        r.procedimientoId,
      for (final p in planes)
        if (p.motoId == moto.id) p.procedimiento.id,
    },
  );
});

final fallasProvider = _deLaActiva((e, id) => e.fallas.observar(id));

final talleresProvider = StreamProvider<List<String>>((ref) async* {
  yield* (await ref.watch(entornoProvider.future)).taller.observarTalleres();
});

/// El detalle de una intervención. Se vuelve a leer cada vez que se abre.
final intervencionProvider = FutureProvider.autoDispose
    .family<BorradorIntervencion, String>(
      (ref, id) async =>
          (await ref.watch(entornoProvider.future)).taller.leer(id),
    );

/// Las fotos de un registro. Se vuelven a leer cada vez que se abre.
final fotosDeRegistroProvider = FutureProvider.autoDispose
    .family<List<Foto>, String>(
      (ref, id) async =>
          (await ref.watch(entornoProvider.future)).bitacora.fotos(id),
    );

StreamProvider<T> _dePlanes<T>(
  Stream<T> Function(RepositorioPlanes) consulta,
) => StreamProvider<T>((ref) async* {
  yield* consulta((await ref.watch(entornoProvider.future)).planes);
});

final _planesProvider = _dePlanes((p) => p.observar());
final _realizacionesProvider = _dePlanes((p) => p.observarRealizaciones());
final _lecturasProvider = _dePlanes((p) => p.observarLecturas());

/// Lo que le toca a cada moto, por su identificador. `null` mientras se cargan
/// los datos.
final agendasProvider = Provider<Map<String, Agenda>?>((ref) {
  final motos = ref.watch(motosProvider).value;
  final planes = ref.watch(_planesProvider).value;
  final realizaciones = ref.watch(_realizacionesProvider).value;
  final lecturas = ref.watch(_lecturasProvider).value;
  if (motos == null ||
      planes == null ||
      realizaciones == null ||
      lecturas == null) {
    return null;
  }
  final hoy = ref.watch(hoyProvider)();
  return {
    for (final m in motos)
      m.id: armarAgenda(
        planes: planes.where((p) => p.motoId == m.id),
        realizaciones: realizaciones[m.id] ?? const [],
        lecturas: lecturas[m.id] ?? const [],
        hoy: hoy,
      ),
  };
});

final agendaActivaProvider = Provider<Agenda?>(
  (ref) => ref.watch(agendasProvider)?[ref.watch(_idActivaProvider)],
);

final _alertasGuardadasProvider = _deLaActiva(
  (e, id) => e.alertas.observar(id),
);

final _tallerProvider = StreamProvider<HistorialTaller>((ref) async* {
  final id = ref.watch(_idActivaProvider);
  final entorno = await ref.watch(entornoProvider.future);
  if (id != null) yield* entorno.alertas.observarTaller(id);
});

/// Lo que dicen hoy las reglas de la moto activa. `null` mientras algo se
/// carga: al cambiar de moto, los datos de la anterior siguen a la vista hasta
/// que llegan los nuevos, y no deben mezclarse.
final deteccionProvider = Provider<Deteccion?>((ref) {
  T? listo<T>(AsyncValue<T> v) => v.isLoading ? null : v.value;
  final moto = listo(ref.watch(motoActivaProvider));
  final guardadas = listo(ref.watch(_alertasGuardadasProvider));
  final taller = listo(ref.watch(_tallerProvider));
  final lineas = listo(ref.watch(lineasCostoProvider));
  final linea = listo(ref.watch(lineaProvider));
  final tanqueadas = listo(ref.watch(tanqueadasProvider));
  final tableros = listo(ref.watch(tablerosProvider));
  final consumo = ref.watch(consumoProvider);
  final agendas = ref.watch(agendasProvider);
  if (moto == null ||
      guardadas == null ||
      taller == null ||
      lineas == null ||
      linea == null ||
      tanqueadas == null ||
      tableros == null ||
      consumo == null ||
      agendas == null) {
    return null;
  }
  return detectar(
    ventanas: consumo.ventanas,
    guardadas: guardadas,
    taller: taller,
    agenda: agendas[moto.id],
    lineas: lineas,
    linea: linea,
    hoy: ref.watch(hoyProvider)(),
  );
});

/// Las alertas de la moto activa con sus valores de hoy. `null` mientras se
/// cargan.
final alertasProvider = Provider<List<AlertaDeMoto>?>((ref) {
  final guardadas = ref.watch(_alertasGuardadasProvider).value;
  final deteccion = ref.watch(deteccionProvider);
  if (guardadas == null || deteccion == null) return null;
  return unirAlertas(guardadas, deteccion);
});

/// Guarda lo que cambia en las alertas de la moto activa. Vive mientras la app
/// esté abierta.
///
/// Espera a que los datos se asienten: tras guardar algo, cada consulta se
/// actualiza por su lado, y en medio un plan podría parecer vencido.
final conciliadorProvider = Provider<void>((ref) {
  Timer? espera;
  ref.listen(deteccionProvider, fireImmediately: true, (_, d) {
    espera?.cancel();
    if (d == null) return;
    espera = Timer(const Duration(milliseconds: 300), () async {
      final deteccion = ref.read(deteccionProvider);
      final moto = ref.read(motoActivaProvider).value;
      if (deteccion == null || moto == null) return;
      try {
        final entorno = await ref.read(entornoProvider.future);
        await entorno.alertas.conciliar(moto.id, deteccion);
      } on Object catch (e) {
        // Sin guardarlas, las alertas se vuelven a calcular la próxima vez.
        debugPrint('No se pudieron guardar las alertas: $e');
      }
    });
  });
  ref.onDispose(() => espera?.cancel());
});

/// Con la base cifrada, las fotos también.
final fotosProvider = Provider<Fotos>(
  (ref) => FotosDelTelefono(
    () async => AlmacenDeAdjuntos.junto(
      await ref.read(archivoBaseProvider.future),
      clave: await ref.read(claveBaseProvider.future),
    ),
  ),
);

/// Guarda un archivo donde el usuario elija, con el selector del sistema: la
/// app no necesita permisos de almacenamiento. `false` si cancela.
final guardarArchivoProvider =
    Provider<Future<bool> Function(String nombre, Uint8List bytes)>(
      (_) =>
          (nombre, bytes) async =>
              await FilePicker.saveFile(fileName: nombre, bytes: bytes) != null,
    );

/// Un archivo que elige el usuario, con su nombre. `null` si cancela.
final elegirArchivoProvider = Provider<Future<(String, Uint8List)?> Function()>(
  (_) => () async {
    final elegidos = await FilePicker.pickFiles();
    if (elegidos.isEmpty) return null;
    final f = elegidos.first;
    if ((await f.length() ?? 0) > maximoBytesCsv) {
      throw const CsvIlegible(MotivoCsvIlegible.muyGrande);
    }
    return (f.name, await f.readAsBytes());
  },
);

final respaldosProvider = Provider<Respaldos>(
  (ref) => RespaldosEnArchivo(
    base: () async => (await ref.read(entornoProvider.future)).base,
    archivo: () => ref.read(archivoBaseProvider.future),
    clave: () => ref.read(claveBaseProvider.future),
    alReemplazar: () => ref.invalidate(entornoProvider),
  ),
);

final cifradoProvider = Provider<CifradoDeBase>(
  (ref) => CifradoEnArchivo(
    archivo: () => ref.read(archivoBaseProvider.future),
    llavero: ref.watch(llaveroProvider),
    cerrar: () async => (await ref.read(entornoProvider.future)).base.close(),
    // La base se vuelve a abrir con la clave que diga el archivo.
    alCambiar: () => ref.invalidate(claveBaseProvider),
  ),
);

/// Se vuelve a preguntar cada vez que la base se abre de nuevo.
final estadoCifradoProvider = FutureProvider<EstadoCifrado>((ref) async {
  await ref.watch(entornoProvider.future);
  return ref.watch(cifradoProvider).estado();
});

enum Etapa { cargando, error, sinMoto, lista }

final etapaProvider = Provider<Etapa>((ref) {
  final moto = ref.watch(motoActivaProvider);
  if (ref.watch(entornoProvider).hasError || moto.hasError) return Etapa.error;
  if (!moto.hasValue) return Etapa.cargando;
  return moto.value == null ? Etapa.sinMoto : Etapa.lista;
});
