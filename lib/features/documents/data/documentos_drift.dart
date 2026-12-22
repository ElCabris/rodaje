import 'package:drift/drift.dart';
import 'package:motor/motor.dart';

import '../../../data/db/base.dart';
import '../../../data/db/escritura.dart';
import '../../../data/db/registros.dart';
import '../../timeline/domain/registro.dart';
import '../domain/documentos.dart';

const _estados = {
  'pending': EstadoMulta.pendiente,
  'paid': EstadoMulta.pagada,
  'disputed': EstadoMulta.impugnada,
  'voided': EstadoMulta.anulada,
};

/// Lo pagado, solo si su gasto sigue en la bitácora.
const _pago =
    'c.entry_id AS pago_registro, c.amount_minor AS pago_importe, '
    'e.occurred_on AS pago_fecha';
const _conPago =
    'LEFT JOIN cost_lines c ON c.id = x.cost_line_id AND c.deleted_at IS NULL '
    'LEFT JOIN entries e ON e.id = c.entry_id AND e.deleted_at IS NULL';

final class DocumentosDrift implements RepositorioDocumentos {
  DocumentosDrift(this._base, this._escritor);
  final BaseRodaje _base;
  final Escritor _escritor;

  late final Set<ResultSetImplementation<dynamic, dynamic>> _lee = {
    _base.vehicleDocuments,
    _base.vehicleFines,
    _base.costLines,
    _base.entries,
  };

  @override
  Stream<List<Documento>> observar(String motoId) =>
      _documentos('x.vehicle_id = ?', [Variable(motoId)]);

  @override
  Stream<List<Documento>> observarTodos() => _documentos('1', const []);

  Stream<List<Documento>> _documentos(String donde, List<Variable> v) => _base
      .customSelect(
        'SELECT x.*, $_pago FROM vehicle_documents x $_conPago '
        'WHERE $donde AND x.deleted_at IS NULL '
        'ORDER BY coalesce(x.valid_from, x.expires_on), x.expires_on, x.id',
        variables: v,
        readsFrom: _lee,
      )
      .watch()
      .map((filas) => [for (final f in filas) _documento(f)]);

  Documento _documento(QueryRow f) => Documento(
    id: f.read('id'),
    motoId: f.read('vehicle_id'),
    tipo: f.read('doc_type'),
    nombrePropio: f.read('custom_name'),
    desde: _fecha(f.read('valid_from')),
    vence: _fecha(f.read('expires_on')),
    entidad: f.read('issuer'),
    referencia: f.read('reference'),
    nota: f.read('note'),
    pago: _leerPago(f),
  );

  static Fecha? _fecha(String? s) => s == null ? null : Fecha.leer(s);

  static Pago? _leerPago(QueryRow f) {
    final fecha = f.read<String?>('pago_fecha');
    if (fecha == null) return null;
    return Pago(
      registroId: f.read('pago_registro'),
      fecha: Fecha.leer(fecha),
      importe: f.read('pago_importe'),
    );
  }

  static VehicleDocumentsCompanion _fila(BorradorDocumento b) =>
      VehicleDocumentsCompanion(
        docType: Value(b.tipo),
        customName: Value(
          b.tipo == codigoDocumentoPropio ? oNulo(b.nombrePropio) : null,
        ),
        validFrom: Value(b.desde?.toString()),
        expiresOn: Value(b.vence?.toString()),
        issuer: Value(oNulo(b.entidad)),
        reference: Value(oNulo(b.referencia)),
        note: Value(oNulo(b.nota)),
      );

  static void _exigir(BorradorDocumento b) {
    final faltan = revisarDocumento(b);
    if (faltan.isNotEmpty) throw ArgumentError('Documento: $faltan');
  }

  /// El gasto del pago y su línea. Devuelve la línea.
  Future<String> _insertarPago(
    Escritura e,
    String motoId,
    PagoNuevo pago,
  ) async {
    final (:borrador, :revision) = pago;
    if (!revision.sePuedeGuardar) {
      throw ArgumentError('Pago: ${revision.faltan} ${revision.hallazgos}');
    }
    final registro = await insertarRegistro(
      e,
      _base,
      motoId: motoId,
      tipo: borrador.detalle.tipo,
      fecha: borrador.fecha,
      ubicacion: revision.ubicacion,
      hallazgos: revision.hallazgos,
      titulo: borrador.descripcion,
      nota: borrador.nota,
    );
    final linea = nuevoId();
    await e.insertar(
      _base.costLines,
      costoDeGasto(
        borrador,
      ).copyWith(id: Value(linea), entryId: Value(registro)),
    );
    return linea;
  }

  /// Borra el gasto de una línea, si sigue en la bitácora.
  Future<void> _quitarPago(Escritura e, String? lineaId) async {
    if (lineaId == null) return;
    final linea = await (_base.select(
      _base.costLines,
    )..where((c) => c.id.equals(lineaId))).getSingleOrNull();
    if (linea == null) return;
    final registro = await (_base.select(
      _base.entries,
    )..where((r) => r.id.equals(linea.entryId))).getSingle();
    if (registro.deletedAt == null) await e.borrar(_base.entries, registro.id);
  }

  Future<VehicleDocument> _filaDocumento(String id) => (_base.select(
    _base.vehicleDocuments,
  )..where((d) => d.id.equals(id))).getSingle();

  @override
  Future<String> guardar(
    String motoId,
    BorradorDocumento b, {
    PagoNuevo? pago,
  }) async {
    _exigir(b);
    return _escritor.transaccion((e) async {
      final id = nuevoId();
      await e.insertar(
        _base.vehicleDocuments,
        _fila(b).copyWith(
          id: Value(id),
          vehicleId: Value(motoId),
          costLineId: Value(
            pago == null ? null : await _insertarPago(e, motoId, pago),
          ),
        ),
      );
      await guardarFotosDeDocumento(e, _base, id, b.fotos);
      return id;
    });
  }

  @override
  Future<BorradorDocumento> leer(String id) async {
    final d = await _filaDocumento(id);
    return BorradorDocumento(
      tipo: d.docType,
      nombrePropio: d.customName,
      desde: _fecha(d.validFrom),
      vence: _fecha(d.expiresOn),
      entidad: d.issuer,
      referencia: d.reference,
      nota: d.note,
      fotos: await fotosDeDocumento(_base, id),
    );
  }

  @override
  Future<Deshacer> editar(
    String id,
    BorradorDocumento b, {
    PagoNuevo? pago,
  }) async {
    _exigir(b);
    final (_, deshacer) = await _escritor.reversible((e) async {
      final antes = await _filaDocumento(id);
      var cambios = _fila(b);
      if (pago != null) {
        if (antes.costLineId != null) {
          throw StateError('El documento ya tiene un pago');
        }
        cambios = cambios.copyWith(
          costLineId: Value(await _insertarPago(e, antes.vehicleId, pago)),
        );
      }
      await e.actualizar(
        _base.vehicleDocuments,
        id,
        cambios,
        motivo: motivoCorreccion,
      );
      await guardarFotosDeDocumento(e, _base, id, b.fotos);
    });
    return deshacer;
  }

  @override
  Future<Deshacer> borrar(String id) async {
    final (_, deshacer) = await _escritor.reversible((e) async {
      final d = await _filaDocumento(id);
      await _quitarPago(e, d.costLineId);
      await e.borrar(_base.vehicleDocuments, id);
    });
    return deshacer;
  }

  @override
  Stream<List<Multa>> observarMultas(String motoId) => _base
      .customSelect(
        'SELECT x.*, $_pago FROM vehicle_fines x $_conPago '
        'WHERE x.vehicle_id = ? AND x.deleted_at IS NULL '
        'ORDER BY x.issued_on, x.id',
        variables: [Variable(motoId)],
        readsFrom: _lee,
      )
      .watch()
      .map(
        (filas) => [
          for (final f in filas)
            Multa(
              id: f.read('id'),
              motoId: f.read('vehicle_id'),
              fecha: Fecha.leer(f.read('issued_on')),
              estado: _estados[f.read<String>('status')]!,
              motivo: f.read('infraction'),
              referencia: f.read('reference'),
              valor: f.read('amount_minor'),
              fechaPago: _fecha(f.read('paid_on')),
              pago: _leerPago(f),
              nota: f.read('note'),
            ),
        ],
      );

  static VehicleFinesCompanion _multa(BorradorMulta b) => VehicleFinesCompanion(
    issuedOn: Value('${b.fecha}'),
    infraction: Value(oNulo(b.motivo)),
    reference: Value(oNulo(b.referencia)),
    amountMinor: Value(b.valor),
    note: Value(oNulo(b.nota)),
  );

  Future<VehicleFine> _filaMulta(String id) => (_base.select(
    _base.vehicleFines,
  )..where((m) => m.id.equals(id))).getSingle();

  @override
  Future<String> guardarMulta(
    String motoId,
    BorradorMulta b, {
    CambioDeEstado? estado,
  }) async {
    _exigirCambio(b.fecha, estado);
    return _escritor.transaccion((e) async {
      final id = nuevoId();
      await e.insertar(
        _base.vehicleFines,
        _multa(b).copyWith(id: Value(id), vehicleId: Value(motoId)),
      );
      if (estado != null) await _cambiar(e, id, motoId, null, estado);
      return id;
    });
  }

  @override
  Future<Deshacer> editarMulta(
    String id,
    BorradorMulta b, {
    CambioDeEstado? estado,
  }) async {
    final antes = await _filaMulta(id);
    _exigirCambio(b.fecha, estado);
    if (estado == null && antes.paidOn != null) {
      if (Fecha.leer(antes.paidOn!) < b.fecha) {
        throw ArgumentError('No se paga una multa antes de que la pongan');
      }
    }
    final (_, deshacer) = await _escritor.reversible((e) async {
      await e.actualizar(
        _base.vehicleFines,
        id,
        _multa(b),
        motivo: motivoCorreccion,
      );
      if (estado != null) {
        await _cambiar(e, id, antes.vehicleId, antes.costLineId, estado);
      }
    });
    return deshacer;
  }

  @override
  Future<Deshacer> cambiarEstado(
    String id,
    EstadoMulta estado, {
    PagoNuevo? pago,
  }) async {
    final multa = await _filaMulta(id);
    final cambio = (estado: estado, pago: pago);
    _exigirCambio(Fecha.leer(multa.issuedOn), cambio);
    final (_, deshacer) = await _escritor.reversible(
      (e) => _cambiar(e, id, multa.vehicleId, multa.costLineId, cambio),
    );
    return deshacer;
  }

  static void _exigirCambio(Fecha fechaMulta, CambioDeEstado? c) {
    if (c == null) return;
    if ((c.estado == EstadoMulta.pagada) != (c.pago != null)) {
      throw ArgumentError('Pagada exige su pago, y solo ella lo lleva');
    }
    if (c.pago != null && c.pago!.borrador.fecha < fechaMulta) {
      throw ArgumentError('No se paga una multa antes de que la pongan');
    }
  }

  /// Un pago nuevo reemplaza al anterior: nunca quedan dos.
  Future<void> _cambiar(
    Escritura e,
    String id,
    String motoId,
    String? lineaAnterior,
    CambioDeEstado c,
  ) async {
    await _quitarPago(e, lineaAnterior);
    final pago = c.pago;
    await e.actualizar(
      _base.vehicleFines,
      id,
      VehicleFinesCompanion(
        status: Value(
          _estados.entries.firstWhere((x) => x.value == c.estado).key,
        ),
        paidOn: Value(pago?.borrador.fecha.toString()),
        costLineId: Value(
          pago == null ? null : await _insertarPago(e, motoId, pago),
        ),
      ),
    );
  }

  @override
  Future<Deshacer> borrarMulta(String id) async {
    final (_, deshacer) = await _escritor.reversible((e) async {
      final m = await _filaMulta(id);
      await _quitarPago(e, m.costLineId);
      await e.borrar(_base.vehicleFines, id);
    });
    return deshacer;
  }
}
