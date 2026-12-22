import 'dart:io';

import 'package:drift/drift.dart';
import 'package:motor/motor.dart';

import '../../../core/fotos.dart';
import '../../../data/db/base.dart';
import '../../timeline/domain/registro.dart' show TipoRegistro;
import '../domain/informe.dart';

final class FotosDeMotoDrift implements FotosDeMoto {
  FotosDeMotoDrift(this._base, this._fotos);

  final BaseRodaje _base;
  final Fotos _fotos;

  @override
  Stream<List<FotoDeMoto>> observar(String motoId) => _base
      .customSelect(
        'SELECT a.sha256, a.mime, a.kind, e.kind AS tipo, e.occurred_on '
        'FROM attachments a JOIN entries e ON e.id = a.entry_id '
        'WHERE e.vehicle_id = ? AND a.deleted_at IS NULL '
        'AND e.deleted_at IS NULL '
        'ORDER BY e.occurred_on DESC, e.day_seq DESC, a.id',
        variables: [Variable(motoId)],
        readsFrom: {_base.attachments, _base.entries},
      )
      .watch()
      .map((filas) {
        final vistas = <String>{};
        return [
          for (final f in filas)
            if (vistas.add(f.read<String>('sha256')))
              FotoDeMoto(
                sha256: f.read('sha256'),
                mime: f.read('mime'),
                fecha: Fecha.leer(f.read('occurred_on')),
                tipo: TipoRegistro.deCodigo(f.read('tipo')),
                esFactura: f.read<String>('kind') == 'receipt',
              ),
        ];
      });

  @override
  Future<Uint8List?> leer(String sha256) async {
    final archivo = File(await _fotos.ruta(sha256));
    return await archivo.exists() ? archivo.readAsBytes() : null;
  }
}
