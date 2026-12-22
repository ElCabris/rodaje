import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/core/fotos.dart';
import 'package:rodaje/data/adjuntos/almacen.dart';
import 'package:rodaje/data/adjuntos/fotos_del_telefono.dart';
import 'package:rodaje/data/db/apertura.dart';
import 'package:rodaje/features/garage/data/motos_drift.dart';
import 'package:rodaje/features/maintenance/data/taller_drift.dart';
import 'package:rodaje/features/maintenance/domain/intervencion.dart';
import 'package:rodaje/features/maintenance/domain/revisar_intervencion.dart';
import 'package:rodaje/features/report/data/fotos_de_moto_drift.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';
import 'package:rodaje/features/timeline/domain/registro.dart';

import '../../apoyo/base_de_prueba.dart';
import '../../apoyo/fotos_de_prueba.dart';

void main() {
  late BaseDePrueba p;
  late TallerDrift taller;
  late BitacoraDrift bitacora;
  late Directory carpeta;
  late FotosDeMotoDrift fotos;

  setUp(() async {
    p = await BaseDePrueba.abrir();
    await p.conMoto();
    taller = TallerDrift(p.base, p.escritor);
    bitacora = BitacoraDrift(p.base, p.escritor);
    carpeta = await Directory.systemTemp.createTemp('fotos');
    addTearDown(() => carpeta.delete(recursive: true));
    fotos = FotosDeMotoDrift(p.base, FotosDePrueba()..carpeta = carpeta);
  });

  Foto foto(String letra, {bool factura = false}) => Foto(
    sha256: letra * 64,
    mime: 'image/jpeg',
    bytes: 10,
    esFactura: factura,
  );

  Future<String> servicio(int mes, List<Foto> conFotos) async {
    final b = BorradorIntervencion(
      fecha: Fecha(2026, mes, 2),
      descripcion: 'Revisión ficticia',
      fotos: conFotos,
    );
    final r = revisarIntervencion(
      b,
      hoy: Fecha(2026, 12, 21),
      linea: await bitacora.observar('v1').first,
      tableros: await MotosDrift(
        p.base,
        p.escritor,
      ).observarTableros('v1').first,
    );
    return taller.guardar('v1', b, r);
  }

  test(
    'de la más reciente a la más antigua, sin repetir ni borradas',
    () async {
      await servicio(3, [foto('a', factura: true), foto('b')]);
      final mayo = await servicio(5, [foto('b'), foto('c')]);
      final julio = await servicio(7, [foto('d')]);
      await bitacora.borrar(julio);

      final lista = await fotos.observar('v1').first;
      expect(
        [for (final f in lista) (f.sha256[0], f.fecha.mes, f.esFactura)],
        [('b', 5, false), ('c', 5, false), ('a', 3, true)],
      );
      expect(lista.first.tipo, TipoRegistro.mantenimiento);

      await bitacora.borrar(mayo);
      expect(
        [for (final f in await fotos.observar('v1').first) f.sha256[0]],
        ['a', 'b'],
      );
    },
  );

  test('lee el archivo, o null si ya no está', () async {
    await File('${carpeta.path}/${'a' * 64}').writeAsBytes([1, 2, 3]);
    expect(await fotos.leer('a' * 64), [1, 2, 3]);
    expect(await fotos.leer('z' * 64), isNull);
  });

  test('con las fotos cifradas, el PDF recibe la foto en claro', () async {
    final almacen = AlmacenDeAdjuntos(carpeta, clave: ClaveBase('9f' * 32));
    final bytes = utf8.encode('foto ficticia ' * 40);
    final sha = almacen.guardar(bytes);
    expect(almacen.archivo(sha).readAsBytesSync(), isNot(bytes));
    final delTelefono = FotosDeMotoDrift(
      p.base,
      FotosDelTelefono(() async => almacen),
    );
    expect(await delTelefono.leer(sha), bytes);
  });
}
