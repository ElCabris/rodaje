import 'dart:convert';

import 'base.dart';

/// Preferencias de este teléfono. No se auditan, ni se sincronizan, ni van en
/// los respaldos: la moto elegida aquí no tiene por qué serlo en otro.
final class Ajustes {
  Ajustes(this._base);
  final BaseRodaje _base;

  static const motoActiva = 'moto_activa';
  static const dispositivo = 'dispositivo';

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
}
