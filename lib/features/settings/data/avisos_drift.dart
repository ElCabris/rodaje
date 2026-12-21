import 'dart:convert';

import 'package:motor/motor.dart';

import '../../../data/db/ajustes.dart';
import '../../../data/db/base.dart';
import '../domain/recordatorio.dart';

final class AvisosDrift implements RepositorioAvisos {
  AvisosDrift(this._base) : _ajustes = Ajustes(_base);
  final BaseRodaje _base;
  final Ajustes _ajustes;

  @override
  Stream<AjustesDeAvisos> observar() => _base
      .customSelect(
        'SELECT (SELECT coalesce(max(seq), 0) FROM change_log) AS cambios, '
        '(SELECT min(created_at) FROM vehicles WHERE deleted_at IS NULL) '
        'AS desde, '
        '(SELECT json_group_object("key", json(value_json)) FROM app_settings) '
        'AS ajustes',
        readsFrom: {_base.changeLog, _base.vehicles, _base.appSettings},
      )
      .watchSingle()
      .map((f) {
        final ajustes = jsonDecode(f.read('ajustes')) as Map<String, Object?>;
        final fecha = ajustes[Ajustes.respaldoFecha] as String?;
        final renglon = ajustes[Ajustes.respaldoRenglon] as String?;
        final desde = f.read<int?>('desde');
        return AjustesDeAvisos(
          enTelefono: ajustes[Ajustes.avisosEnTelefono] == 'si',
          respaldo: RecordatorioRespaldo(
            frecuencia:
                FrecuenciaRespaldo.values
                    .asNameMap()[ajustes[Ajustes.respaldoCada]] ??
                FrecuenciaRespaldo.mes,
            hayCambios: f.read<int>('cambios') > int.parse(renglon ?? '0'),
            ultimo: fecha == null ? null : Fecha.leer(fecha),
            desde: desde == null
                ? null
                : Fecha.deInstante(DateTime.fromMillisecondsSinceEpoch(desde)),
          ),
        );
      });

  @override
  Future<void> cambiarFrecuencia(FrecuenciaRespaldo frecuencia) =>
      _ajustes.guardar(Ajustes.respaldoCada, frecuencia.name);

  @override
  Future<void> activarEnTelefono(bool activo) =>
      _ajustes.guardar(Ajustes.avisosEnTelefono, activo ? 'si' : 'no');
}
