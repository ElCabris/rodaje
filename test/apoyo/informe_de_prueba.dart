import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/composicion.dart';
import 'package:rodaje/data/db/datos_de_moto.dart';
import 'package:rodaje/data/pdf/informe_pdf.dart';
import 'package:rodaje/features/fuel/domain/revisar.dart';
import 'package:rodaje/features/fuel/domain/tanqueada.dart';
import 'package:rodaje/features/maintenance/domain/falla.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/maintenance/domain/revisar_intervencion.dart';
import 'package:rodaje/features/report/domain/anuncios.dart';
import 'package:rodaje/features/report/domain/informe.dart';
import 'package:rodaje/l10n/textos.g.dart';

import 'base_de_prueba.dart';
import 'fotos_de_prueba.dart';
import 'texto_pdf.dart';

/// De lo que se guarda en la base al PDF, por el mismo camino que la app.
final class InformeDePrueba {
  InformeDePrueba._(this.base, this._entorno, this._c);

  static final hoy = Fecha(2026, 12, 21);

  static Future<InformeDePrueba> abrir() async {
    final base = await BaseDePrueba.abrir();
    await base.conMoto();
    final entorno = await Entorno.abrir(base.base);
    final c = ProviderContainer(
      overrides: [
        entornoProvider.overrideWith((_) => entorno),
        hoyProvider.overrideWithValue(() => hoy),
        fotosProvider.overrideWithValue(FotosDePrueba()),
      ],
    );
    addTearDown(c.dispose);
    // Sin quien los escuche, los providers se pausan y no ven los cambios.
    c.listen(datosInformeProvider, (_, _) {});
    return InformeDePrueba._(base, entorno, c);
  }

  final BaseDePrueba base;
  final Entorno _entorno;
  final ProviderContainer _c;

  /// Los datos cuando cumplen [listo]: los cambios de la base tardan un poco.
  Future<DatosInforme> datos([bool Function(DatosInforme)? listo]) async {
    for (var i = 0; i < 300; i++) {
      final d = _c.read(datosInformeProvider);
      if (d != null && (listo?.call(d) ?? true)) return d;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    throw StateError('Los datos del informe no cargaron');
  }

  Future<void> mantenimiento(BorradorIntervencion b) async {
    final d = await datos();
    await _entorno.taller.guardar(
      'v1',
      b,
      revisarIntervencion(b, hoy: hoy, linea: d.linea, tableros: d.tableros),
    );
    await datos((x) => x.mantenimientos.length > d.mantenimientos.length);
  }

  Future<void> ponerCapacidad(int ml) async {
    await base.escritor.transaccion(
      (e) => guardarDato(
        e,
        base.base,
        motoId: 'v1',
        clave: 'fuel.tank_capacity_ml',
        valor: ml,
        desde: Fecha(2026, 3, 1),
      ),
    );
    await datos((x) => x.moto.capacidadMl == ml);
  }

  Future<void> tanqueo(BorradorTanqueada b) async {
    final d = await datos();
    await _entorno.combustible.guardar(
      'v1',
      b,
      revisarTanqueada(
        b,
        hoy: hoy,
        linea: d.linea,
        tableros: d.tableros,
        previas: d.tanqueadas,
        capacidadMl: d.moto.capacidadMl,
      ),
    );
    await datos((x) => x.tanqueadas.length > d.tanqueadas.length);
  }

  Future<void> falla(BorradorFalla b) async {
    final d = await datos();
    await _entorno.fallas.guardar(
      'v1',
      b,
      revisarFalla(b, hoy: hoy, linea: d.linea, tableros: d.tableros),
    );
    await datos((x) => x.fallas.length > d.fallas.length);
  }

  Future<void> anuncio(int pesos) async {
    final d = await datos();
    await _entorno.anuncios.agregar(
      'v1',
      DatosAnuncio(
        vistoEl: Fecha(2026, 12, 1),
        precio: aCentesimas(pesos),
        fuente: 'FUENTE-OCULTA',
      ),
    );
    await datos((x) => x.anuncios.length > d.anuncios.length);
  }

  /// El texto del PDF que se comparte.
  Future<String> pdf([SeleccionInforme s = const SeleccionInforme()]) async =>
      textoDelPdf(
        await generarInformePdf(
          armarInforme(await datos(_alDia), s, hoy: hoy),
          lookupTextos(const Locale('es')),
        ),
      );

  /// La línea de tiempo y los detalles llegan por consultas distintas.
  static bool _alDia(DatosInforme d) =>
      d.linea.where((r) => d.mantenimientos.containsKey(r.id)).length ==
      d.mantenimientos.length;
}
