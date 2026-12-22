import 'dart:typed_data';

import 'package:motor/motor.dart';

import '../../documents/domain/documentos.dart';
import '../../garage/domain/moto.dart';
import '../../maintenance/domain/falla.dart';
import '../../maintenance/domain/intervencion.dart' show Procedimiento;
import '../../planner/domain/agenda.dart';
import '../../timeline/domain/registro.dart';
import 'anuncios.dart';
import 'valoracion.dart';

/// En el orden en que salen en el PDF.
enum SeccionInforme {
  general,
  mantenimiento,
  financiero,
  pendientes,
  documentos,
  valoracion,
  fotos,
}

/// Como en el diseño: lo financiero y las fotos se eligen a propósito. Los
/// documentos y multas también: son declarados por el propietario.
const seccionesPorDefecto = {
  SeccionInforme.general,
  SeccionInforme.mantenimiento,
  SeccionInforme.pendientes,
  SeccionInforme.valoracion,
};

/// Lo que el usuario decide compartir.
final class SeleccionInforme {
  const SeleccionInforme({
    this.secciones = seccionesPorDefecto,
    this.fotos = const {},
    this.conNotas = false,
  });

  final Set<SeccionInforme> secciones;

  /// Huellas de las fotos elegidas.
  final Set<String> fotos;

  /// Las notas de los mantenimientos. Son privadas: apagadas por defecto.
  final bool conNotas;

  SeleccionInforme con({
    Set<SeccionInforme>? secciones,
    Set<String>? fotos,
    bool? conNotas,
  }) => SeleccionInforme(
    secciones: secciones ?? this.secciones,
    fotos: fotos ?? this.fotos,
    conNotas: conNotas ?? this.conNotas,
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
    this.financiero,
    this.pendientes,
    this.documentos,
    this.valoracion,
    this.fotos,
  });

  final Fecha generado;

  /// Las que el usuario dejó fuera. El PDF las nombra.
  final List<SeccionInforme> omitidas;
  final bool conNotas;

  final GeneralInforme? general;
  final List<FilaMantenimiento>? mantenimiento;
  final List<AnioFinanciero>? financiero;
  final PendientesInforme? pendientes;
  final DocumentosInforme? documentos;
  final ValoracionInforme? valoracion;
  final List<FotoInforme>? fotos;
}

final class GeneralInforme {
  const GeneralInforme({
    required this.marca,
    required this.modelo,
    required this.registros,
    required this.mantenimientos,
    required this.tableros,
    this.anio,
    this.cilindrajeCc,
    this.transmision,
    this.alimentacion,
    this.distanciaM,
    this.lecturaM,
    this.desde,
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

  /// Desde cuándo hay registros.
  final Fecha? desde;
  final int registros;
  final int mantenimientos;
  final int tableros;
}

final class FilaMantenimiento {
  const FilaMantenimiento({
    required this.fecha,
    this.distanciaM,
    this.titulo,
    this.trabajos,
    this.nota,
  });

  final Fecha fecha;
  final int? distanciaM;
  final String? titulo;
  final String? trabajos;

  /// Solo si el usuario la incluyó.
  final String? nota;
}

/// Lo pagado cada año, por grupo, en la fecha de pago.
final class AnioFinanciero {
  const AnioFinanciero(this.anio, this.porGrupo);
  final int anio;
  final Map<GrupoCosto, int> porGrupo;
  int get total => porGrupo.values.fold(0, (s, x) => s + x);
}

final class PendientesInforme {
  const PendientesInforme(this.fallas, this.planes);
  final List<FallaInforme> fallas;
  final List<PlanVencido> planes;
  bool get vacio => fallas.isEmpty && planes.isEmpty;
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

/// El valor comercial y, en otro bloque, lo invertido.
final class ValoracionInforme {
  const ValoracionInforme({
    required this.vigentes,
    required this.faltan,
    required this.ajustes,
    required this.invertido,
    this.rango,
    this.bajaConfianza = false,
    this.odometroM,
    this.desde,
    this.hasta,
  });

  /// `null` con menos de [minimoComparables] anuncios vigentes.
  final RangoVenta? rango;
  final bool bajaConfianza;
  final int vigentes;
  final int faltan;
  final List<Ajuste> ajustes;

  /// Los km con que se compararon los anuncios, si se ajustó por km.
  final int? odometroM;

  /// Fechas del anuncio vigente más antiguo y del más reciente.
  final Fecha? desde;
  final Fecha? hasta;

  /// Todo lo pagado, por grupo. El precio de compra no sale.
  final Map<GrupoCosto, int> invertido;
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
  // Pedir fotos sin elegir ninguna es no incluirlas.
  bool incluye(SeccionInforme s) =>
      seleccion.secciones.contains(s) &&
      (s != SeccionInforme.fotos || elegidas.isNotEmpty) &&
      (s != SeccionInforme.documentos || legal != null);
  final mantenimientos = [
    for (final r in linea.reversed)
      if (r.tipo == TipoRegistro.mantenimiento) r,
  ];
  final conDistancia = [for (final r in linea) ?r.totalM];
  final lecturas = [for (final r in linea) ?r.lecturaM];
  final invertido = <GrupoCosto, int>{};
  final porAnio = <int, Map<GrupoCosto, int>>{};
  for (final l in lineas) {
    invertido.update(l.grupo, (x) => x + l.importe, ifAbsent: () => l.importe);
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

  return InformeVenta(
    generado: hoy,
    conNotas: seleccion.conNotas,
    omitidas: [
      for (final s in SeccionInforme.values)
        if (!incluye(s)) s,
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
            distanciaM: conDistancia.lastOrNull,
            lecturaM: lecturas.lastOrNull,
            desde: linea.firstOrNull?.fecha,
            registros: linea.length,
            mantenimientos: mantenimientos.length,
            tableros: tableros.length,
          ),
    mantenimiento: !incluye(SeccionInforme.mantenimiento)
        ? null
        : [
            for (final r in mantenimientos)
              FilaMantenimiento(
                fecha: r.fecha,
                distanciaM: r.totalM,
                titulo: r.titulo,
                trabajos: r.detalle,
                nota: seleccion.conNotas ? r.nota : null,
              ),
          ],
    financiero: !incluye(SeccionInforme.financiero)
        ? null
        : [
            for (final anio in porAnio.keys.toList()..sort())
              AnioFinanciero(anio, porAnio[anio]!),
          ],
    pendientes: !incluye(SeccionInforme.pendientes)
        ? null
        : PendientesInforme(
            [
              for (final f in fallas)
                if (f.pendiente)
                  FallaInforme(
                    fecha: f.fecha,
                    sintoma: f.sintoma,
                    gravedad: f.gravedad,
                    parte: f.parte,
                  ),
            ],
            [
              for (final p in agenda?.planes ?? const <PlanEnAgenda>[])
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
            rango: valoracion.rango.valor,
            bajaConfianza: valoracion.rango.calidad == Calidad.baja,
            vigentes: valoracion.vigentes,
            faltan: valoracion.faltan,
            ajustes: ajustes,
            odometroM: valoracion.rango.valor?.ajustadoPorKm ?? false
                ? valoracion.odometroM
                : null,
            desde: vigentes.firstOrNull,
            hasta: vigentes.lastOrNull,
            invertido: invertido,
          ),
    fotos: !incluye(SeccionInforme.fotos)
        ? null
        : [
            for (final f in elegidas)
              FotoInforme(
                fecha: f.fecha,
                tipo: f.tipo,
                esFactura: f.esFactura,
                bytes: bytes[f.sha256],
              ),
          ],
  );
}
