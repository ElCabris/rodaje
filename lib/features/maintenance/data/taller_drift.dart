import 'package:drift/drift.dart';
import 'package:motor/motor.dart';

import '../../../core/fotos.dart';
import '../../../data/db/base.dart';
import '../../../data/db/datos_de_moto.dart';
import '../../../data/db/escritura.dart';
import '../../../data/db/registros.dart';
import '../../timeline/domain/registro.dart';
import '../domain/intervencion.dart';

const _manoDeObra = 'labor';

Procedimiento procedimientoDe(Procedure p) => Procedimiento(
  id: p.id,
  nombre: p.name,
  accion: Accion.values.firstWhere((a) => a.codigo == p.action),
  esDeSeguridad: p.isSafety == 1,
  codigo: p.code,
  aplicaSi: p.appliesWhen,
);

/// Prefijo en `vehicle_specs` de lo que se muestra u oculta en una moto.
const _decision = 'procedure.';

final class TallerDrift implements RepositorioTaller {
  TallerDrift(this._base, this._escritor);
  final BaseRodaje _base;
  final Escritor _escritor;

  SimpleSelectStatement<Procedures, Procedure> get _procedimientos =>
      _base.select(_base.procedures)
        ..where((p) => p.deletedAt.isNull())
        ..orderBy([
          (p) => OrderingTerm.asc(p.name.collate(Collate.noCase)),
          (p) => OrderingTerm.asc(p.id),
        ]);

  @override
  Stream<List<Procedimiento>> observarProcedimientos() => _procedimientos
      .watch()
      .map((filas) => [for (final p in filas) procedimientoDe(p)]);

  @override
  Future<Procedimiento> crearProcedimiento(String nombre, Accion accion) =>
      _escritor.transaccion((e) async {
        final limpio = nombre.trim();
        if (limpio.isEmpty) throw ArgumentError('Procedimiento sin nombre');
        final clave = Repuesto(limpio).clave;
        for (final fila in await _procedimientos.get()) {
          final p = procedimientoDe(fila);
          if (p.accion == accion && Repuesto(p.nombre).clave == clave) return p;
        }
        final id = nuevoId();
        await e.insertar(
          _base.procedures,
          ProceduresCompanion(
            id: Value(id),
            code: Value('propio.$id'),
            name: Value(limpio),
            action: Value(accion.codigo),
          ),
        );
        return Procedimiento(id: id, nombre: limpio, accion: accion);
      });

  @override
  Stream<Map<String, bool>> observarDecisiones(String motoId) =>
      (_base.select(_base.vehicleSpecs)..where(
            (s) =>
                s.vehicleId.equals(motoId) &
                s.specKey.like('$_decision%') &
                s.validTo.isNull() &
                s.deletedAt.isNull(),
          ))
          .watch()
          .map(
            (filas) => {
              for (final s in filas)
                s.specKey.substring(_decision.length): s.valueText == 'shown',
            },
          );

  @override
  Future<void> decidir(
    String motoId,
    String procedimientoId, {
    required bool? mostrar,
  }) => _escritor.transaccion(
    (e) => guardarDato(
      e,
      _base,
      motoId: motoId,
      clave: '$_decision$procedimientoId',
      valor: switch (mostrar) {
        null => null,
        true => 'shown',
        false => 'hidden',
      },
      desde: Fecha.deInstante(DateTime.now()),
    ),
  );

  @override
  Stream<List<String>> observarTalleres() =>
      (_base.select(_base.places)
            ..where((p) => p.kind.equals('workshop') & p.deletedAt.isNull())
            ..orderBy([(p) => OrderingTerm.asc(p.name)]))
          .watch()
          .map((filas) => [for (final p in filas) p.name]);

  @override
  Future<String> guardar(
    String motoId,
    BorradorIntervencion b,
    RevisionIntervencion revision,
  ) {
    _exigir(revision);
    return _escritor.transaccion((e) async {
      final id = await insertarRegistro(
        e,
        _base,
        motoId: motoId,
        tipo: TipoRegistro.mantenimiento,
        fecha: b.fecha,
        ubicacion: revision.ubicacion,
        hallazgos: revision.hallazgos,
        nota: b.nota,
        lugarId: await lugarLlamado(e, _base, 'workshop', b.taller),
      );
      await e.insertar(
        _base.maintenanceDetails,
        _detalle(b).copyWith(entryId: Value(id)),
      );
      await _guardarPartes(e, id, b, BorradorIntervencion(fecha: b.fecha));
      return id;
    });
  }

  @override
  Future<Deshacer> editar(
    String id,
    BorradorIntervencion b,
    RevisionIntervencion revision,
  ) async {
    _exigir(revision);
    final (_, deshacer) = await _escritor.reversible((e) async {
      await actualizarRegistro(
        e,
        _base,
        id,
        fecha: b.fecha,
        ubicacion: revision.ubicacion,
        hallazgos: revision.conservaMarca ? null : revision.hallazgos,
        nota: Value(b.nota),
        lugarId: Value(await lugarLlamado(e, _base, 'workshop', b.taller)),
      );
      await e.actualizar(
        _base.maintenanceDetails,
        id,
        _detalle(b),
        motivo: motivoCorreccion,
      );
      await _guardarPartes(e, id, b, await leer(id));
    });
    return deshacer;
  }

  /// Deja trabajos, repuestos, dinero y fotos como en [b], partiendo de
  /// [antes]. Lo que se quitó queda borrado, no destruido.
  Future<void> _guardarPartes(
    Escritura e,
    String registroId,
    BorradorIntervencion b,
    BorradorIntervencion antes,
  ) async {
    final registro = Value(registroId);

    await _quitar(e, _base.maintenanceTasks, antes.trabajos.map((t) => t.id), {
      for (final t in b.trabajos) t.id,
    });
    for (final t in b.trabajos) {
      final fila = MaintenanceTasksCompanion(
        procedureId: Value(t.procedimientoId),
        finding: Value(oNulo(t.hallazgo)),
      );
      await (t.id == null
          ? e.insertar(
              _base.maintenanceTasks,
              fila.copyWith(id: Value(nuevoId()), entryId: registro),
            )
          : e.actualizar(
              _base.maintenanceTasks,
              t.id!,
              fila,
              motivo: motivoCorreccion,
            ));
    }

    final lineas = {
      for (final u in await (_base.select(
        _base.partUsages,
      )..where((u) => u.entryId.equals(registroId))).get())
        u.id: u.costLineId,
    };
    final quitados = await _quitar(
      e,
      _base.partUsages,
      antes.repuestos.map((r) => r.id),
      {for (final r in b.repuestos) r.id},
    );
    for (final id in quitados) {
      if (lineas[id] case final linea?) {
        await e.borrar(_base.costLines, linea, motivo: motivoCorreccion);
      }
    }
    for (final r in b.repuestos) {
      // El dinero vive solo en `cost_lines`; el repuesto apunta a su línea.
      final linea = await _guardarImporte(
        e,
        registroId,
        lineas[r.id],
        r.importe,
        categoria: r.clase.codigo,
        descripcion: r.nombre.trim(),
      );
      final fila = PartUsagesCompanion(
        partKey: Value(r.clave),
        position: Value(r.lado?.codigo),
        name: Value(r.nombre.trim()),
        brand: Value(oNulo(r.marca)),
        reference: Value(oNulo(r.referencia)),
        quantity: Value(r.cantidad),
        unit: Value(r.unidad.codigo),
        costLineId: Value(linea),
      );
      await (r.id == null
          ? e.insertar(
              _base.partUsages,
              fila.copyWith(id: Value(nuevoId()), entryId: registro),
            )
          : e.actualizar(
              _base.partUsages,
              r.id!,
              fila,
              motivo: motivoCorreccion,
            ));
    }
    await _guardarImporte(
      e,
      registroId,
      (await _lineaManoDeObra(registroId))?.id,
      b.manoDeObra,
      categoria: _manoDeObra,
    );

    await _quitar(e, _base.attachments, antes.fotos.map((f) => f.id), {
      for (final f in b.fotos) f.id,
    });
    for (final f in b.fotos) {
      final clase = Value(f.esFactura ? 'receipt' : 'photo');
      await (f.id == null
          ? e.insertar(
              _base.attachments,
              AttachmentsCompanion(
                id: Value(nuevoId()),
                entryId: registro,
                sha256: Value(f.sha256),
                mime: Value(f.mime),
                bytes: Value(f.bytes),
                kind: clase,
              ),
            )
          : e.actualizar(
              _base.attachments,
              f.id!,
              AttachmentsCompanion(kind: clase),
              motivo: motivoCorreccion,
            ));
    }
  }

  /// Borra lo de [antes] que ya no está y devuelve sus identificadores.
  Future<List<String>> _quitar<D>(
    Escritura e,
    TableInfo<Table, D> tabla,
    Iterable<String?> antes,
    Set<String?> quedan,
  ) async {
    final sobran = [
      for (final id in antes)
        if (id != null && !quedan.contains(id)) id,
    ];
    for (final id in sobran) {
      await e.borrar(tabla, id, motivo: motivoCorreccion);
    }
    return sobran;
  }

  /// Crea, corrige o borra una línea de dinero. Devuelve cuál quedó.
  Future<String?> _guardarImporte(
    Escritura e,
    String registroId,
    String? actual,
    int? importe, {
    required String categoria,
    String? descripcion,
  }) async {
    if (importe == null) {
      if (actual != null) {
        await e.borrar(_base.costLines, actual, motivo: motivoCorreccion);
      }
      return null;
    }
    final fila = CostLinesCompanion(
      categoryCode: Value(categoria),
      description: Value(descripcion),
      amountMinor: Value(importe),
    );
    if (actual != null) {
      await e.actualizar(
        _base.costLines,
        actual,
        fila,
        motivo: motivoCorreccion,
      );
      return actual;
    }
    final id = nuevoId();
    await e.insertar(
      _base.costLines,
      fila.copyWith(id: Value(id), entryId: Value(registroId)),
    );
    return id;
  }

  Future<CostLine?> _lineaManoDeObra(String registroId) =>
      (_base.select(_base.costLines)..where(
            (c) =>
                c.entryId.equals(registroId) &
                c.categoryCode.equals(_manoDeObra) &
                c.deletedAt.isNull(),
          ))
          .getSingleOrNull();

  @override
  Future<BorradorIntervencion> leer(String id) async {
    final r = await (_base.select(
      _base.entries,
    )..where((x) => x.id.equals(id))).getSingle();
    final d = await (_base.select(
      _base.maintenanceDetails,
    )..where((x) => x.entryId.equals(id))).getSingle();
    final taller = r.placeId == null
        ? null
        : await (_base.select(
            _base.places,
          )..where((x) => x.id.equals(r.placeId!))).getSingle();
    final trabajos =
        await (_base.select(_base.maintenanceTasks)
              ..where((x) => x.entryId.equals(id) & x.deletedAt.isNull())
              ..orderBy([(x) => OrderingTerm.asc(x.id)]))
            .get();
    final repuestos =
        await (_base.select(_base.partUsages).join([
                leftOuterJoin(
                  _base.costLines,
                  _base.costLines.id.equalsExp(_base.partUsages.costLineId) &
                      _base.costLines.deletedAt.isNull(),
                ),
              ])
              ..where(
                _base.partUsages.entryId.equals(id) &
                    _base.partUsages.deletedAt.isNull(),
              )
              ..orderBy([OrderingTerm.asc(_base.partUsages.id)]))
            .get();
    final fotos =
        await (_base.select(_base.attachments)
              ..where((x) => x.entryId.equals(id) & x.deletedAt.isNull())
              ..orderBy([(x) => OrderingTerm.asc(x.id)]))
            .get();
    return BorradorIntervencion(
      fecha: Fecha.leer(r.occurredOn),
      tipo: TipoIntervencion.values.firstWhere((t) => t.codigo == d.kind),
      trabajos: [
        for (final t in trabajos)
          Trabajo(t.procedureId, id: t.id, hallazgo: t.finding),
      ],
      repuestos: [
        for (final f in repuestos)
          _repuesto(
            f.readTable(_base.partUsages),
            f.readTableOrNull(_base.costLines),
          ),
      ],
      fotos: [
        for (final f in fotos)
          Foto(
            id: f.id,
            sha256: f.sha256,
            mime: f.mime,
            bytes: f.bytes,
            esFactura: f.kind == 'receipt',
          ),
      ],
      manoDeObra: (await _lineaManoDeObra(id))?.amountMinor,
      lecturaM: r.odometerM,
      taller: taller?.name,
      mecanico: d.mechanic,
      descripcion: d.description,
      nota: r.note,
    );
  }

  Repuesto _repuesto(PartUsage u, CostLine? linea) => Repuesto(
    u.name,
    id: u.id,
    clase: ClaseRepuesto.values.firstWhere(
      (c) => c.codigo == linea?.categoryCode,
      orElse: () => ClaseRepuesto.repuesto,
    ),
    lado: Lado.values.where((l) => l.codigo == u.position).firstOrNull,
    marca: u.brand,
    referencia: u.reference,
    cantidad: u.quantity,
    unidad: UnidadRepuesto.values.firstWhere((x) => x.codigo == u.unit),
    importe: linea?.amountMinor,
  );

  static void _exigir(RevisionIntervencion revision) {
    if (!revision.sePuedeGuardar) {
      throw ArgumentError(
        'Intervención: ${revision.faltan} ${revision.hallazgos}',
      );
    }
  }

  static MaintenanceDetailsCompanion _detalle(BorradorIntervencion b) =>
      MaintenanceDetailsCompanion(
        kind: Value(b.tipo.codigo),
        mechanic: Value(oNulo(b.mecanico)),
        description: Value(oNulo(b.descripcion)),
      );
}
