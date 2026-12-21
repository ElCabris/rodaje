import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:motor/motor.dart';

import '../../../data/db/base.dart';
import '../../../data/db/datos_de_moto.dart';
import '../../../data/db/escritura.dart';
import '../../../data/db/registros.dart' show nuevoId;
import '../../timeline/domain/registro.dart' show Deshacer;
import '../domain/anuncios.dart';

/// `[{"label": "Llanta trasera por cambiar", "pct": -5}]`, en el orden en que
/// se escribieron.
const _ajustes = 'sale.adjustments';

final class AnunciosDrift implements RepositorioAnuncios {
  AnunciosDrift(this._base, this._escritor, {DateTime Function()? ahora})
    : _ahora = ahora ?? DateTime.now;

  final BaseRodaje _base;
  final Escritor _escritor;
  final DateTime Function() _ahora;

  Fecha get _hoy => Fecha.deInstante(_ahora());

  @override
  Stream<List<Anuncio>> observar(String motoId) {
    final t = _base.marketComparables;
    return (_base.select(t)
          ..where((c) => c.vehicleId.equals(motoId) & c.deletedAt.isNull())
          ..orderBy([
            (c) => OrderingTerm.desc(c.seenOn),
            (c) => OrderingTerm.desc(c.id),
          ]))
        .map(
          (c) => Anuncio(
            id: c.id,
            vistoEl: Fecha.leer(c.seenOn),
            precio: c.priceMinor,
            fuente: c.sourceRef,
            anio: c.modelYear,
            odometroM: c.odometerM,
          ),
        )
        .watch();
  }

  MarketComparablesCompanion _columnas(DatosAnuncio d) {
    final errores = d.errores(_hoy);
    if (errores.isNotEmpty) throw ArgumentError('Anuncio: $errores');
    return MarketComparablesCompanion(
      seenOn: Value('${d.vistoEl}'),
      priceMinor: Value(d.precio!),
      sourceRef: Value(d.fuente.trim()),
      modelYear: Value(d.anio),
      odometerM: Value(d.odometroM),
    );
  }

  @override
  Future<String> agregar(String motoId, DatosAnuncio datos) async {
    final columnas = _columnas(datos);
    final id = nuevoId();
    await _escritor.transaccion(
      (e) => e.insertar(
        _base.marketComparables,
        columnas.copyWith(id: Value(id), vehicleId: Value(motoId)),
        motivo: 'anuncio comparable',
      ),
    );
    return id;
  }

  @override
  Future<Deshacer> corregir(String id, DatosAnuncio datos) async {
    final columnas = _columnas(datos);
    final (_, deshacer) = await _escritor.reversible(
      (e) => e.actualizar(
        _base.marketComparables,
        id,
        columnas,
        motivo: 'corrección de un anuncio',
      ),
    );
    return deshacer;
  }

  @override
  Future<Deshacer> borrar(String id) async {
    final (_, deshacer) = await _escritor.reversible(
      (e) => e.borrar(_base.marketComparables, id, motivo: 'borrar un anuncio'),
    );
    return deshacer;
  }

  @override
  Stream<List<Ajuste>> observarAjustes(String motoId) {
    final s = _base.vehicleSpecs;
    return (_base.select(s)..where(
          (x) =>
              x.vehicleId.equals(motoId) &
              x.specKey.equals(_ajustes) &
              x.validTo.isNull() &
              x.deletedAt.isNull(),
        ))
        .map((x) => _leer(x.valueText))
        .watchSingleOrNull()
        .map((a) => a ?? const []);
  }

  static List<Ajuste> _leer(String? texto) => [
    if (texto != null)
      for (final a in jsonDecode(texto) as List<Object?>)
        if (a case {'label': final String etiqueta, 'pct': final int pct})
          Ajuste(etiqueta, pct),
  ];

  @override
  Future<Deshacer> guardarAjustes(String motoId, List<Ajuste> ajustes) async {
    if (ajustes.any((a) => !a.valido)) {
      throw ArgumentError('Ajuste vacío, en cero o mayor que el máximo');
    }
    final (_, deshacer) = await _escritor.reversible(
      (e) => guardarDato(
        e,
        _base,
        motoId: motoId,
        clave: _ajustes,
        valor: ajustes.isEmpty
            ? null
            : jsonEncode([
                for (final a in ajustes)
                  {'label': a.etiqueta.trim(), 'pct': a.porcentaje},
              ]),
        desde: _hoy,
      ),
    );
    return deshacer;
  }
}
