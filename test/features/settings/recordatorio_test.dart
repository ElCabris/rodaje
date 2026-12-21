import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/data/db/ajustes.dart';
import 'package:rodaje/features/settings/data/avisos_drift.dart';
import 'package:rodaje/features/settings/domain/recordatorio.dart';

import '../../apoyo/base_de_prueba.dart';

void main() {
  final hoy = Fecha(2026, 12, 21);

  RecordatorioRespaldo con({
    FrecuenciaRespaldo cada = FrecuenciaRespaldo.mes,
    Fecha? ultimo,
    Fecha? desde,
    bool hayCambios = true,
  }) => RecordatorioRespaldo(
    frecuencia: cada,
    ultimo: ultimo,
    desde: desde,
    hayCambios: hayCambios,
  );

  test('sin respaldos cuenta desde que se empezó a usar la app', () {
    final r = con(desde: Fecha(2026, 12, 1));
    expect(r.vence, Fecha(2026, 12, 31));
    expect(r.atrasado(hoy), isFalse);
    expect(r.proximoAviso(hoy), Fecha(2026, 12, 31));
  });

  test('vencido insiste cada semana, nunca el mismo día', () {
    final r = con(ultimo: Fecha(2026, 11, 14), desde: Fecha(2020, 1, 1));
    expect(r.vence, Fecha(2026, 12, 14));
    expect(r.atrasado(hoy), isTrue);
    expect(r.proximoAviso(hoy), Fecha(2026, 12, 28));
    expect(r.proximoAviso(Fecha(2026, 12, 20)), hoy);
  });

  test('no molesta sin motos, sin cambios o si se desactivó', () {
    for (final r in [
      con(),
      con(ultimo: Fecha(2025, 1, 1), hayCambios: false),
      con(ultimo: Fecha(2025, 1, 1), cada: FrecuenciaRespaldo.nunca),
    ]) {
      expect(r.atrasado(hoy), isFalse);
      expect(r.proximoAviso(hoy), isNull);
    }
  });

  test('sabe si hay algo nuevo desde el último respaldo', () async {
    final p = await BaseDePrueba.abrir();
    final ajustes = Ajustes(p.base);
    final avisos = AvisosDrift(p.base);
    expect((await avisos.observar().first).respaldo.hayCambios, isFalse);

    await p.conMoto();
    final sin = (await avisos.observar().first).respaldo;
    expect((sin.hayCambios, sin.ultimo), (true, null));
    expect(sin.desde, Fecha.deInstante(DateTime.now()));

    await ajustes.anotarRespaldo(hoy, hasta: await ajustes.ultimoRenglon());
    final al = (await avisos.observar().first).respaldo;
    expect((al.hayCambios, al.ultimo), (false, hoy));

    await avisos.cambiarFrecuencia(FrecuenciaRespaldo.semana);
    await avisos.activarEnTelefono(true);
    await p.escritor.transaccion((e) => e.borrar(p.base.vehicles, 'v1'));
    final despues = await avisos.observar().first;
    expect(despues.enTelefono, isTrue);
    expect(despues.respaldo.frecuencia, FrecuenciaRespaldo.semana);
    expect(despues.respaldo.hayCambios, isTrue);
  });
}
