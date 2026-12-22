import 'package:motor/motor.dart';

import '../../documents/domain/documentos.dart';
import '../../expenses/domain/gasto.dart';
import '../../expenses/domain/revisar_gasto.dart';
import '../../fuel/domain/revisar.dart';
import '../../fuel/domain/tanqueada.dart';
import '../../timeline/domain/registro.dart';
import '../../timeline/domain/ubicar.dart';
import 'csv.dart';

/// Lo que se puede traer de un CSV. Del historial solo salen las lecturas del
/// odómetro: sus demás filas no traen lo necesario, como el volumen de una
/// tanqueada o los trabajos de un mantenimiento. Los documentos y las multas
/// solo se reconocen en los CSV que exporta Rodaje.
enum ClaseImportacion { tanqueadas, gastos, lecturas, documentos, multas }

/// Los datos de cada clase, en el orden en que se muestran.
const columnasDe = <ClaseImportacion, List<ColumnaCsv>>{
  ClaseImportacion.tanqueadas: [
    ColumnaCsv.fecha,
    ColumnaCsv.odometro,
    ColumnaCsv.llena,
    ColumnaCsv.litros,
    ColumnaCsv.galones,
    ColumnaCsv.precioUnitario,
    ColumnaCsv.unidadPrecio,
    ColumnaCsv.total,
    ColumnaCsv.nivelDespues,
    ColumnaCsv.faltoAnterior,
    ColumnaCsv.estacion,
    ColumnaCsv.nota,
  ],
  ClaseImportacion.gastos: [
    ColumnaCsv.fecha,
    ColumnaCsv.categoria,
    ColumnaCsv.importe,
    ColumnaCsv.detalle,
    ColumnaCsv.odometro,
    ColumnaCsv.recurrente,
    ColumnaCsv.nota,
  ],
  ClaseImportacion.lecturas: [
    ColumnaCsv.fecha,
    ColumnaCsv.odometro,
    ColumnaCsv.tipo,
  ],
  ClaseImportacion.documentos: [
    ColumnaCsv.documento,
    ColumnaCsv.desde,
    ColumnaCsv.vence,
    ColumnaCsv.entidad,
    ColumnaCsv.fechaPago,
    ColumnaCsv.importe,
    ColumnaCsv.numero,
    ColumnaCsv.nota,
  ],
  ClaseImportacion.multas: [
    ColumnaCsv.fecha,
    ColumnaCsv.motivo,
    ColumnaCsv.valor,
    ColumnaCsv.estadoMulta,
    ColumnaCsv.fechaPago,
    ColumnaCsv.importe,
    ColumnaCsv.numero,
    ColumnaCsv.nota,
  ],
};

/// Las que vienen solo de una exportación propia: no se eligen a mano.
const clasesPropias = {ClaseImportacion.documentos, ClaseImportacion.multas};

/// Un CSV ya partido en celdas. La primera fila es el encabezado.
final class ArchivoCsv {
  ArchivoCsv(List<List<String>> filas)
    : encabezados = [
        for (final c in filas.isEmpty ? const <String>[] : filas.first)
          c.trim(),
      ],
      filas = filas.length < 2 ? const [] : filas.sublist(1);

  final List<String> encabezados;
  final List<List<String>> filas;
}

/// La fila como la ve el usuario en una hoja de cálculo: el encabezado es la 1.
int numeroDeFila(int indice) => indice + 2;

/// Rodaje escribe con punto decimal; una hoja de cálculo en Colombia, con coma.
enum Decimales { coma, punto }

/// En `03/04/2026`, cuál número es el día. En Colombia va primero el día; en
/// una app en inglés, el mes. Rodaje escribe `2026-04-03`, que no deja duda.
enum OrdenFecha { diaMes, mesDia }

enum FaltaEnMapeo {
  fecha,
  odometro,
  importe,

  /// Una tanqueada necesita dos de tres: volumen, precio por unidad y total.
  dosDeTres,
}

/// Qué columna del archivo lleva cada dato.
final class Mapeo {
  const Mapeo({
    required this.clase,
    this.columnas = const {},
    this.decimales = Decimales.coma,
    this.ordenFecha = OrdenFecha.diaMes,
    this.propio = false,
    this.llenaSiNoDice = true,
  });

  final ClaseImportacion clase;

  /// Índice de la columna de cada dato.
  final Map<ColumnaCsv, int> columnas;
  final Decimales decimales;
  final OrdenFecha ordenFecha;

  /// Viene de una exportación de Rodaje: se le quitan los apóstrofos que
  /// desactivaban fórmulas, y nada más.
  final bool propio;

  /// Para tanqueadas sin columna de tanque lleno.
  final bool llenaSiNoDice;

  Mapeo con({
    ClaseImportacion? clase,
    Map<ColumnaCsv, int>? columnas,
    Decimales? decimales,
    OrdenFecha? ordenFecha,
    bool? llenaSiNoDice,
  }) => Mapeo(
    clase: clase ?? this.clase,
    columnas: columnas ?? this.columnas,
    decimales: decimales ?? this.decimales,
    ordenFecha: ordenFecha ?? this.ordenFecha,
    propio: propio,
    llenaSiNoDice: llenaSiNoDice ?? this.llenaSiNoDice,
  );

  /// Con [columna] en el dato [c], o sin él si es `null`. Una columna lleva un
  /// solo dato: se quita de donde estuviera.
  Mapeo conColumna(ColumnaCsv c, int? columna) => con(
    columnas: {
      for (final e in columnas.entries)
        if (e.key != c && e.value != columna) e.key: e.value,
      c: ?columna,
    },
  );

  Set<FaltaEnMapeo> get faltan {
    bool hay(ColumnaCsv c) => columnas.containsKey(c);
    final tres = [
      hay(ColumnaCsv.litros) || hay(ColumnaCsv.galones),
      hay(ColumnaCsv.precioUnitario),
      hay(ColumnaCsv.total),
    ].where((x) => x).length;
    return {
      if (clase != ClaseImportacion.documentos && !hay(ColumnaCsv.fecha))
        FaltaEnMapeo.fecha,
      ...switch (clase) {
        ClaseImportacion.tanqueadas when tres < 2 => {FaltaEnMapeo.dosDeTres},
        ClaseImportacion.gastos when !hay(ColumnaCsv.importe) => {
          FaltaEnMapeo.importe,
        },
        ClaseImportacion.lecturas when !hay(ColumnaCsv.odometro) => {
          FaltaEnMapeo.odometro,
        },
        _ => const <FaltaEnMapeo>{},
      },
    };
  }
}

/// Cómo escribe Rodaje sus encabezados y valores, en el idioma de la app.
final class TextosCsv {
  const TextosCsv({
    required this.encabezados,
    required this.tipos,
    this.estadosMulta = const {},
    this.multa = 'Multa',
    this.si = 'sí',
    this.no = 'no',
  });

  final Map<ColumnaCsv, String> encabezados;

  /// El nombre de cada tipo de registro en la columna «Tipo».
  final Map<String, TipoRegistro> tipos;

  /// El nombre de cada estado en la columna «Estado» de las multas.
  final Map<String, EstadoMulta> estadosMulta;

  /// La descripción del gasto de una multa sin motivo.
  final String multa;
  final String si;
  final String no;
}

/// `detectar`, `mapear` y la [vistaPrevia], que es la misma para todos.
abstract interface class Importador {
  /// Qué trae el archivo, o `null` si no lo reconoce.
  ClaseImportacion? detectar(ArchivoCsv archivo);

  /// Qué columna lleva cada dato de [clase].
  Mapeo mapear(ArchivoCsv archivo, ClaseImportacion clase);
}

/// El primero que reconozca el archivo: la exportación propia antes que
/// cualquier otra.
(Importador, ClaseImportacion)? reconocer(
  ArchivoCsv archivo,
  TextosCsv textos,
) {
  for (final i in [ImportadorRodaje(textos), const ImportadorGenerico()]) {
    if (i.detectar(archivo) case final clase?) return (i, clase);
  }
  return null;
}

/// Los CSV que exporta Rodaje: historial, gastos y tanqueadas.
final class ImportadorRodaje implements Importador {
  const ImportadorRodaje(this.textos);
  final TextosCsv textos;

  Map<String, ColumnaCsv> get _propios => {
    for (final e in textos.encabezados.entries) _normal(e.value): e.key,
  };

  @override
  ClaseImportacion? detectar(ArchivoCsv archivo) {
    final propios = _propios;
    final cols = [for (final e in archivo.encabezados) propios[_normal(e)]];
    if (cols.contains(null)) return null;
    if (cols.contains(ColumnaCsv.documento)) return ClaseImportacion.documentos;
    if (!cols.contains(ColumnaCsv.fecha)) return null;
    if (cols.contains(ColumnaCsv.estadoMulta)) return ClaseImportacion.multas;
    if (cols.contains(ColumnaCsv.tipo)) return ClaseImportacion.lecturas;
    if (cols.contains(ColumnaCsv.litros) || cols.contains(ColumnaCsv.galones)) {
      return ClaseImportacion.tanqueadas;
    }
    if (cols.contains(ColumnaCsv.categoria)) return ClaseImportacion.gastos;
    return null;
  }

  @override
  Mapeo mapear(ArchivoCsv archivo, ClaseImportacion clase) {
    final propios = _propios;
    return Mapeo(
      clase: clase,
      decimales: Decimales.punto,
      propio: true,
      columnas: {
        for (final (i, e) in archivo.encabezados.indexed)
          if (propios[_normal(e)] case final c?
              when columnasDe[clase]!.contains(c))
            c: i,
      },
    );
  }
}

/// Cualquier otro CSV: reconoce las columnas por su nombre, en español o en
/// inglés.
final class ImportadorGenerico implements Importador {
  const ImportadorGenerico();

  static const _dinero = [
    'total',
    'valor',
    'valor total',
    'monto',
    'importe',
    'costo',
    'cost',
    'amount',
    'pagado',
    'pago',
  ];

  // El orden importa: una columna solo lleva un dato, y el precio por unidad se
  // busca antes que el total.
  static const _alias = <ColumnaCsv, List<String>>{
    ColumnaCsv.fecha: ['fecha', 'date', 'dia', 'day'],
    ColumnaCsv.odometro: [
      'odometro',
      'odometer',
      'km',
      'kms',
      'kilometraje',
      'kilometros',
      'mileage',
    ],
    ColumnaCsv.litros: ['litros', 'l', 'lt', 'lts', 'liters', 'litres'],
    ColumnaCsv.galones: ['galones', 'gal', 'galon', 'gallons'],
    ColumnaCsv.precioUnitario: [
      'precio por unidad',
      'precio por galon',
      'precio por litro',
      'precio/gal',
      'precio/l',
      'precio unitario',
      'valor unitario',
      'unit price',
      'precio',
      'price',
    ],
    ColumnaCsv.total: _dinero,
    ColumnaCsv.importe: [..._dinero, 'precio', 'price'],
    ColumnaCsv.llena: ['llena', 'lleno', 'tanque lleno', 'completa', 'full'],
    ColumnaCsv.categoria: ['categoria', 'category', 'concepto', 'tipo'],
    ColumnaCsv.detalle: ['descripcion', 'detalle', 'description', 'producto'],
    ColumnaCsv.nota: [
      'nota',
      'notas',
      'note',
      'notes',
      'comentario',
      'comentarios',
      'observaciones',
    ],
    ColumnaCsv.estacion: ['estacion', 'station', 'gasolinera', 'bomba'],
    ColumnaCsv.recurrente: ['recurrente', 'recurring'],
    ColumnaCsv.nivelDespues: ['nivel despues', 'nivel', 'level'],
    ColumnaCsv.faltoAnterior: ['falto anotar la anterior', 'missed'],
    ColumnaCsv.unidadPrecio: ['unidad del precio', 'unidad', 'unit'],
  };

  static const _ordenDeBusqueda = [
    ColumnaCsv.fecha,
    ColumnaCsv.odometro,
    ColumnaCsv.litros,
    ColumnaCsv.galones,
    ColumnaCsv.precioUnitario,
    ColumnaCsv.unidadPrecio,
    ColumnaCsv.total,
    ColumnaCsv.importe,
    ColumnaCsv.llena,
    ColumnaCsv.nivelDespues,
    ColumnaCsv.faltoAnterior,
    ColumnaCsv.categoria,
    ColumnaCsv.detalle,
    ColumnaCsv.estacion,
    ColumnaCsv.recurrente,
    ColumnaCsv.nota,
  ];

  Map<ColumnaCsv, int> _columnas(ArchivoCsv archivo, ClaseImportacion clase) {
    final nombres = [for (final e in archivo.encabezados) _encabezado(e)];
    final usadas = <int>{};
    final columnas = <ColumnaCsv, int>{};
    for (final c in _ordenDeBusqueda) {
      if (!columnasDe[clase]!.contains(c)) continue;
      for (final alias in _alias[c]!) {
        final i = nombres.indexOf(alias);
        if (i >= 0 && usadas.add(i)) {
          columnas[c] = i;
          break;
        }
      }
    }
    return columnas;
  }

  @override
  ClaseImportacion? detectar(ArchivoCsv archivo) {
    bool hay(ClaseImportacion clase, ColumnaCsv c) =>
        _columnas(archivo, clase).containsKey(c);
    if (!hay(ClaseImportacion.lecturas, ColumnaCsv.fecha)) return null;
    if (hay(ClaseImportacion.tanqueadas, ColumnaCsv.litros) ||
        hay(ClaseImportacion.tanqueadas, ColumnaCsv.galones)) {
      return ClaseImportacion.tanqueadas;
    }
    if (hay(ClaseImportacion.gastos, ColumnaCsv.importe)) {
      return ClaseImportacion.gastos;
    }
    if (hay(ClaseImportacion.lecturas, ColumnaCsv.odometro)) {
      return ClaseImportacion.lecturas;
    }
    return null;
  }

  @override
  Mapeo mapear(ArchivoCsv archivo, ClaseImportacion clase) {
    final columnas = _columnas(archivo, clase);
    return Mapeo(
      clase: clase,
      columnas: columnas,
      decimales: decimalesDe(archivo, columnas.values),
      ordenFecha: ordenFechaDe(archivo, columnas[ColumnaCsv.fecha]),
    );
  }
}

/// Una fecha con el día y el mes antes del año, como `20/04/2026`.
final _fechaConAnioAlFinal = RegExp(
  r'^(\d{1,2})[-/.](\d{1,2})[-/.](\d{4})(?:[ T].*)?$',
);

/// Si en la [columna] de fechas hay alguna con el año al final, en la que
/// importa si va primero el día o el mes.
bool ordenFechaImporta(ArchivoCsv archivo, int? columna) =>
    columna != null &&
    archivo.filas.any(
      (f) => _fechaConAnioAlFinal.hasMatch(_celda(f, columna).trim()),
    );

/// El orden que muestran las fechas de [columna]. Solo cuentan las que no
/// dejan duda: en `20/04/2026` el 20 no puede ser un mes. Si empatan, primero
/// el día, como en Colombia.
OrdenFecha ordenFechaDe(ArchivoCsv archivo, int? columna) {
  if (columna == null) return OrdenFecha.diaMes;
  var diaMes = 0, mesDia = 0;
  for (final fila in archivo.filas) {
    final m = _fechaConAnioAlFinal.firstMatch(_celda(fila, columna).trim());
    if (m == null) continue;
    final a = int.parse(m[1]!), b = int.parse(m[2]!);
    if (a > 12 && b <= 12) diaMes++;
    if (b > 12 && a <= 12) mesDia++;
  }
  return mesDia > diaMes ? OrdenFecha.mesDia : OrdenFecha.diaMes;
}

/// El separador decimal que más usan las cifras de [columnas]. Solo cuentan
/// las que no dejan duda: `1,8` es coma decimal, pero `1.800` puede ser mil
/// ochocientos o uno coma ocho. Si empatan, coma, como en Colombia.
Decimales decimalesDe(ArchivoCsv archivo, Iterable<int> columnas) {
  var coma = 0, punto = 0;
  final grupos = RegExp(r'^\d{1,3}([.,]\d{3})+$');
  for (final fila in archivo.filas) {
    for (final i in columnas) {
      final s = _limpiarCifra(
        _celda(fila, i),
      ).replaceFirst(RegExp('^[+-]'), '');
      final ultimoPunto = s.lastIndexOf('.'), ultimaComa = s.lastIndexOf(',');
      if (ultimoPunto < 0 && ultimaComa < 0) continue;
      if (ultimoPunto >= 0 && ultimaComa >= 0) {
        ultimaComa > ultimoPunto ? coma++ : punto++;
      } else if (!grupos.hasMatch(s)) {
        ultimaComa >= 0 ? coma++ : punto++;
      }
    }
  }
  return punto > coma ? Decimales.punto : Decimales.coma;
}

/// Deshace `neutralizar` en un texto de una exportación propia: quita el
/// apóstrofo que se puso delante de lo que una hoja de cálculo tomaría por
/// fórmula. Cualquier otro apóstrofo se queda.
String sinNeutralizar(String texto) =>
    RegExp("^'[=+\\-@\t\r]").hasMatch(texto) ? texto.substring(1) : texto;

// ---------------------------------------------------------------------------
// Vista previa.

/// Lo que hace falta saber de la moto para validar las filas.
final class ContextoImportacion {
  const ContextoImportacion({
    required this.hoy,
    required this.linea,
    required this.tableros,
    this.tanqueadas = const [],
    this.lineas = const [],
    this.categorias = const [],
    this.capacidadMl,
    this.documentos = const [],
    this.multas = const [],
    this.perfil = perfilColombia,
  });

  final Fecha hoy;
  final List<Registro> linea;
  final List<Tablero> tableros;
  final List<RegistroTanqueada> tanqueadas;

  /// Todo el dinero ya anotado, para reconocer un pago repetido.
  final List<LineaCosto> lineas;
  final List<CategoriaGasto> categorias;
  final int? capacidadMl;

  /// Los de la moto, para reconocer uno repetido y los pagos ya vinculados.
  final List<Documento> documentos;
  final List<Multa> multas;
  final PerfilRegional perfil;
}

enum TipoProblema {
  falta,
  noEsNumero,
  fechaIlegible,
  fechaInexistente,
  valorDesconocido,
  fueraDeRango,

  /// Con esas cifras no se puede completar la tanqueada.
  sinCalcular,
}

/// Por qué una fila no se puede importar, antes de compararla con nada.
final class ProblemaDeFila {
  const ProblemaDeFila(this.tipo, {this.columna, this.texto});
  final TipoProblema tipo;
  final ColumnaCsv? columna;
  final String? texto;

  @override
  bool operator ==(Object other) =>
      other is ProblemaDeFila &&
      other.tipo == tipo &&
      other.columna == columna &&
      other.texto == texto;

  @override
  int get hashCode => Object.hash(tipo, columna, texto);

  @override
  String toString() => '${tipo.name}(${columna?.name}, $texto)';
}

/// Filas que se saltan sin ser un error.
enum MotivoOmision {
  /// Una tanqueada del historial, o el combustible de la lista de gastos.
  usaCsvTanqueadas,

  /// Un gasto del historial.
  usaCsvGastos,

  /// Mantenimientos, fallas, lavadas y aditivos: el CSV no trae sus detalles.
  noSeImporta,
}

/// Lo que se anota en la vista previa sin que vaya a la marca «por revisar».
enum NotaDeFila {
  categoriaComoOtros,

  /// El pago ya estaba en los gastos: se vincula en vez de anotarlo otra vez.
  pagoVinculado,
}

enum EstadoFila { lista, conAdvertencias, duplicada, conErrores, omitida }

/// Una fila lista para escribir, con el id que ya se le eligió.
sealed class FilaLista {
  const FilaLista(this.id);
  final String id;
  Fecha get fecha;
}

final class TanqueadaLista extends FilaLista {
  const TanqueadaLista(super.id, this.borrador, this.revision);
  final BorradorTanqueada borrador;
  final RevisionTanqueada revision;
  @override
  Fecha get fecha => borrador.fecha;
}

final class GastoListo extends FilaLista {
  const GastoListo(super.id, this.borrador, this.revision);
  final BorradorGasto borrador;
  final RevisionGasto revision;
  @override
  Fecha get fecha => borrador.fecha;
}

/// Un documento con su pago: nuevo en [pago], o ya anotado en [anotado].
final class DocumentoListo extends FilaLista {
  const DocumentoListo(super.id, this.borrador, {this.pago, this.anotado});
  final BorradorDocumento borrador;
  final PagoNuevo? pago;
  final PagoAnotado? anotado;
  @override
  Fecha get fecha => borrador.desde ?? borrador.vence!;
}

/// Una multa en su estado. Pagada lleva [pago] o [anotado].
final class MultaLista extends FilaLista {
  const MultaLista(
    super.id,
    this.borrador,
    this.estado, {
    this.pago,
    this.anotado,
  });
  final BorradorMulta borrador;
  final EstadoMulta estado;
  final PagoNuevo? pago;
  final PagoAnotado? anotado;
  @override
  Fecha get fecha => borrador.fecha;
}

final class LecturaLista extends FilaLista {
  const LecturaLista(super.id, this.fecha, this.ubicacion);
  @override
  final Fecha fecha;
  final Ubicacion ubicacion;
}

final class FilaRevisada {
  const FilaRevisada({
    required this.numero,
    required this.estado,
    this.contenido,
    this.hallazgos = const [],
    this.problemas = const [],
    this.notas = const [],
    this.omision,
    this.seImporta = false,
  });

  final int numero;
  final EstadoFila estado;
  final FilaLista? contenido;
  final List<Hallazgo> hallazgos;
  final List<ProblemaDeFila> problemas;
  final List<NotaDeFila> notas;
  final MotivoOmision? omision;
  final bool seImporta;
}

final class VistaPrevia {
  const VistaPrevia(this.filas);

  /// En el orden del archivo.
  final List<FilaRevisada> filas;

  /// En el orden en que se validaron, que es en el que hay que escribirlas.
  List<FilaLista> get aImportar => [
    for (final f in filas)
      if (f.seImporta) f.contenido!,
  ];

  int cuantas(EstadoFila e) => filas.where((f) => f.estado == e).length;
}

/// Escribe las filas en una sola transacción, todas o ninguna.
abstract interface class DestinoImportacion {
  Future<Deshacer> importar(String motoId, List<FilaLista> filas);
}

/// Convierte y valida cada fila, en el orden del archivo, contra lo que ya hay
/// en la moto y contra las filas anteriores que sí se importarían: así se ve
/// una tanqueada repetida dentro del mismo archivo.
///
/// Los posibles duplicados (L6) no se importan salvo con [conDuplicados]; si
/// se importan, quedan «por revisar», como las demás advertencias.
VistaPrevia vistaPrevia(
  ArchivoCsv archivo,
  Mapeo mapeo,
  ContextoImportacion contexto, {
  required TextosCsv textos,
  required String Function() nuevoId,
  bool conDuplicados = false,
}) {
  final sim = _Simulacion(contexto);
  return VistaPrevia([
    for (final (i, celdas) in archivo.filas.indexed)
      _revisar(
        numeroDeFila(i),
        _Celdas(celdas, mapeo, textos),
        contexto,
        sim,
        nuevoId: nuevoId,
        conDuplicados: conDuplicados,
      ),
  ]);
}

FilaRevisada _revisar(
  int numero,
  _Celdas c,
  ContextoImportacion contexto,
  _Simulacion sim, {
  required String Function() nuevoId,
  required bool conDuplicados,
}) {
  final convertida = switch (c.mapeo.clase) {
    ClaseImportacion.tanqueadas => _tanqueada(c),
    ClaseImportacion.gastos => _gasto(c, contexto.categorias),
    ClaseImportacion.lecturas => _lectura(c),
    ClaseImportacion.documentos => _documento(c, contexto.perfil),
    ClaseImportacion.multas => _multa(c),
  };
  final FilaLista contenido;
  final List<Hallazgo> hallazgos;
  final List<NotaDeFila> notas;
  switch (convertida) {
    case _Omitida(:final motivo):
      return FilaRevisada(
        numero: numero,
        estado: EstadoFila.omitida,
        omision: motivo,
      );
    case _ConProblemas(:final problemas):
      return FilaRevisada(
        numero: numero,
        estado: EstadoFila.conErrores,
        problemas: problemas,
      );
    case _Tanqueada(:final borrador):
      final r = revisarTanqueada(
        borrador,
        hoy: contexto.hoy,
        linea: sim.linea,
        tableros: contexto.tableros,
        previas: sim.tanqueadas,
        capacidadMl: contexto.capacidadMl,
      );
      if (r.valores == null) {
        return FilaRevisada(
          numero: numero,
          estado: EstadoFila.conErrores,
          problemas: const [ProblemaDeFila(TipoProblema.sinCalcular)],
        );
      }
      contenido = TanqueadaLista(nuevoId(), borrador, r);
      hallazgos = r.hallazgos;
      notas = const [];
    case _Gasto(:final borrador, notas: final n):
      final r = revisarGasto(
        borrador,
        hoy: contexto.hoy,
        linea: sim.linea,
        tableros: contexto.tableros,
      );
      // Además del registro, cualquier pago del mismo día por lo mismo: así se
      // reconoce lo que vino de la lista de gastos de Rodaje.
      final pagoRepetido = sim.pagos.any(
        (p) => p.$1 == borrador.fecha && p.$2 == borrador.importeConSigno,
      );
      final conPago = pagoRepetido && !r.hallazgos.any(_esDuplicado)
          ? [...r.hallazgos, const Hallazgo(Codigo.l6, Gravedad.advierte)]
          : r.hallazgos;
      final revision = RevisionGasto(
        faltan: r.faltan,
        ubicacion: r.ubicacion,
        hallazgos: conPago,
      );
      contenido = GastoListo(nuevoId(), borrador, revision);
      hallazgos = conPago;
      notas = n;
    case _Lectura(:final fecha, :final lecturaM):
      final u = ubicar(
        fecha: fecha,
        lecturaM: lecturaM,
        linea: sim.linea,
        tableros: contexto.tableros,
      );
      final todos = [
        ?validarFecha(fecha, hoy: contexto.hoy),
        ...u.hallazgos,
        ?validarDuplicado(
          (
            tipo: TipoRegistro.lectura.codigo,
            fecha: fecha,
            total: null,
            lecturaM: lecturaM,
          ),
          sim.linea.map(
            (r) => (
              tipo: r.tipo.codigo,
              fecha: r.fecha,
              total: null,
              lecturaM: r.lecturaM,
            ),
          ),
        ),
      ];
      contenido = LecturaLista(
        nuevoId(),
        fecha,
        Ubicacion(
          orden: u.orden,
          tableroId: u.tableroId,
          lecturaM: u.lecturaM,
          totalM: u.totalM,
          anteriorTotalM: u.anteriorTotalM,
          renumerar: u.renumerar,
          hallazgos: todos,
        ),
      );
      hallazgos = todos;
      notas = const [];
    case _Documento(:final borrador, :final pagado):
      final r = _documentoListo(borrador, pagado, contexto, sim, nuevoId());
      (contenido, hallazgos, notas) = (r.$1, r.$2, r.$3);
    case _Multa(:final borrador, :final estado, :final pagado):
      final r = _multaLista(
        borrador,
        estado,
        pagado,
        c.textos,
        contexto,
        sim,
        nuevoId(),
      );
      (contenido, hallazgos, notas) = (r.$1, r.$2, r.$3);
  }

  final estado = hallazgos.any((h) => h.bloquea)
      ? EstadoFila.conErrores
      : hallazgos.any(_esDuplicado)
      ? EstadoFila.duplicada
      : hallazgos.isNotEmpty || notas.isNotEmpty
      ? EstadoFila.conAdvertencias
      : EstadoFila.lista;
  final seImporta =
      estado == EstadoFila.lista ||
      estado == EstadoFila.conAdvertencias ||
      (estado == EstadoFila.duplicada && conDuplicados);
  if (seImporta) sim.agregar(contenido);
  return FilaRevisada(
    numero: numero,
    estado: estado,
    contenido: contenido,
    hallazgos: hallazgos,
    notas: notas,
    seImporta: seImporta,
  );
}

bool _esDuplicado(Hallazgo h) => h.codigo == Codigo.l6;

const _repetido = Hallazgo(Codigo.l6, Gravedad.advierte);

typedef _Fila = (FilaLista, List<Hallazgo>, List<NotaDeFila>);

/// Repetido si ya hay uno igual. Su pago se vincula si ya estaba en los
/// gastos: el mismo día, por lo mismo y en su categoría.
_Fila _documentoListo(
  BorradorDocumento b,
  _Pagado? pagado,
  ContextoImportacion contexto,
  _Simulacion sim,
  String id,
) {
  final hallazgos = [
    if (sim.documentos.contains(_documentoVisto(b))) _repetido,
  ];
  if (pagado == null) return (DocumentoListo(id, b), hallazgos, const []);
  final tipo = contexto.perfil.documento(b.tipo);
  final categoria = tipo?.categoria ?? categoriaDocumentoPropio;
  if (sim.lineaLibre(pagado, categoria) case final anotado?) {
    return (
      DocumentoListo(id, b, anotado: anotado),
      hallazgos,
      const [NotaDeFila.pagoVinculado],
    );
  }
  final pago = revisarPago(
    gastoDeDocumento(
      b,
      fecha: pagado.fecha,
      importe: pagado.importe,
      categoria: categoria,
      descripcion: tipo?.nombre ?? b.nombrePropio ?? b.tipo,
    ),
    hoy: contexto.hoy,
    linea: sim.linea,
    tableros: contexto.tableros,
  );
  return (
    DocumentoListo(id, b, pago: pago),
    [...hallazgos, ...pago.revision.hallazgos],
    const [],
  );
}

_Fila _multaLista(
  BorradorMulta b,
  EstadoMulta estado,
  _Pagado? pagado,
  TextosCsv textos,
  ContextoImportacion contexto,
  _Simulacion sim,
  String id,
) {
  final hallazgos = [
    if (sim.multas.any((m) => _mismaMulta(m, _multaVista(b)))) _repetido,
  ];
  if (pagado == null) return (MultaLista(id, b, estado), hallazgos, const []);
  if (sim.lineaLibre(pagado, categoriaMultas) case final anotado?) {
    return (
      MultaLista(id, b, estado, anotado: anotado),
      hallazgos,
      const [NotaDeFila.pagoVinculado],
    );
  }
  final pago = revisarPago(
    gastoDeMulta(
      fecha: pagado.fecha,
      importe: pagado.importe,
      descripcion: b.motivo ?? textos.multa,
    ),
    hoy: contexto.hoy,
    linea: sim.linea,
    tableros: contexto.tableros,
  );
  return (
    MultaLista(id, b, estado, pago: pago),
    [...hallazgos, ...pago.revision.hallazgos],
    const [],
  );
}

/// Lo que hace igual a un documento: el mismo, con las mismas fechas.
typedef _DocumentoVisto = ({String clave, Fecha? desde, Fecha? vence});

_DocumentoVisto _documentoVisto(BorradorDocumento b) => (
  clave: claveDocumento(b.tipo, b.nombrePropio),
  desde: b.desde,
  vence: b.vence,
);

typedef _MultaVista = ({
  Fecha fecha,
  String? referencia,
  String? motivo,
  int? valor,
});

_MultaVista _multaVista(BorradorMulta b) => (
  fecha: b.fecha,
  referencia: b.referencia,
  motivo: b.motivo,
  valor: b.valor,
);

/// El mismo día y el mismo número de comparendo; sin número en las dos, el
/// mismo motivo y valor.
bool _mismaMulta(_MultaVista a, _MultaVista b) =>
    a.fecha == b.fecha &&
    (a.referencia != null && b.referencia != null
        ? a.referencia == b.referencia
        : a.motivo == b.motivo && a.valor == b.valor);

/// La moto tal como quedaría con las filas que ya se aceptaron.
final class _Simulacion {
  _Simulacion(ContextoImportacion c)
    : linea = [...c.linea],
      tanqueadas = [...c.tanqueadas],
      pagos = [for (final l in c.lineas) (l.fecha, l.importe)],
      _lineas = c.lineas,
      documentos = {
        for (final d in c.documentos)
          (clave: d.clave, desde: d.desde, vence: d.vence),
      },
      multas = [
        for (final m in c.multas)
          (
            fecha: m.fecha,
            referencia: m.referencia,
            motivo: m.motivo,
            valor: m.valor,
          ),
      ],
      _usadas = {
        for (final d in c.documentos) ?d.pago?.lineaId,
        for (final m in c.multas) ?m.pago?.lineaId,
      };

  final List<Registro> linea;
  final List<RegistroTanqueada> tanqueadas;
  final List<(Fecha, int?)> pagos;
  final Set<_DocumentoVisto> documentos;
  final List<_MultaVista> multas;
  final List<LineaCosto> _lineas;

  /// Las líneas de costo que ya tiene un documento o una multa.
  final Set<String> _usadas;

  /// Un gasto ya anotado que ningún documento ni multa tiene todavía.
  PagoAnotado? lineaLibre(_Pagado p, String categoria) {
    for (final l in _lineas) {
      if (l.fecha == p.fecha &&
          l.importe == p.importe &&
          l.categoria == categoria &&
          !_usadas.contains(l.id)) {
        return (lineaId: l.id, fecha: l.fecha);
      }
    }
    return null;
  }

  void agregar(FilaLista f) {
    switch (f) {
      case TanqueadaLista(:final borrador, :final revision):
        final v = revision.valores!;
        final u = revision.ubicacion;
        _enLinea(f.id, f.fecha, TipoRegistro.tanqueada, u, v.total);
        tanqueadas.add(
          RegistroTanqueada(
            id: f.id,
            fecha: borrador.fecha,
            ml: v.ml,
            completa: borrador.completa,
            total: v.total,
            unidad: borrador.unidad,
            precioUnitario: v.precioUnitario,
            tableroId: u.tableroId,
            lecturaM: u.lecturaM,
            totalM: u.totalM,
          ),
        );
      case GastoListo(:final borrador, :final revision):
        _enLinea(
          f.id,
          f.fecha,
          borrador.detalle.tipo,
          revision.ubicacion,
          borrador.importeConSigno,
        );
      case LecturaLista(:final ubicacion):
        _enLinea(f.id, f.fecha, TipoRegistro.lectura, ubicacion, null);
      case DocumentoListo(:final borrador, :final pago, :final anotado):
        documentos.add(_documentoVisto(borrador));
        _pago(f.id, pago, anotado);
      case MultaLista(:final borrador, :final pago, :final anotado):
        multas.add(_multaVista(borrador));
        _pago(f.id, pago, anotado);
    }
  }

  void _pago(String id, PagoNuevo? pago, PagoAnotado? anotado) {
    if (anotado != null) _usadas.add(anotado.lineaId);
    if (pago == null) return;
    final b = pago.borrador;
    _enLinea(
      '$id-pago',
      b.fecha,
      b.detalle.tipo,
      pago.revision.ubicacion,
      b.importeConSigno,
    );
  }

  void _enLinea(
    String id,
    Fecha fecha,
    TipoRegistro tipo,
    Ubicacion ubicacion,
    int? importe,
  ) {
    // El mismo renumerado que hará la base al escribir.
    for (final (i, r) in linea.indexed) {
      if (ubicacion.renumerar[r.id] case final orden?) {
        linea[i] = _conOrden(r, orden);
      }
    }
    linea
      ..add(
        Registro(
          id: id,
          tipo: tipo,
          fecha: fecha,
          orden: ubicacion.orden,
          tableroId: ubicacion.tableroId,
          lecturaM: ubicacion.lecturaM,
          totalM: ubicacion.totalM,
          importe: importe,
        ),
      )
      ..sort(
        (a, b) => a.fecha != b.fecha
            ? a.fecha.compareTo(b.fecha)
            : a.orden != b.orden
            ? a.orden.compareTo(b.orden)
            : a.id.compareTo(b.id),
      );
    if (importe != null) pagos.add((fecha, importe));
  }
}

Registro _conOrden(Registro r, int orden) => Registro(
  id: r.id,
  tipo: r.tipo,
  fecha: r.fecha,
  orden: orden,
  tableroId: r.tableroId,
  lecturaM: r.lecturaM,
  totalM: r.totalM,
  titulo: r.titulo,
  detalle: r.detalle,
  nota: r.nota,
  importe: r.importe,
  porRevisar: r.porRevisar,
);

// ---------------------------------------------------------------------------
// De celdas a borradores.

sealed class _Convertida {
  const _Convertida();
}

final class _Omitida extends _Convertida {
  const _Omitida(this.motivo);
  final MotivoOmision motivo;
}

final class _ConProblemas extends _Convertida {
  const _ConProblemas(this.problemas);
  final List<ProblemaDeFila> problemas;
}

final class _Tanqueada extends _Convertida {
  const _Tanqueada(this.borrador);
  final BorradorTanqueada borrador;
}

final class _Gasto extends _Convertida {
  const _Gasto(this.borrador, this.notas);
  final BorradorGasto borrador;
  final List<NotaDeFila> notas;
}

final class _Lectura extends _Convertida {
  const _Lectura(this.fecha, this.lecturaM);
  final Fecha fecha;
  final int lecturaM;
}

/// Lo pagado según el archivo: cuándo y cuánto.
typedef _Pagado = ({Fecha fecha, int importe});

final class _Documento extends _Convertida {
  const _Documento(this.borrador, this.pagado);
  final BorradorDocumento borrador;
  final _Pagado? pagado;
}

final class _Multa extends _Convertida {
  const _Multa(this.borrador, this.estado, this.pagado);
  final BorradorMulta borrador;
  final EstadoMulta estado;
  final _Pagado? pagado;
}

/// Las celdas de una fila, leídas según el mapeo. Cada lectura que falla deja
/// su problema anotado y devuelve `null`.
final class _Celdas {
  _Celdas(this.celdas, this.mapeo, this.textos);
  final List<String> celdas;
  final Mapeo mapeo;
  final TextosCsv textos;
  final problemas = <ProblemaDeFila>[];

  bool tiene(ColumnaCsv c) => mapeo.columnas.containsKey(c);

  String crudo(ColumnaCsv c) => _celda(celdas, mapeo.columnas[c]).trim();

  void problema(TipoProblema t, ColumnaCsv c) =>
      problemas.add(ProblemaDeFila(t, columna: c, texto: crudo(c)));

  String? texto(ColumnaCsv c) {
    final s = crudo(c);
    if (s.isEmpty) return null;
    return mapeo.propio ? sinNeutralizar(s) : s;
  }

  /// La de [c]. Vacía, es un problema solo si es [obligatoria].
  Fecha? fecha([ColumnaCsv c = ColumnaCsv.fecha, bool obligatoria = true]) {
    final s = crudo(c);
    if (s.isEmpty) {
      if (obligatoria) problema(TipoProblema.falta, c);
      return null;
    }
    final m = RegExp(
      r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})(?:[ T].*)?$',
    ).firstMatch(s);
    final d = _fechaConAnioAlFinal.firstMatch(s);
    final (anio, mes, dia) = m != null
        ? (m[1]!, m[2]!, m[3]!)
        : d == null
        ? (null, null, null)
        : mapeo.ordenFecha == OrdenFecha.diaMes
        ? (d[3]!, d[2]!, d[1]!)
        : (d[3]!, d[1]!, d[2]!);
    if (anio == null) {
      problema(TipoProblema.fechaIlegible, c);
      return null;
    }
    try {
      return Fecha(int.parse(anio), int.parse(mes!), int.parse(dia!));
    } on FormatException {
      problema(TipoProblema.fechaInexistente, c);
      return null;
    }
  }

  /// Fecha e importe del pago, los dos o ninguno. Sin importe vale
  /// [siNoDice]; con [obligatorio], ninguno es un problema.
  _Pagado? pagado({bool obligatorio = false, int? siNoDice}) {
    final fecha = this.fecha(ColumnaCsv.fechaPago, false);
    final importe = positivo(ColumnaCsv.importe, 100) ?? siNoDice;
    if (fecha != null && importe != null) {
      return (fecha: fecha, importe: importe);
    }
    final vacias =
        crudo(ColumnaCsv.fechaPago).isEmpty &&
        crudo(ColumnaCsv.importe).isEmpty;
    if (obligatorio || !vacias) {
      if (crudo(ColumnaCsv.fechaPago).isEmpty) {
        problema(TipoProblema.falta, ColumnaCsv.fechaPago);
      }
      if (importe == null && crudo(ColumnaCsv.importe).isEmpty) {
        problema(TipoProblema.falta, ColumnaCsv.importe);
      }
    }
    return null;
  }

  /// Vacío es pendiente, como al anotarla.
  EstadoMulta? estadoMulta() {
    final s = _normal(crudo(ColumnaCsv.estadoMulta));
    if (s.isEmpty) return EstadoMulta.pendiente;
    for (final MapEntry(:key, :value) in textos.estadosMulta.entries) {
      if (_normal(key) == s) return value;
    }
    for (final e in EstadoMulta.values) {
      if (e.name == s) return e;
    }
    problema(TipoProblema.valorDesconocido, ColumnaCsv.estadoMulta);
    return null;
  }

  num? numero(ColumnaCsv c, {bool obligatorio = false}) {
    final s = crudo(c);
    if (s.isEmpty) {
      if (obligatorio) problema(TipoProblema.falta, c);
      return null;
    }
    final n = _cifra(s, mapeo.decimales);
    if (n == null) problema(TipoProblema.noEsNumero, c);
    return n;
  }

  /// En unidades enteras: [factor] por cada unidad de la celda.
  int? entero(ColumnaCsv c, num factor, {bool obligatorio = false}) {
    final n = numero(c, obligatorio: obligatorio);
    return n == null ? null : (n * factor).round();
  }

  int? positivo(ColumnaCsv c, num factor) {
    final n = entero(c, factor);
    if (n != null && n <= 0) {
      problema(TipoProblema.fueraDeRango, c);
      return null;
    }
    return n;
  }

  bool? siNo(ColumnaCsv c) {
    final s = _normal(crudo(c));
    if (s.isEmpty) return null;
    if ({
      _normal(textos.si),
      'si',
      's',
      'yes',
      'y',
      'true',
      '1',
      'x',
    }.contains(s)) {
      return true;
    }
    if ({_normal(textos.no), 'no', 'n', 'false', '0'}.contains(s)) {
      return false;
    }
    problema(TipoProblema.valorDesconocido, c);
    return null;
  }
}

_Convertida _tanqueada(_Celdas c) {
  final fecha = c.fecha();
  final lecturaM = c.positivo(ColumnaCsv.odometro, 1000);
  // Con litros y galones, como en la exportación propia, mandan los litros:
  // van con tres decimales y no pierden nada.
  final porLitros =
      c.tiene(ColumnaCsv.litros) && c.crudo(ColumnaCsv.litros).isNotEmpty;
  final ml = porLitros
      ? c.positivo(ColumnaCsv.litros, 1000)
      : c.positivo(ColumnaCsv.galones, mlPorGalon);
  final precio = c.positivo(ColumnaCsv.precioUnitario, 100);
  final total = c.positivo(ColumnaCsv.total, 100);
  final unidad = switch (_normal(c.crudo(ColumnaCsv.unidadPrecio))) {
    '' =>
      porLitros && !c.tiene(ColumnaCsv.galones)
          ? UnidadVolumen.litro
          : UnidadVolumen.galon,
    'gal' || 'galon' || 'galones' || 'gal_us' => UnidadVolumen.galon,
    'l' || 'lt' || 'lts' || 'litro' || 'litros' => UnidadVolumen.litro,
    _ => () {
      c.problema(TipoProblema.valorDesconocido, ColumnaCsv.unidadPrecio);
      return UnidadVolumen.galon;
    }(),
  };
  final completa = c.siNo(ColumnaCsv.llena) ?? c.mapeo.llenaSiNoDice;
  final nivel = c.entero(ColumnaCsv.nivelDespues, 1);
  if (nivel != null && (nivel < 0 || nivel > 100)) {
    c.problema(TipoProblema.fueraDeRango, ColumnaCsv.nivelDespues);
  }
  final faltaAnterior = c.siNo(ColumnaCsv.faltoAnterior) ?? false;
  if ([ml, precio, total].where((x) => x != null).length < 2 &&
      c.problemas.isEmpty) {
    c.problemas.add(const ProblemaDeFila(TipoProblema.sinCalcular));
  }
  if (c.problemas.isNotEmpty || fecha == null) {
    return _ConProblemas(c.problemas);
  }
  return _Tanqueada(
    BorradorTanqueada(
      fecha: fecha,
      completa: completa,
      lecturaM: lecturaM,
      ml: ml,
      precioUnitario: precio,
      total: total,
      unidad: unidad,
      faltaAnterior: faltaAnterior,
      nivelDespuesPct: completa ? null : nivel,
      estacion: c.texto(ColumnaCsv.estacion),
      nota: c.texto(ColumnaCsv.nota),
    ),
  );
}

_Convertida _gasto(_Celdas c, List<CategoriaGasto> categorias) {
  final nombre = c.texto(ColumnaCsv.categoria);
  final buscado = _normal(nombre ?? '');
  final categoria = categorias
      .where((k) => _normal(k.nombre) == buscado || k.codigo == buscado)
      .firstOrNull;
  if (categoria != null && categoriasReservadas.contains(categoria.codigo)) {
    return categoria.codigo == 'fuel'
        ? const _Omitida(MotivoOmision.usaCsvTanqueadas)
        : const _Omitida(MotivoOmision.noSeImporta);
  }
  final otros = categorias.where((k) => k.codigo == 'other').firstOrNull;
  final codigo = categoria?.codigo ?? otros?.codigo;
  if (codigo == null) {
    c.problema(TipoProblema.valorDesconocido, ColumnaCsv.categoria);
  }

  final fecha = c.fecha();
  final importe = c.entero(ColumnaCsv.importe, 100, obligatorio: true);
  final lecturaM = c.positivo(ColumnaCsv.odometro, 1000);
  final recurrente = c.siNo(ColumnaCsv.recurrente) ?? true;
  if (c.problemas.isNotEmpty || fecha == null || importe == null) {
    return _ConProblemas(c.problemas);
  }
  return _Gasto(
    BorradorGasto(
      fecha: fecha,
      detalle: GastoGeneral(codigo!),
      importe: importe.abs(),
      esReembolso: importe < 0,
      lecturaM: lecturaM,
      recurrente: recurrente,
      descripcion: c.texto(ColumnaCsv.detalle),
      nota: c.texto(ColumnaCsv.nota),
    ),
    [if (categoria == null) NotaDeFila.categoriaComoOtros],
  );
}

_Convertida _lectura(_Celdas c) {
  if (c.tiene(ColumnaCsv.tipo)) {
    final tipo = c.textos.tipos.entries
        .where((e) => _normal(e.key) == _normal(c.crudo(ColumnaCsv.tipo)))
        .firstOrNull
        ?.value;
    switch (tipo) {
      case TipoRegistro.lectura:
        break;
      case TipoRegistro.tanqueada:
        return const _Omitida(MotivoOmision.usaCsvTanqueadas);
      case TipoRegistro.gasto:
        return const _Omitida(MotivoOmision.usaCsvGastos);
      case _:
        return const _Omitida(MotivoOmision.noSeImporta);
    }
  }
  final fecha = c.fecha();
  final lecturaM = c.entero(ColumnaCsv.odometro, 1000, obligatorio: true);
  if (lecturaM != null && lecturaM < 0) {
    c.problema(TipoProblema.fueraDeRango, ColumnaCsv.odometro);
  }
  if (c.problemas.isNotEmpty || fecha == null || lecturaM == null) {
    return _ConProblemas(c.problemas);
  }
  return _Lectura(fecha, lecturaM);
}

_Convertida _documento(_Celdas c, PerfilRegional perfil) {
  final nombre = c.texto(ColumnaCsv.documento);
  if (nombre == null) c.problema(TipoProblema.falta, ColumnaCsv.documento);
  final buscado = _normal(nombre ?? '');
  final tipo = perfil.documentos
      .where(
        (d) =>
            _normal(d.nombre) == buscado ||
            _normal(d.nombreLargo) == buscado ||
            d.codigo == buscado,
      )
      .firstOrNull;
  final b = BorradorDocumento(
    tipo: tipo?.codigo ?? codigoDocumentoPropio,
    nombrePropio: tipo == null ? nombre : null,
    desde: c.fecha(ColumnaCsv.desde, false),
    vence: c.fecha(ColumnaCsv.vence, false),
    entidad: c.texto(ColumnaCsv.entidad),
    referencia: c.texto(ColumnaCsv.numero),
    nota: c.texto(ColumnaCsv.nota),
  );
  final pagado = c.pagado();
  if (c.problemas.isEmpty) {
    for (final f in revisarDocumento(b)) {
      switch (f) {
        case FaltaEnDocumento.nombre:
          c.problema(TipoProblema.falta, ColumnaCsv.documento);
        case FaltaEnDocumento.fecha:
          c.problema(TipoProblema.falta, ColumnaCsv.vence);
        case FaltaEnDocumento.venceAntes:
          c.problema(TipoProblema.fueraDeRango, ColumnaCsv.vence);
      }
    }
  }
  if (c.problemas.isNotEmpty) return _ConProblemas(c.problemas);
  return _Documento(b, pagado);
}

_Convertida _multa(_Celdas c) {
  final fecha = c.fecha();
  final valor = c.positivo(ColumnaCsv.valor, 100);
  final estado = c.estadoMulta();
  final pagado = estado == EstadoMulta.pagada
      ? c.pagado(obligatorio: true, siNoDice: valor)
      : null;
  if (fecha != null && pagado != null && pagado.fecha < fecha) {
    c.problema(TipoProblema.fueraDeRango, ColumnaCsv.fechaPago);
  }
  if (c.problemas.isNotEmpty || fecha == null || estado == null) {
    return _ConProblemas(c.problemas);
  }
  return _Multa(
    BorradorMulta(
      fecha: fecha,
      motivo: c.texto(ColumnaCsv.motivo),
      referencia: c.texto(ColumnaCsv.numero),
      valor: valor,
      nota: c.texto(ColumnaCsv.nota),
    ),
    estado,
    pagado,
  );
}

// ---------------------------------------------------------------------------
// Celdas.

String _celda(List<String> fila, int? i) =>
    i == null || i >= fila.length ? '' : fila[i];

/// Sin espacios, signo de pesos ni `COP`.
String _limpiarCifra(String s) => s
    .replaceAll(RegExp(r'[\s\u00A0\u202F$]'), '')
    .replaceAll(RegExp('cop', caseSensitive: false), '');

/// La cifra de [texto], o `null` si no lo es. El separador que no es el decimal
/// solo vale agrupando miles: con coma decimal, `1.8` no es un número, para no
/// leerlo como dieciocho.
num? _cifra(String texto, Decimales d) {
  final s = _limpiarCifra(texto);
  final (decimal, miles) = d == Decimales.coma ? (',', '.') : ('.', ',');
  final m = RegExp(
    '^([+-]?)(\\d+|\\d{1,3}(?:\\$miles\\d{3})+)(?:\\$decimal(\\d+))?\$',
  ).firstMatch(s);
  if (m == null) return null;
  return num.tryParse(
    '${m[1]}${m[2]!.replaceAll(miles, '')}${m[3] == null ? '' : '.${m[3]}'}',
  );
}

/// En minúsculas, sin tildes y con un solo espacio.
String _normal(String s) {
  const con = 'áéíóúüñàèìòù', sin = 'aeiouunaeiou';
  final b = StringBuffer();
  for (final c in s.trim().toLowerCase().split('')) {
    final i = con.indexOf(c);
    b.write(i < 0 ? c : sin[i]);
  }
  return b.toString().replaceAll(RegExp(r'\s+'), ' ');
}

/// Para comparar encabezados: sin unidades entre paréntesis ni puntuación.
String _encabezado(String s) => _normal(s)
    .replaceAll(RegExp(r'\([^)]*\)'), ' ')
    .replaceAll(RegExp(r'[^a-z0-9/ ]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
