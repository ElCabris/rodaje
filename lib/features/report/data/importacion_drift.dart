import 'package:motor/motor.dart';

import '../../../data/db/escritura.dart';
import '../../documents/domain/documentos.dart';
import '../../expenses/domain/gasto.dart';
import '../../fuel/domain/tanqueada.dart';
import '../../timeline/domain/registro.dart';
import '../domain/importar.dart';

/// Escribe una importación con los mismos repositorios que los formularios,
/// dentro de una sola transacción: si una fila falla, no queda ninguna. Cada
/// cambio pasa por `change_log` como cualquier otro.
final class ImportacionDrift implements DestinoImportacion {
  ImportacionDrift(
    this._escritor,
    this._combustible,
    this._gastos,
    this._bitacora,
    this._documentos,
  );

  final Escritor _escritor;
  final RepositorioCombustible _combustible;
  final RepositorioGastos _gastos;
  final RepositorioBitacora _bitacora;
  final RepositorioDocumentos _documentos;

  @override
  Future<Deshacer> importar(String motoId, List<FilaLista> filas) async {
    // Las transacciones de cada repositorio quedan anidadas en esta.
    final (_, deshacer) = await _escritor.reversible((_) async {
      for (final f in filas) {
        switch (f) {
          case TanqueadaLista(:final id, :final borrador, :final revision):
            await _combustible.guardar(motoId, borrador, revision, id: id);
          case GastoListo(:final id, :final borrador, :final revision):
            await _gastos.guardar(motoId, borrador, revision, id: id);
          case LecturaLista(:final id, :final fecha, :final ubicacion):
            if (ubicacion.bloqueada) {
              throw ArgumentError('Lectura: ${ubicacion.hallazgos}');
            }
            await _bitacora.guardarLectura(
              motoId: motoId,
              fecha: fecha,
              ubicacion: ubicacion,
              id: id,
            );
          case DocumentoListo(:final borrador, :final pago, :final anotado):
            final id = await _documentos.guardar(motoId, borrador, pago: pago);
            if (anotado != null) {
              await _documentos.vincularPago(id, anotado.lineaId);
            }
          case MultaLista(
            :final borrador,
            :final estado,
            :final pago,
            :final anotado,
          ):
            final id = await _documentos.guardarMulta(
              motoId,
              borrador,
              estado: estado == EstadoMulta.pendiente || anotado != null
                  ? null
                  : (estado: estado, pago: pago),
            );
            if (anotado != null) {
              await _documentos.marcarPagadaCon(id, anotado);
            }
        }
      }
    });
    return deshacer;
  }
}
