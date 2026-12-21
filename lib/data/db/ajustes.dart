import 'dart:convert';

import 'package:motor/motor.dart';

import 'base.dart';

/// Preferencias de este teléfono. No se auditan, ni se sincronizan, ni van en
/// los respaldos: la moto elegida aquí no tiene por qué serlo en otro.
final class Ajustes {
  Ajustes(this._base);
  final BaseRodaje _base;

  static const motoActiva = 'moto_activa';
  static const dispositivo = 'dispositivo';
  static const avisosEnTelefono = 'avisos_en_telefono';
  static const respaldoCada = 'respaldo_cada';

  /// Día del último respaldo y último renglón de `change_log` que incluía.
  static const respaldoFecha = 'respaldo_fecha';
  static const respaldoRenglon = 'respaldo_renglon';

  Stream<String?> observar(String clave) =>
      (_base.select(_base.appSettings)..where((a) => a.key.equals(clave)))
          .watchSingleOrNull()
          .map((a) => a == null ? null : jsonDecode(a.valueJson) as String?);

  Future<String?> leer(String clave) => observar(clave).first;

  Future<void> guardar(String clave, String valor) => _base
      .into(_base.appSettings)
      .insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: clave, valueJson: jsonEncode(valor)),
      );

  Future<int> ultimoRenglon() async =>
      (await _base
              .customSelect('SELECT coalesce(max(seq), 0) AS n FROM change_log')
              .getSingle())
          .read('n');

  Future<void> anotarRespaldo(Fecha fecha, {required int hasta}) =>
      _base.transaction(() async {
        await guardar(respaldoFecha, '$fecha');
        await guardar(respaldoRenglon, '$hasta');
      });
}
