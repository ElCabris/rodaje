import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../data/db/base.dart';
import '../../maintenance/domain/intervencion.dart';
import '../domain/informe.dart';

final class MantenimientosDeMotoDrift implements MantenimientosDeMoto {
  MantenimientosDeMotoDrift(this._base);
  final BaseRodaje _base;

  @override
  Stream<Map<String, DetalleMantenimiento>> observar(String motoId) => _base
      .customSelect(
        // El costo, el taller y el mecánico no se leen. Del hallazgo, solo si
        // existe.
        'SELECT e.id, d.kind, d.description, '
        'EXISTS (SELECT 1 FROM maintenance_tasks m WHERE m.entry_id = e.id '
        " AND m.deleted_at IS NULL AND trim(coalesce(m.finding, '')) <> '') "
        ' AS con_observaciones, '
        "(SELECT json_group_array(json_object('id', id, 'nombre', name, "
        " 'accion', \"action\")) FROM (SELECT p.id, p.name, p.\"action\" "
        ' FROM maintenance_tasks m JOIN procedures p ON p.id = m.procedure_id '
        ' WHERE m.entry_id = e.id AND m.deleted_at IS NULL ORDER BY m.id)) '
        ' AS trabajos, '
        "(SELECT json_group_array(json_object('nombre', name, 'lado', "
        " position, 'marca', brand, 'referencia', reference, 'cantidad', "
        " quantity, 'unidad', unit)) FROM (SELECT * FROM part_usages u "
        ' WHERE u.entry_id = e.id AND u.deleted_at IS NULL ORDER BY u.id)) '
        ' AS repuestos '
        'FROM entries e JOIN maintenance_details d ON d.entry_id = e.id '
        "WHERE e.vehicle_id = ? AND e.kind = 'maintenance' "
        'AND e.deleted_at IS NULL',
        variables: [Variable(motoId)],
        readsFrom: {
          _base.entries,
          _base.maintenanceDetails,
          _base.maintenanceTasks,
          _base.procedures,
          _base.partUsages,
        },
      )
      .watch()
      .map(
        (filas) => {
          for (final f in filas)
            f.read<String>('id'): DetalleMantenimiento(
              tipo: TipoIntervencion.values.firstWhere(
                (t) => t.codigo == f.read<String>('kind'),
              ),
              trabajos: [
                for (final t in _lista(f.read('trabajos')))
                  Procedimiento(
                    id: t['id']! as String,
                    nombre: t['nombre']! as String,
                    accion: Accion.values.firstWhere(
                      (a) => a.codigo == t['accion'],
                    ),
                  ),
              ],
              repuestos: [
                for (final r in _lista(f.read('repuestos')))
                  RepuestoInforme(
                    r['nombre']! as String,
                    lado: Lado.values
                        .where((l) => l.codigo == r['lado'])
                        .firstOrNull,
                    marca: r['marca'] as String?,
                    referencia: r['referencia'] as String?,
                    cantidad: (r['cantidad']! as num).toDouble(),
                    unidad: UnidadRepuesto.values.firstWhere(
                      (u) => u.codigo == r['unidad'],
                    ),
                  ),
              ],
              descripcion: f.read('description'),
              conObservaciones: f.read<int>('con_observaciones') == 1,
            ),
        },
      );

  static Iterable<Map<String, Object?>> _lista(String json) =>
      (jsonDecode(json) as List<Object?>).cast();
}
