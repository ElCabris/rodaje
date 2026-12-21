import 'package:drift/drift.dart';
import 'package:motor/motor.dart';

import '../../../data/db/base.dart';
import '../../../data/db/escritura.dart';
import '../../../data/db/registros.dart';
import '../domain/gasto.dart';

const _grupos = {
  'fuel': GrupoCosto.combustible,
  'maintenance': GrupoCosto.mantenimiento,
  'operation': GrupoCosto.operacion,
  'ownership': GrupoCosto.propiedad,
};

final class GastosDrift implements RepositorioGastos {
  GastosDrift(this._base, this._escritor);
  final BaseRodaje _base;
  final Escritor _escritor;

  @override
  Stream<List<CategoriaGasto>> observarCategorias() =>
      (_base.select(_base.expenseCategories)
            ..where((c) => c.code.isNotIn(categoriasReservadas))
            ..orderBy([(c) => OrderingTerm.asc(c.name)]))
          .watch()
          .map(
            (filas) => [
              for (final c in filas)
                CategoriaGasto(c.code, c.name, _grupos[c.costGroup]!),
            ],
          );

  @override
  Stream<List<LineaCosto>> observarLineas(String motoId) => _base
      .customSelect(
        'SELECT c.id, c.category_code, c.amount_minor, c.recurrence, '
        'c.accrual_from, c.accrual_to, c.accrual_distance_m, '
        'k.cost_group, t.occurred_on, t.total_m '
        'FROM cost_lines c JOIN v_timeline t ON t.id = c.entry_id '
        'JOIN expense_categories k ON k.code = c.category_code '
        'WHERE t.vehicle_id = ? AND c.deleted_at IS NULL '
        'ORDER BY t.occurred_on, t.day_seq, t.id, c.id',
        variables: [Variable(motoId)],
        readsFrom: {
          _base.costLines,
          _base.entries,
          _base.odometerSegments,
          _base.expenseCategories,
        },
      )
      .watch()
      .map((filas) => [for (final f in filas) _linea(f)]);

  LineaCosto _linea(QueryRow f) {
    final desde = f.read<String?>('accrual_from');
    final vida = f.read<int?>('accrual_distance_m');
    final total = f.read<int?>('total_m');
    return LineaCosto(
      id: f.read('id'),
      fecha: Fecha.leer(f.read('occurred_on')),
      categoria: f.read('category_code'),
      grupo: _grupos[f.read<String>('cost_group')]!,
      importe: f.read('amount_minor'),
      recurrente: f.read<String>('recurrence') == 'recurring',
      reparto: desde != null
          ? RepartoTiempo(Fecha.leer(desde), Fecha.leer(f.read('accrual_to')))
          : vida != null && total != null
          ? RepartoDistancia(total, vida)
          : null,
    );
  }

  @override
  Future<String> guardar(
    String motoId,
    BorradorGasto b,
    RevisionGasto revision,
  ) {
    if (!revision.sePuedeGuardar) {
      throw ArgumentError('Gasto: ${revision.faltan} ${revision.hallazgos}');
    }
    final detalle = b.detalle;
    return _escritor.transaccion((e) async {
      final id = await insertarRegistro(
        e,
        _base,
        motoId: motoId,
        tipo: detalle.tipo,
        fecha: b.fecha,
        ubicacion: revision.ubicacion,
        titulo: b.descripcion,
        nota: b.nota,
      );
      final categoria = switch (detalle) {
        GastoGeneral(:final categoria) => categoria,
        Lavada() => 'wash',
        Aditivo() => 'additive',
      };
      switch (detalle) {
        case GastoGeneral():
          break;
        case Lavada(:final tipoLavado):
          await e.insertar(
            _base.washDetails,
            WashDetailsCompanion(
              entryId: Value(id),
              washType: Value(tipoLavado.trim()),
            ),
          );
        case Aditivo(:final producto, :final aplicadoA, :final cantidadMl):
          await e.insertar(
            _base.additiveDetails,
            AdditiveDetailsCompanion(
              entryId: Value(id),
              product: Value(producto.trim()),
              appliedTo: Value(aplicadoA.codigo),
              quantityMl: Value(cantidadMl),
            ),
          );
      }
      await e.insertar(
        _base.costLines,
        CostLinesCompanion(
          id: Value(nuevoId()),
          entryId: Value(id),
          categoryCode: Value(categoria),
          amountMinor: Value(b.importeConSigno!),
          isRefund: Value(b.esReembolso ? 1 : 0),
          recurrence: Value(b.recurrente ? 'recurring' : 'extraordinary'),
          accrualFrom: Value(b.cubre == null ? null : '${b.cubre!.desde}'),
          accrualTo: Value(b.cubre == null ? null : '${b.cubre!.hasta}'),
        ),
      );
      return id;
    });
  }
}
