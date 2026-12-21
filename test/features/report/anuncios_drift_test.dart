import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/features/garage/data/motos_drift.dart';
import 'package:rodaje/features/garage/domain/moto.dart';
import 'package:rodaje/features/report/data/anuncios_drift.dart';
import 'package:rodaje/features/report/domain/anuncios.dart';

import '../../apoyo/base_de_prueba.dart';

/// Precios ficticios, en centésimas.
DatosAnuncio _anuncio(
  Fecha el,
  int pesos, {
  String fuente = 'Feria ficticia',
}) => DatosAnuncio(
  vistoEl: el,
  precio: pesos * 100,
  fuente: fuente,
  anio: 2022,
  odometroM: kmAMetros(20000),
);

void main() {
  late BaseDePrueba p;
  late AnunciosDrift anuncios;
  late String moto;
  final hoy = Fecha(2026, 12, 21);

  setUp(() async {
    p = await BaseDePrueba.abrir();
    anuncios = AnunciosDrift(
      p.base,
      p.escritor,
      ahora: () => DateTime(2026, 12, 21, 10),
    );
    moto = await MotosDrift(p.base, p.escritor).crear(
      const FichaMoto(apodo: 'La Negra', marca: 'Ficticia', modelo: 'Uno'),
      lecturaM: kmAMetros(10000),
      fecha: Fecha(2026, 3, 1),
    );
  });

  test(
    'anota, corrige y borra con deshacer, del más reciente al más antiguo',
    () async {
      final viejo = await anuncios.agregar(
        moto,
        _anuncio(Fecha(2026, 10, 1), 8800000),
      );
      final nuevo = await anuncios.agregar(
        moto,
        _anuncio(Fecha(2026, 12, 1), 8500000, fuente: '  Feria ficticia  '),
      );
      var lista = await anuncios.observar(moto).first;
      expect([for (final a in lista) a.id], [nuevo, viejo]);
      expect(lista.first.fuente, 'Feria ficticia');
      expect(lista.first.odometroM, kmAMetros(20000));

      final deshacer = await anuncios.corregir(
        viejo,
        _anuncio(Fecha(2026, 10, 1), 8700000),
      );
      lista = await anuncios.observar(moto).first;
      expect(lista.last.precio, 870000000);
      await deshacer();
      lista = await anuncios.observar(moto).first;
      expect(lista.last.precio, 880000000);

      final devolver = await anuncios.borrar(nuevo);
      expect(await anuncios.observar(moto).first, hasLength(1));
      await devolver();
      expect(await anuncios.observar(moto).first, hasLength(2));

      final log = await p.base.select(p.base.changeLog).get();
      expect(
        log.where((r) => r.tableName$ == 'market_comparables').map((r) => r.op),
        ['insert', 'insert', 'update', 'update', 'delete', 'restore'],
      );
    },
  );

  test('rechaza un anuncio sin precio, sin fuente o del futuro', () async {
    final malo = DatosAnuncio(
      vistoEl: hoy.masDias(1),
      precio: 0,
      fuente: ' ',
      anio: 1800,
    );
    expect(malo.errores(hoy), {
      ErrorAnuncio.precio,
      ErrorAnuncio.fuente,
      ErrorAnuncio.futuro,
      ErrorAnuncio.anio,
    });
    await expectLater(anuncios.agregar(moto, malo), throwsArgumentError);
    expect(await anuncios.observar(moto).first, isEmpty);
  });

  test(
    'los ajustes declarados se guardan en orden y se pueden deshacer',
    () async {
      expect(await anuncios.observarAjustes(moto).first, isEmpty);
      const ajustes = [
        Ajuste('Llanta trasera por cambiar', -5),
        Ajuste('Maletero', 3),
      ];
      await anuncios.guardarAjustes(moto, ajustes);
      expect(await anuncios.observarAjustes(moto).first, ajustes);

      final deshacer = await anuncios.guardarAjustes(moto, const []);
      expect(await anuncios.observarAjustes(moto).first, isEmpty);
      await deshacer();
      expect(await anuncios.observarAjustes(moto).first, ajustes);

      await expectLater(
        anuncios.guardarAjustes(moto, const [Ajuste('Demasiado', 60)]),
        throwsArgumentError,
      );
      await expectLater(
        anuncios.guardarAjustes(moto, const [Ajuste('', -5)]),
        throwsArgumentError,
      );
    },
  );
}
