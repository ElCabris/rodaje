import 'package:motor/motor.dart';

import '../../../core/fotos.dart';
import '../../expenses/domain/gasto.dart';
import '../../expenses/domain/revisar_gasto.dart';
import '../../timeline/domain/registro.dart';

/// Lo que se pagó por un documento o una multa. Es un gasto más de la
/// bitácora: el dinero vive solo allí.
final class Pago {
  const Pago({
    required this.registroId,
    required this.fecha,
    required this.importe,
    this.lineaId = '',
  });
  final String registroId;

  /// La línea de costo: la única fuente del dinero.
  final String lineaId;
  final Fecha fecha;

  /// Centésimas.
  final int importe;
}

/// Un SOAT, una tecnomecánica o un documento que el usuario nombra.
final class Documento {
  const Documento({
    required this.id,
    required this.motoId,
    required this.tipo,
    this.nombrePropio,
    this.desde,
    this.vence,
    this.entidad,
    this.referencia,
    this.nota,
    this.pago,
  });

  final String id;
  final String motoId;

  /// Código del [PerfilRegional] o [codigoDocumentoPropio].
  final String tipo;
  final String? nombrePropio;
  final Fecha? desde;

  /// Último día que cubre, incluido.
  final Fecha? vence;

  /// Aseguradora, CDA…
  final String? entidad;

  /// Número de póliza o de certificado. Privado.
  final String? referencia;

  /// Privada.
  final String? nota;
  final Pago? pago;

  PeriodoDocumento get periodo => (desde: desde, vence: vence);

  /// Los propios se agrupan por su nombre: dos con el mismo son renovaciones.
  String get clave => claveDocumento(tipo, nombrePropio);
}

/// El tipo, o el nombre si es uno propio: lo que agrupa las renovaciones.
String claveDocumento(String tipo, String? nombrePropio) =>
    tipo == codigoDocumentoPropio
    ? '$tipo:${(nombrePropio ?? '').trim().toLowerCase()}'
    : tipo;

final class BorradorDocumento {
  const BorradorDocumento({
    required this.tipo,
    this.nombrePropio,
    this.desde,
    this.vence,
    this.entidad,
    this.referencia,
    this.nota,
    this.fotos = const [],
  });

  final String tipo;
  final String? nombrePropio;
  final Fecha? desde;
  final Fecha? vence;
  final String? entidad;
  final String? referencia;
  final String? nota;
  final List<Foto> fotos;
}

enum FaltaEnDocumento { nombre, fecha, venceAntes }

Set<FaltaEnDocumento> revisarDocumento(BorradorDocumento b) => {
  if (b.tipo == codigoDocumentoPropio && (b.nombrePropio ?? '').trim().isEmpty)
    FaltaEnDocumento.nombre,
  if (b.desde == null && b.vence == null) FaltaEnDocumento.fecha,
  if (b.desde != null && b.vence != null && b.vence! < b.desde!)
    FaltaEnDocumento.venceAntes,
};

/// Un pago validado como cualquier gasto, listo para guardarse con lo suyo.
typedef PagoNuevo = ({BorradorGasto borrador, RevisionGasto revision});

/// Un pago que ya está en los gastos, para vincularlo sin anotarlo dos veces.
typedef PagoAnotado = ({String lineaId, Fecha fecha});

/// Lo que va a los gastos al pagar un documento: en la categoría que dice el
/// perfil, repartido entre los días que cubre. `[desde, vence + 1)`.
BorradorGasto gastoDeDocumento(
  BorradorDocumento d, {
  required Fecha fecha,
  required int importe,
  required String categoria,
  required String descripcion,
}) {
  final desde = d.desde ?? fecha;
  final hasta = d.vence?.masDias(1);
  return BorradorGasto(
    fecha: fecha,
    detalle: GastoGeneral(categoria),
    importe: importe,
    cubre: hasta != null && desde < hasta ? Periodo(desde, hasta) : null,
    descripcion: descripcion,
  );
}

/// Categoría del pago de un documento que el perfil no conoce.
const categoriaDocumentoPropio = 'paperwork';

/// Una multa o comparendo, tal como lo anotó el usuario.
final class Multa {
  const Multa({
    required this.id,
    required this.motoId,
    required this.fecha,
    required this.estado,
    this.motivo,
    this.referencia,
    this.valor,
    this.fechaPago,
    this.pago,
    this.nota,
  });

  final String id;
  final String motoId;
  final Fecha fecha;
  final EstadoMulta estado;

  /// Código de la infracción o lo que pasó.
  final String? motivo;

  /// Número del comparendo o de la orden. Privado.
  final String? referencia;

  /// Valor nominal, en centésimas. Lo pagado está en [pago].
  final int? valor;
  final Fecha? fechaPago;
  final Pago? pago;

  /// Privada.
  final String? nota;
}

final class BorradorMulta {
  const BorradorMulta({
    required this.fecha,
    this.motivo,
    this.referencia,
    this.valor,
    this.nota,
  });

  final Fecha fecha;
  final String? motivo;
  final String? referencia;
  final int? valor;
  final String? nota;
}

/// Un estado nuevo para una multa. Pagada lleva su [PagoNuevo].
typedef CambioDeEstado = ({EstadoMulta estado, PagoNuevo? pago});

/// Categoría de las multas en los gastos.
const categoriaMultas = 'fine';

/// Lo que va a los gastos al pagar una multa. No es un gasto que se repita.
BorradorGasto gastoDeMulta({
  required Fecha fecha,
  required int importe,
  required String descripcion,
}) => BorradorGasto(
  fecha: fecha,
  detalle: const GastoGeneral(categoriaMultas),
  importe: importe,
  recurrente: false,
  descripcion: descripcion,
);

/// Valida un pago contra la bitácora, como cualquier gasto.
PagoNuevo revisarPago(
  BorradorGasto gasto, {
  required Fecha hoy,
  required List<Registro> linea,
  required List<Tablero> tableros,
}) => (
  borrador: gasto,
  revision: revisarGasto(gasto, hoy: hoy, linea: linea, tableros: tableros),
);

/// Cómo están los documentos y las multas de una moto hoy.
final class SituacionLegal {
  const SituacionLegal({
    required this.obligatorios,
    required this.propios,
    required this.multas,
  });

  /// Los del perfil, en su orden, aunque no se haya registrado ninguno.
  final List<(TipoDocumento, Vigencia)> obligatorios;

  /// Los que nombró el usuario, agrupados por [Documento.clave].
  final List<({String clave, String nombre, Vigencia vigencia})> propios;
  final ResumenMultas multas;
}

SituacionLegal situacionLegal(
  List<Documento> documentos,
  List<Multa> multas, {
  required PerfilRegional perfil,
  required Fecha hoy,
  int margenDias = margenVigenciaDias,
}) {
  final porClave = <String, List<Documento>>{};
  for (final d in documentos) {
    (porClave[d.clave] ??= []).add(d);
  }
  Vigencia de(List<Documento> ds) =>
      vigenciaDe([for (final d in ds) d.periodo], hoy, margenDias: margenDias);
  return SituacionLegal(
    obligatorios: [
      for (final t in perfil.documentos) (t, de(porClave[t.codigo] ?? [])),
    ],
    // También los de un tipo que este perfil no conoce, como los de un
    // respaldo hecho en otro país.
    propios: [
      for (final MapEntry(key: clave, value: ds) in porClave.entries)
        if (perfil.documento(clave) == null)
          (
            clave: clave,
            nombre: ds.last.nombrePropio?.trim() ?? ds.last.tipo,
            vigencia: de(ds),
          ),
    ],
    multas: resumirMultas([
      for (final m in multas) (estado: m.estado, valor: m.valor),
    ]),
  );
}

abstract interface class RepositorioDocumentos {
  /// Los de la moto, del más antiguo al más reciente.
  Stream<List<Documento>> observar(String motoId);

  /// Los de todas las motos, para los avisos.
  Stream<List<Documento>> observarTodos();

  /// Con [pago], guarda también lo pagado como un gasto.
  Future<String> guardar(
    String motoId,
    BorradorDocumento borrador, {
    PagoNuevo? pago,
  });

  /// Lo que se escribió, con sus fotos, para corregirlo.
  Future<BorradorDocumento> leer(String id);

  /// [pago] solo si todavía no tiene uno: el que tiene se corrige como gasto.
  Future<Deshacer> editar(
    String id,
    BorradorDocumento borrador, {
    PagoNuevo? pago,
  });

  /// También quita el gasto que se anotó con él.
  Future<Deshacer> borrar(String id);

  /// Vincula un gasto de la moto que todavía no es de nadie. Para importar.
  Future<void> vincularPago(String id, String lineaId);

  Stream<List<Multa>> observarMultas(String motoId);

  /// Pendiente si no se dice otro [estado].
  Future<String> guardarMulta(
    String motoId,
    BorradorMulta borrador, {
    CambioDeEstado? estado,
  });

  /// Sin [estado], el estado y lo pagado quedan como estaban.
  Future<Deshacer> editarMulta(
    String id,
    BorradorMulta borrador, {
    CambioDeEstado? estado,
  });

  /// Pagada exige [pago]. Salir de pagada quita el gasto que se anotó.
  Future<Deshacer> cambiarEstado(
    String id,
    EstadoMulta estado, {
    PagoNuevo? pago,
  });

  /// También quita lo pagado, si se anotó.
  Future<Deshacer> borrarMulta(String id);

  /// Pagada con un gasto que ya estaba anotado. Para importar.
  Future<void> marcarPagadaCon(String id, PagoAnotado pago);
}
