import '../../../data/db/escritura.dart';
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
  );

  final Escritor _escritor;
  final RepositorioCombustible _combustible;
  final RepositorioGastos _gastos;
  final RepositorioBitacora _bitacora;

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
        }
      }
    });
    return deshacer;
  }
}
