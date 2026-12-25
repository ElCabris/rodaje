import 'dart:typed_data';

import 'package:motor/motor.dart';

import '../../documents/domain/documentos.dart';
import '../../fuel/domain/consumo_de_moto.dart';
import '../../fuel/domain/tanqueada.dart';
import '../../garage/domain/moto.dart';
import '../../maintenance/domain/falla.dart';
import '../../maintenance/domain/intervencion.dart'
    show Lado, Procedimiento, TipoIntervencion, UnidadRepuesto;
import '../../planner/domain/agenda.dart';
import '../../timeline/domain/registro.dart';
import 'anuncios.dart';
import 'valoracion.dart';

/// En el orden en que salen en el PDF.
enum SeccionInforme {
  general,
  mantenimiento,
  consumo,
  financiero,
  pendientes,
  documentos,
  valoracion,
  fotos,
}

/// Lo que toca a la moto y a su estado. El consumo, el dinero, los documentos,
/// la valoración y las fotos se eligen a propósito.
const seccionesPorDefecto = {
  SeccionInforme.general,
  SeccionInforme.mantenimiento,
  SeccionInforme.pendientes,
};

/// Lo que el usuario decide compartir.
final class SeleccionInforme {
  const SeleccionInforme({
    this.secciones = seccionesPorDefecto,
    this.fotos = const {},
    this.facturas = const {},
    this.conNotas = false,
    this.conTanqueadas = false,
  });

  final Set<SeccionInforme> secciones;

  /// Huellas de las fotos elegidas.
  final Set<String> fotos;

  /// De ellas, las que son facturas: van a todo el ancho para poder leerlas.
  final Set<String> facturas;

  /// Las notas de los mantenimientos. Son privadas: apagadas por defecto.
  final bool conNotas;

  /// La tabla de tanqueadas. Solo cuenta dentro del consumo.
  final bool conTanqueadas;

  SeleccionInforme con({
    Set<SeccionInforme>? secciones,
    Set<String>? fotos,
    Set<String>? facturas,
    bool? conNotas,
    bool? conTanqueadas,
  }) => SeleccionInforme(
    secciones: secciones ?? this.secciones,
    fotos: fotos ?? this.fotos,
    facturas: facturas ?? this.facturas,
    conNotas: conNotas ?? this.conNotas,
    conTanqueadas: conTanqueadas ?? this.conTanqueadas,
  );

  SeleccionInforme alternar(SeccionInforme s) => con(
    secciones: secciones.contains(s)
        ? ({...secciones}..remove(s))
        : {...secciones, s},
  );
}

/// Una foto guardada de la moto, para elegir cuáles van en el informe.
final class FotoDeMoto {
  const FotoDeMoto({
    required this.sha256,
    required this.mime,
    required this.fecha,
    required this.tipo,
    this.esFactura = false,
  });

  final String sha256;
  final String mime;
  final Fecha fecha;
  final TipoRegistro tipo;
  final bool esFactura;
}

abstract interface class FotosDeMoto {
  /// Las de los registros vigentes, de la más reciente a la más antigua. Una
  /// foto usada en dos registros sale una vez.
  Stream<List<FotoDeMoto>> observar(String motoId);

  /// Ya sin datos de ubicación ni de la cámara: se limpiaron al guardarlas.
  Future<Uint8List?> leer(String sha256);
}

/// Un repuesto sin lo que costó: el dinero solo sale en lo financiero.
final class RepuestoInforme {
  const RepuestoInforme(
    this.nombre, {
    this.lado,
    this.marca,
    this.referencia,
    this.cantidad = 1,
    this.unidad = UnidadRepuesto.unidad,
  });

  final String nombre;
  final Lado? lado;
  final String? marca;
  final String? referencia;
  final double cantidad;
  final UnidadRepuesto unidad;
}

/// Lo que se hizo en un mantenimiento, cada cosa en su campo.
final class DetalleMantenimiento {
  const DetalleMantenimiento({
    required this.tipo,
    this.trabajos = const [],
    this.repuestos = const [],
    this.descripcion,
    this.conObservaciones = false,
  });

  final TipoIntervencion tipo;
  final List<Procedimiento> trabajos;
  final List<RepuestoInforme> repuestos;

  /// Texto libre: se comparte tal como se escribió.
  final String? descripcion;

  /// Si algún trabajo tiene un hallazgo anotado. El texto no se lee.
  final bool conObservaciones;
}

abstract interface class MantenimientosDeMoto {
  /// Los mantenimientos vigentes de la moto, por el id de su registro.
  Stream<Map<String, DetalleMantenimiento>> observar(String motoId);
}

// ─────────────── El modelo que recibe el generador ───────────────
//
// Solo tiene sitio para lo que se puede compartir. Placa, VIN, estaciones,
// talleres, mecánicos y direcciones no tienen campo: no se pueden colar.

final class InformeVenta {
  const InformeVenta({
    required this.generado,
    required this.omitidas,
    required this.conNotas,
    this.general,
    this.mantenimiento,
    this.consumo,
    this.financiero,
    this.pendientes,
    this.documentos,
    this.valoracion,
    this.fotos,
  });

  final Fecha generado;

  /// Las que el usuario dejó fuera. El PDF las nombra. La valoración no entra
  /// aquí: si falta, el PDF solo dice que no la incluye.
  final List<SeccionInforme> omitidas;
  final bool conNotas;

  final GeneralInforme? general;
  final MantenimientosInforme? mantenimiento;
  final ConsumoInforme? consumo;
  final FinancieroInforme? financiero;
  final PendientesInforme? pendientes;
  final DocumentosInforme? documentos;
  final ValoracionInforme? valoracion;

  /// Vacía si la moto no tiene ninguna; `null` si se omitieron.
  final List<FotoInforme>? fotos;

  /// Si lleva algo que el propietario redactó, y que por eso puede nombrar un
  /// taller o a una persona.
  bool get conTextoLibre =>
      (pendientes?.fallas.isNotEmpty ?? false) ||
      (mantenimiento?.filas.any(
            (f) => f.descripcion != null || f.nota != null,
          ) ??
          false);
}

final class GeneralInforme {
  const GeneralInforme({
    required this.marca,
    required this.modelo,
    required this.registros,
    required this.tableros,
    this.anio,
    this.cilindrajeCc,
    this.transmision,
    this.alimentacion,
    this.distanciaM,
    this.lecturaM,
    this.leidoEl,
    this.inicioM,
    this.desde,
    this.hasta,
  });

  final String marca;
  final String modelo;
  final int? anio;
  final int? cilindrajeCc;
  final Transmision? transmision;
  final Alimentacion? alimentacion;

  /// Distancia real acumulada, contando los tableros anteriores.
  final int? distanciaM;

  /// Lo que marca el tablero que tiene ahora.
  final int? lecturaM;

  /// De cuándo es [distanciaM].
  final Fecha? leidoEl;

  /// La distancia con que empezó el historial. `null` si el primer día no se
  /// anotó el odómetro.
  final int? inicioM;

  /// Las fechas del primer registro y del último.
  final Fecha? desde;
  final Fecha? hasta;
  final int registros;
  final int tableros;
}

final class MantenimientosInforme {
  const MantenimientosInforme(this.filas, {this.hayObservaciones = false});

  /// Del más reciente al más antiguo.
  final List<FilaMantenimiento> filas;

  /// El propietario anotó hallazgos. El PDF lo dice sin mostrarlos.
  final bool hayObservaciones;
}

final class FilaMantenimiento {
  const FilaMantenimiento({
    required this.fecha,
    this.distanciaM,
    this.tipo,
    this.trabajos = const [],
    this.repuestos = const [],
    this.descripcion,
    this.nota,
  });

  final Fecha fecha;
  final int? distanciaM;
  final TipoIntervencion? tipo;
  final List<Procedimiento> trabajos;
  final List<RepuestoInforme> repuestos;
  final String? descripcion;

  /// Solo si el usuario la incluyó.
  final String? nota;
}

/// Sin estación, precio ni nota: no tienen campo.
typedef TanqueadaInforme = ({Fecha fecha, int? distanciaM, int ml, bool llena});

/// Con más de esto entre la última medición y la última lectura del odómetro,
/// o la fecha del informe, el consumo ya no describe a la moto de hoy.
const diasConsumoAntiguo = 90;
const distanciaConsumoAntiguoM = 1000000;

final class ConsumoInforme {
  const ConsumoInforme({
    required this.hayTanqueadas,
    this.promedio,
    this.desde,
    this.hasta,
    this.antiguo,
    this.autonomia,
    this.tanqueadas,
  });

  final bool hayTanqueadas;

  /// Con su muestra y su calidad. `null` si la muestra no alcanza.
  final Resultado<Rendimiento>? promedio;

  /// Desde el llenado que abre el primer tanque válido hasta el que cierra el
  /// último.
  final Fecha? desde;
  final Fecha? hasta;

  /// `null` si la última medición es reciente.
  final ConsumoAntiguo? antiguo;
  final Autonomia? autonomia;

  /// De la más reciente a la más antigua. `null` si no se pidió la tabla.
  final List<TanqueadaInforme>? tanqueadas;
}

/// Dónde quedó la última medición, cuando la moto o el tiempo ya siguieron.
final class ConsumoAntiguo {
  const ConsumoAntiguo({
    required this.hasta,
    required this.distanciaM,
    this.diasAlInforme,
  });

  final Fecha hasta;
  final int distanciaM;

  /// Los días hasta la fecha del informe, si son muchos.
  final int? diasAlInforme;
}

final class FinancieroInforme {
  const FinancieroInforme(this.anios, {required this.desde});
  final List<AnioFinanciero> anios;

  /// El primer día del historial: antes no se anotó nada.
  final Fecha desde;

  /// Todo lo pagado, por grupo. El precio de compra no sale.
  Map<GrupoCosto, int> get invertido {
    final total = <GrupoCosto, int>{};
    for (final a in anios) {
      a.porGrupo.forEach(
        (g, x) => total.update(g, (y) => y + x, ifAbsent: () => x),
      );
    }
    return total;
  }
}

/// Lo pagado cada año, por grupo, en la fecha de pago.
final class AnioFinanciero {
  const AnioFinanciero(this.anio, this.porGrupo);
  final int anio;

  /// Sin los grupos en los que ese año no se anotó ningún gasto.
  final Map<GrupoCosto, int> porGrupo;
  int get total => porGrupo.values.fold(0, (s, x) => s + x);
}

final class PendientesInforme {
  const PendientesInforme({
    this.fallas = const [],
    this.vencidos = const [],
    this.planes = 0,
    this.planesSinBase = 0,
  });

  /// Las que siguen sin arreglar.
  final List<FallaInforme> fallas;
  final List<PlanVencido> vencidos;

  /// Cuántos planes de mantenimiento tiene la moto.
  final int planes;

  /// De ellos, los que no tienen con qué saber si vencieron.
  final int planesSinBase;
}

/// Lo que declara el propietario de sus documentos y multas. Sin números de
/// póliza, de certificado ni de comparendo, sin entidades ni valores.
final class DocumentosInforme {
  const DocumentosInforme({
    required this.documentos,
    required this.multasPendientes,
  });

  final List<({String nombre, EstadoVigencia estado, Fecha? vence})> documentos;
  final int multasPendientes;
}

final class FallaInforme {
  const FallaInforme({
    required this.fecha,
    required this.sintoma,
    required this.gravedad,
    this.parte,
  });

  final Fecha fecha;
  final String sintoma;
  final GravedadFalla gravedad;
  final ParteDeMoto? parte;
}

final class PlanVencido {
  const PlanVencido(this.procedimiento, {this.pasadoM, this.pasadoDias});
  final Procedimiento procedimiento;

  /// Cuánto se pasó; `null` si no se mide así.
  final int? pasadoM;
  final int? pasadoDias;
}

/// El valor comercial. Solo existe si hay un rango que mostrar.
final class ValoracionInforme {
  const ValoracionInforme({
    required this.rango,
    required this.vigentes,
    required this.ajustes,
    this.bajaConfianza = false,
    this.odometroM,
    this.desde,
    this.hasta,
  });

  final RangoVenta rango;
  final bool bajaConfianza;
  final int vigentes;
  final List<Ajuste> ajustes;

  /// Los km con que se compararon los anuncios, si se ajustó por km.
  final int? odometroM;

  /// Fechas del anuncio vigente más antiguo y del más reciente.
  final Fecha? desde;
  final Fecha? hasta;
}

final class FotoInforme {
  const FotoInforme({
    required this.fecha,
    required this.tipo,
    this.bytes,
    this.esFactura = false,
  });

  final Fecha fecha;
  final TipoRegistro tipo;

  /// `null` si el archivo ya no se pudo leer.
  final Uint8List? bytes;
  final bool esFactura;
}

/// Todo lo que el informe puede usar de una moto, todavía con lo privado.
final class DatosInforme {
  const DatosInforme({
    required this.moto,
    required this.linea,
    required this.tableros,
    required this.fallas,
    required this.agenda,
    required this.lineas,
    required this.valoracion,
    required this.anuncios,
    required this.ajustes,
    required this.fotos,
    required this.mantenimientos,
    required this.consumo,
    required this.tanqueadas,
    this.legal,
  });

  final Moto moto;
  final List<Registro> linea;
  final List<Tablero> tableros;
  final List<Falla> fallas;
  final Agenda? agenda;
  final List<LineaCosto> lineas;
  final Valoracion valoracion;
  final List<Anuncio> anuncios;
  final List<Ajuste> ajustes;
  final List<FotoDeMoto> fotos;

  /// Lo que se hizo en cada mantenimiento de [linea], por su id.
  final Map<String, DetalleMantenimiento> mantenimientos;
  final ConsumoDeMoto consumo;
  final List<RegistroTanqueada> tanqueadas;

  /// Documentos y multas, con lo privado: el informe solo toma el estado.
  final SituacionLegal? legal;

  /// Las fotos elegidas que siguen existiendo, en el orden de [fotos].
  List<FotoDeMoto> elegidas(SeleccionInforme s) => [
    for (final f in fotos)
      if (s.fotos.contains(f.sha256)) f,
  ];
}

/// Arma el informe con lo elegido y nada más. Lo privado se descarta aquí,
/// antes de llegar al generador: no se tapa nada en el PDF.
///
/// [bytes] tiene el contenido de las fotos elegidas, por huella.
InformeVenta armarInforme(
  DatosInforme d,
  SeleccionInforme seleccion, {
  required Fecha hoy,
  Map<String, Uint8List> bytes = const {},
}) {
  final DatosInforme(:moto, :linea, :tableros, :fallas, :agenda) = d;
  final DatosInforme(:lineas, :valoracion, :anuncios, :ajustes, :legal) = d;
  final elegidas = d.elegidas(seleccion);
  final rango = valoracion.rango.valor;
  bool incluye(SeccionInforme s) => switch (s) {
    // Sin ninguna foto no hay qué omitir. Pedirlas sin elegir es omitirlas.
    SeccionInforme.fotos =>
      d.fotos.isEmpty ||
          (seleccion.secciones.contains(s) && elegidas.isNotEmpty),
    SeccionInforme.documentos =>
      seleccion.secciones.contains(s) && legal != null,
    SeccionInforme.valoracion =>
      seleccion.secciones.contains(s) && rango != null,
    _ => seleccion.secciones.contains(s),
  };
  final conNotas = seleccion.conNotas && incluye(SeccionInforme.mantenimiento);
  final conDistancia = [
    for (final r in linea)
      if (r.totalM != null) r,
  ];
  final desde = linea.firstOrNull?.fecha;
  final lecturas = [for (final r in linea) ?r.lecturaM];
  final porAnio = <int, Map<GrupoCosto, int>>{};
  for (final l in lineas) {
    (porAnio[l.fecha.anio] ??= {}).update(
      l.grupo,
      (x) => x + l.importe,
      ifAbsent: () => l.importe,
    );
  }
  final vigentes = [
    for (final a in anuncios)
      if (valoracion.rango.registros.contains(a.id)) a.vistoEl,
  ]..sort();
  final planes = agenda?.planes ?? const <PlanEnAgenda>[];

  return InformeVenta(
    generado: hoy,
    conNotas: conNotas,
    omitidas: [
      for (final s in SeccionInforme.values)
        if (s != SeccionInforme.valoracion && !incluye(s)) s,
    ],
    general: !incluye(SeccionInforme.general)
        ? null
        : GeneralInforme(
            marca: moto.marca,
            modelo: moto.modelo,
            anio: moto.anio,
            cilindrajeCc: moto.cilindrajeCc,
            transmision: moto.transmision,
            alimentacion: moto.alimentacion,
            distanciaM: conDistancia.lastOrNull?.totalM,
            lecturaM: lecturas.lastOrNull,
            leidoEl: conDistancia.lastOrNull?.fecha,
            inicioM: switch (conDistancia.firstOrNull) {
              final r? when r.fecha == desde => r.totalM,
              _ => null,
            },
            desde: desde,
            hasta: linea.lastOrNull?.fecha,
            registros: linea.length,
            tableros: tableros.length,
          ),
    mantenimiento: !incluye(SeccionInforme.mantenimiento)
        ? null
        : _mantenimiento(linea, d.mantenimientos, conNotas: conNotas),
    consumo: !incluye(SeccionInforme.consumo)
        ? null
        : _consumo(
            d.consumo,
            d.tanqueadas,
            conTabla: seleccion.conTanqueadas,
            ultimaLectura: conDistancia.lastOrNull,
            hoy: hoy,
          ),
    financiero: !incluye(SeccionInforme.financiero)
        ? null
        : FinancieroInforme([
            for (final anio in porAnio.keys.toList()..sort())
              AnioFinanciero(anio, porAnio[anio]!),
          ], desde: desde ?? hoy),
    pendientes: !incluye(SeccionInforme.pendientes)
        ? null
        : PendientesInforme(
            planes: planes.length,
            planesSinBase: planes
                .where((p) => p.situacion.estado == EstadoPlan.sinBase)
                .length,
            fallas: [
              for (final f in fallas)
                if (f.pendiente)
                  FallaInforme(
                    fecha: f.fecha,
                    sintoma: f.sintoma,
                    gravedad: f.gravedad,
                    parte: f.parte,
                  ),
            ],
            vencidos: [
              for (final p in planes)
                if (p.situacion.estado == EstadoPlan.vencido)
                  PlanVencido(
                    p.plan.procedimiento,
                    pasadoM: switch (p.situacion.restanteM) {
                      final m? when m < 0 => -m,
                      _ => null,
                    },
                    pasadoDias: switch (p.situacion.restanteDias) {
                      final d? when d < 0 => -d,
                      _ => null,
                    },
                  ),
            ],
          ),
    documentos: !incluye(SeccionInforme.documentos)
        ? null
        : DocumentosInforme(
            documentos: [
              for (final (tipo, v) in legal!.obligatorios)
                (nombre: tipo.nombre, estado: v.estado, vence: v.vence),
              for (final p in legal.propios)
                (
                  nombre: p.nombre,
                  estado: p.vigencia.estado,
                  vence: p.vigencia.vence,
                ),
            ],
            multasPendientes: legal.multas.pendientes,
          ),
    valoracion: !incluye(SeccionInforme.valoracion)
        ? null
        : ValoracionInforme(
            rango: rango!,
            bajaConfianza: valoracion.rango.calidad == Calidad.baja,
            vigentes: valoracion.vigentes,
            ajustes: ajustes,
            odometroM: rango.ajustadoPorKm ? valoracion.odometroM : null,
            desde: vigentes.firstOrNull,
            hasta: vigentes.lastOrNull,
          ),
    fotos: !incluye(SeccionInforme.fotos)
        ? null
        : [
            for (final f in elegidas)
              FotoInforme(
                fecha: f.fecha,
                tipo: f.tipo,
                esFactura: f.esFactura || seleccion.facturas.contains(f.sha256),
                bytes: bytes[f.sha256],
              ),
          ],
  );
}

MantenimientosInforme _mantenimiento(
  List<Registro> linea,
  Map<String, DetalleMantenimiento> detalles, {
  required bool conNotas,
}) {
  final registros = [
    for (final r in linea.reversed)
      if (r.tipo == TipoRegistro.mantenimiento) (r, detalles[r.id]),
  ];
  return MantenimientosInforme([
    for (final (r, m) in registros)
      FilaMantenimiento(
        fecha: r.fecha,
        distanciaM: r.totalM,
        tipo: m?.tipo,
        trabajos: m?.trabajos ?? const [],
        repuestos: m?.repuestos ?? const [],
        descripcion: m?.descripcion,
        nota: conNotas ? r.nota : null,
      ),
  ], hayObservaciones: registros.any((x) => x.$2?.conObservaciones ?? false));
}

/// Las cifras son las de la pantalla de consumo: aquí no se calcula ninguna.
ConsumoInforme _consumo(
  ConsumoDeMoto c,
  List<RegistroTanqueada> tanqueadas, {
  required bool conTabla,
  required Registro? ultimaLectura,
  required Fecha hoy,
}) {
  final porId = {for (final x in tanqueadas) x.id: x};
  final validos = c.ventanas.where((v) => v.esDefinitiva);
  final cierre = porId[validos.lastOrNull?.id];
  return ConsumoInforme(
    hayTanqueadas: tanqueadas.isNotEmpty,
    promedio: c.promedio.hayCifra ? c.promedio : null,
    desde: porId[validos.firstOrNull?.desdeId]?.fecha,
    hasta: cierre?.fecha,
    antiguo: _antiguo(cierre, ultimaLectura, hoy),
    autonomia: c.autonomia?.valor,
    tanqueadas: !conTabla
        ? null
        : [
            for (final x in tanqueadas.reversed)
              (
                fecha: x.fecha,
                distanciaM: x.totalM,
                ml: x.ml,
                llena: x.completa,
              ),
          ],
  );
}

ConsumoAntiguo? _antiguo(
  RegistroTanqueada? cierre,
  Registro? ultimaLectura,
  Fecha hoy,
) {
  final medidoM = cierre?.totalM;
  if (cierre == null || medidoM == null) return null;
  final alInforme = cierre.fecha.diasHasta(hoy);
  final informeTarde = alInforme > diasConsumoAntiguo;
  final motoSiguio =
      ultimaLectura != null &&
      (cierre.fecha.diasHasta(ultimaLectura.fecha) > diasConsumoAntiguo ||
          ultimaLectura.totalM! - medidoM > distanciaConsumoAntiguoM);
  if (!informeTarde && !motoSiguio) return null;
  return ConsumoAntiguo(
    hasta: cierre.fecha,
    distanciaM: medidoM,
    diasAlInforme: informeTarde ? alInforme : null,
  );
}
