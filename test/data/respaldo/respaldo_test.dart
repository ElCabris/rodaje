import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:cryptography/dart.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';
import 'package:path/path.dart' as p;
import 'package:rodaje/data/adjuntos/almacen.dart';
import 'package:rodaje/data/adjuntos/sobre_de_foto.dart';
import 'package:rodaje/data/adjuntos/sin_uso.dart';
import 'package:rodaje/data/db/ajustes.dart';
import 'package:rodaje/data/db/apertura.dart';
import 'package:rodaje/data/db/base.dart';
import 'package:rodaje/data/db/escritura.dart';
import 'package:rodaje/features/settings/domain/respaldo.dart';
import 'package:rodaje/data/respaldo/respaldo.dart';
import 'package:rodaje/data/respaldo/sobre.dart';
import 'package:rodaje/features/expenses/data/gastos_drift.dart';
import 'package:rodaje/features/expenses/domain/gasto.dart';
import 'package:rodaje/features/expenses/domain/revisar_gasto.dart';
import 'package:rodaje/features/garage/data/motos_drift.dart';
import 'package:rodaje/features/garage/domain/moto.dart';
import 'package:rodaje/features/timeline/data/bitacora_drift.dart';

const _kdf = ParametrosKdf(mib: 8, iteraciones: 1);
const _clave = 'contraseña ficticia';

void main() {
  late Directory carpeta;
  late File archivo;
  late BaseRodaje base;

  setUp(() async {
    carpeta = Directory.systemTemp.createTempSync('rodaje_respaldo_');
    archivo = File(p.join(carpeta.path, 'rodaje.db'));
    base = await abrirBase(archivo);
  });
  tearDown(() async {
    await base.close();
    carpeta.deleteSync(recursive: true);
  });

  /// Una moto con un gasto vigente y otro borrado.
  Future<void> llenar(BaseRodaje b, {String apodo = 'La Negra'}) async {
    final escritor = await Escritor.crear(b, dispositivo: 'uno');
    final motos = MotosDrift(b, escritor);
    final bitacora = BitacoraDrift(b, escritor);
    final gastos = GastosDrift(b, escritor);
    final moto = await motos.crear(
      FichaMoto(
        apodo: apodo,
        marca: 'Ficticia',
        modelo: 'Uno "250"\nñandú 🏍',
        capacidadMl: 12000,
      ),
      lecturaM: kmAMetros(10000),
      fecha: Fecha(2026, 3, 1),
    );
    for (final dia in [5, 6]) {
      final borrador = BorradorGasto(
        fecha: Fecha(2026, 3, dia),
        detalle: const Lavada('General'),
        importe: aCentesimas(12000),
      );
      final id = await gastos.guardar(
        moto,
        borrador,
        revisarGasto(
          borrador,
          hoy: Fecha(2026, 3, 10),
          linea: await bitacora.observar(moto).first,
          tableros: await motos.observarTableros(moto).first,
        ),
      );
      if (dia == 6) await bitacora.borrar(id);
    }
  }

  Future<List<String>> apodos(BaseRodaje b) async => [
    for (final v in await b.select(b.vehicles).get()) v.nickname,
  ];

  Set<String> enCarpeta() => {
    for (final f in carpeta.listSync()) p.basename(f.path),
  };

  Future<Uint8List> respaldar({String? contrasena = _clave}) => crearRespaldo(
    base,
    adjuntos: AlmacenDeAdjuntos.junto(archivo),
    contrasena: contrasena,
    kdf: _kdf,
  );

  Future<RestauracionEnArchivo> preparar(
    Uint8List r, {
    String? contrasena = _clave,
    ClaveBase? clave,
  }) => prepararRestauracion(
    r,
    destino: archivo,
    contrasena: contrasena,
    clave: clave,
  );

  Future<void> rechaza<E>(Future<Object?> f) async {
    await expectLater(f, throwsA(isA<E>()));
    expect(enCarpeta(), {'rodaje.db'}, reason: 'no deja archivos temporales');
  }

  test('avisa en qué etapa va, en orden', () async {
    await llenar(base);
    final etapas = <EtapaRespaldo>[];
    final r = await crearRespaldo(
      base,
      adjuntos: AlmacenDeAdjuntos.junto(archivo),
      contrasena: _clave,
      kdf: _kdf,
      alAvanzar: etapas.add,
    );
    expect(etapas, [
      EtapaRespaldo.leer,
      EtapaRespaldo.fotos,
      EtapaRespaldo.cifrar,
      EtapaRespaldo.comprobar,
    ]);

    etapas.clear();
    final lista = await prepararRestauracion(
      r,
      destino: archivo,
      contrasena: _clave,
      alAvanzar: etapas.add,
    );
    lista.descartar();
    expect(etapas, [
      EtapaRespaldo.abrir,
      EtapaRespaldo.cargar,
      EtapaRespaldo.revisar,
    ]);
  });

  test(
    'avisa aunque quien escucha no se pueda llevar a otro isolate',
    () async {
      // Como en la app, donde el aviso arrastra la pantalla entera.
      await llenar(base);
      final noViaja = ReceivePort();
      addTearDown(noViaja.close);
      final vistas = <(EtapaRespaldo, ReceivePort)>[];
      final r = await crearRespaldo(
        base,
        adjuntos: AlmacenDeAdjuntos.junto(archivo),
        contrasena: _clave,
        kdf: _kdf,
        alAvanzar: (e) => vistas.add((e, noViaja)),
      );
      expect(vistas.first.$1, EtapaRespaldo.leer);

      final lista = await prepararRestauracion(
        r,
        destino: archivo,
        contrasena: _clave,
        alAvanzar: (e) => vistas.add((e, noViaja)),
      );
      lista.descartar();
      expect(vistas.last.$1, EtapaRespaldo.revisar);
    },
  );

  test('respaldar, perder los datos y recuperarlos', () async {
    await llenar(base);
    final r = await respaldar();
    final antes = await base.select(base.changeLog).get();

    // Otro teléfono, con otra moto y sus propios ajustes.
    await base.close();
    archivo.deleteSync();
    base = await abrirBase(archivo);
    await llenar(base, apodo: 'Otra');
    await Ajustes(base).guardar(Ajustes.dispositivo, 'dos');

    final lista = await preparar(r);
    expect(lista.resumen.motos, ['La Negra']);
    expect(lista.resumen.registros, 2);
    expect(lista.resumen.desde, Fecha(2026, 3, 1));
    expect(lista.resumen.hasta, Fecha(2026, 3, 5));
    expect(await apodos(base), ['Otra'], reason: 'aún no se ha confirmado');

    final previa = await reemplazarBase(lista, actual: base, archivo: archivo);
    base = await abrirBase(archivo);
    expect(await apodos(base), ['La Negra']);
    expect(await base.select(base.changeLog).get(), antes);
    expect(await base.select(base.entries).get(), hasLength(3));
    final ajustes = Ajustes(base);
    expect(await ajustes.leer(Ajustes.dispositivo), 'dos');
    expect(
      (
        await ajustes.leer(Ajustes.respaldoFecha),
        await ajustes.leer(Ajustes.respaldoRenglon),
      ),
      (
        '${Fecha.deInstante(DateTime.now())}',
        '${await ajustes.ultimoRenglon()}',
      ),
      reason: 'lo restaurado ya está respaldado',
    );

    final copia = await abrirBase(previa);
    expect(await apodos(copia), ['Otra']);
    await copia.close();
    expect(enCarpeta(), {'rodaje.db', 'rodaje.db.antes-de-restaurar'});
  });

  test('lo restaurado se puede seguir editando', () async {
    await llenar(base);
    final lista = await preparar(await respaldar());
    await reemplazarBase(lista, actual: base, archivo: archivo);
    base = await abrirBase(archivo);
    await llenar(base, apodo: 'Segunda');
    expect(await apodos(base), ['La Negra', 'Segunda']);
    final log = await base.select(base.changeLog).get();
    final versiones = [for (final l in log) l.hlc];
    expect(versiones, [...versiones]..sort(), reason: 'el reloj no retrocede');
  });

  test('sin cifrar es un ZIP que se lee sin la app', () async {
    await llenar(base);
    final r = await respaldar(contrasena: null);
    final zip = ZipDecoder().decodeBytes(r);
    final motos = utf8.decode(zip.findFile('data/vehicles.jsonl')!.content);
    expect((jsonDecode(motos) as Map)['nickname'], 'La Negra');
    expect(zip.files.map((f) => f.name), isNot(contains(contains('settings'))));
    final lista = await preparar(r, contrasena: null);
    expect(lista.resumen.motos, ['La Negra']);
    lista.descartar();
    expect(enCarpeta(), {'rodaje.db'});
  });

  group('fotos', () {
    late AlmacenDeAdjuntos almacen;
    setUp(() => almacen = AlmacenDeAdjuntos.junto(archivo));

    /// Una foto en cada registro vigente o borrado. Devuelve sus nombres.
    Future<List<String>> adjuntar() async {
      final escritor = await Escritor.crear(base, dispositivo: 'uno');
      final registros = await (base.select(
        base.entries,
      )..orderBy([(e) => OrderingTerm(expression: e.occurredOn)])).get();
      final nombres = <String>[];
      for (final (i, r) in registros.indexed) {
        final bytes = utf8.encode('foto ficticia $i ' * 200);
        nombres.add(almacen.guardar(bytes));
        await escritor.transaccion(
          (e) => e.insertar(
            base.attachments,
            AttachmentsCompanion.insert(
              id: 'foto$i',
              entryId: Value(r.id),
              sha256: nombres.last,
              mime: 'image/jpeg',
              bytes: bytes.length,
              kind: 'photo',
              createdAt: 0,
              updatedAt: 0,
              hlc: '',
              deviceId: '',
            ),
          ),
        );
      }
      return nombres;
    }

    Set<String> guardadas() => {
      if (almacen.carpeta.existsSync())
        for (final f in almacen.carpeta.listSync()) p.basename(f.path),
    };

    test('viajan con los datos y vuelven a su sitio', () async {
      await llenar(base);
      final [inicial, vigente, _] = await adjuntar();
      final r = await respaldar();
      almacen.borrar();

      final lista = await preparar(r);
      // La del gasto borrado no viaja.
      expect(lista.resumen.fotos, 2);
      expect(lista.resumen.fotosFaltantes, isEmpty);
      expect(guardadas(), isEmpty, reason: 'aún no se ha confirmado');
      await reemplazarBase(lista, actual: base, archivo: archivo);
      base = await abrirBase(archivo);
      expect(guardadas(), {inicial, vigente});
      expect(almacen.leer(vigente), utf8.encode('foto ficticia 1 ' * 200));
      expect(enCarpeta(), {
        'rodaje.db',
        'rodaje.db.antes-de-restaurar',
        'adjuntos',
      });
    });

    test('documentos, multas y fotos de documentos viajan; la foto no se '
        'borra por sin uso', () async {
      await llenar(base);
      final escritor = await Escritor.crear(base, dispositivo: 'uno');
      final moto = (await base.select(base.vehicles).getSingle()).id;
      final bytes = utf8.encode('póliza ficticia ' * 200);
      final sha = almacen.guardar(bytes);
      await escritor.transaccion((e) async {
        await e.insertar(
          base.vehicleDocuments,
          VehicleDocumentsCompanion.insert(
            id: 'd1',
            vehicleId: moto,
            docType: 'soat',
            expiresOn: const Value('2027-03-01'),
            createdAt: 0,
            updatedAt: 0,
            hlc: '',
            deviceId: '',
          ),
        );
        await e.insertar(
          base.attachments,
          AttachmentsCompanion.insert(
            id: 'fd1',
            documentId: const Value('d1'),
            sha256: sha,
            mime: 'image/jpeg',
            bytes: bytes.length,
            kind: 'document',
            createdAt: 0,
            updatedAt: 0,
            hlc: '',
            deviceId: '',
          ),
        );
        await e.insertar(
          base.vehicleFines,
          VehicleFinesCompanion.insert(
            id: 'm1',
            vehicleId: moto,
            issuedOn: '2026-05-01',
            status: const Value('disputed'),
            amountMinor: const Value(60427500),
            createdAt: 0,
            updatedAt: 0,
            hlc: '',
            deviceId: '',
          ),
        );
      });
      await borrarFotosSinUso(base, archivo);
      expect(guardadas(), {sha});

      final r = await respaldar();
      almacen.borrar();
      final lista = await preparar(r);
      expect(lista.resumen.fotos, 1);
      await reemplazarBase(lista, actual: base, archivo: archivo);
      base = await abrirBase(archivo);
      expect(almacen.leer(sha), bytes);
      expect(
        (await base.select(base.vehicleDocuments).getSingle()).expiresOn,
        '2027-03-01',
      );
      final multa = await base.select(base.vehicleFines).getSingle();
      expect((multa.status, multa.amountMinor), ('disputed', 60427500));
      File('${archivo.path}.antes-de-restaurar').deleteSync();
      await borrarFotosSinUso(base, archivo);
      expect(guardadas(), {sha});
    });

    test('al descartar no queda nada', () async {
      await llenar(base);
      await adjuntar();
      final r = await respaldar();
      almacen.borrar();
      (await preparar(r)).descartar();
      expect(enCarpeta(), {'rodaje.db'});
    });

    test('si falta una, se dice cuál y se recupera el resto', () async {
      await llenar(base);
      final [inicial, vigente, _] = await adjuntar();
      almacen.archivo(vigente).deleteSync();
      almacen.archivo(inicial).writeAsStringSync('dañada');
      final lista = await preparar(await respaldar());
      expect(lista.resumen.registros, 2);
      expect(lista.resumen.fotosFaltantes, [
        Fecha(2026, 3, 1),
        Fecha(2026, 3, 5),
      ]);
      lista.descartar();
    });

    test('una foto alterada no impide recuperar los datos', () async {
      await llenar(base);
      final [inicial, vigente, _] = await adjuntar();
      final zip = ZipDecoder().decodeBytes(await respaldar(contrasena: null));
      final nuevo = Archive();
      for (final f in zip.files) {
        nuevo.add(
          ArchiveFile.bytes(
            f.name,
            f.name == 'attachments/$inicial' ? [1, 2, 3] : f.content,
          ),
        );
      }
      final lista = await preparar(
        ZipEncoder().encodeBytes(nuevo),
        contrasena: null,
      );
      expect(lista.resumen.fotosFaltantes, [Fecha(2026, 3, 1)]);
      await reemplazarBase(lista, actual: base, archivo: archivo);
      base = await abrirBase(archivo);
      expect(guardadas(), contains(vigente));
    });

    test(
      'cifradas en el teléfono, viajan legibles y vuelven cifradas',
      () async {
        await llenar(base);
        final [inicial, vigente, _] = await adjuntar();
        final clave = ClaveBase('cd' * 32);
        AlmacenDeAdjuntos.junto(
          archivo,
          clave: clave,
        ).convertir(cifradas: true);

        final r = await crearRespaldo(
          base,
          adjuntos: AlmacenDeAdjuntos.junto(archivo, clave: clave),
          kdf: _kdf,
        );
        // El respaldo lo protege su propia contraseña, no la clave del teléfono.
        final zip = ZipDecoder().decodeBytes(r);
        expect(
          zip.findFile('attachments/$vigente')!.content,
          utf8.encode('foto ficticia 1 ' * 200),
        );

        await base.close();
        archivo.deleteSync();
        almacen.borrar();
        base = await abrirBase(archivo, clave: clave);
        await base.customSelect('SELECT 1').get();
        final lista = await preparar(r, contrasena: null, clave: clave);
        expect(lista.resumen.fotosFaltantes, isEmpty);
        await reemplazarBase(
          lista,
          actual: base,
          archivo: archivo,
          clave: clave,
        );
        base = await abrirBase(archivo, clave: clave);
        final cifrado = AlmacenDeAdjuntos.junto(archivo, clave: clave);
        for (final (i, sha) in [(0, inicial), (1, vigente)]) {
          expect(esFotoCifrada(cifrado.archivo(sha).readAsBytesSync()), isTrue);
          expect(cifrado.leer(sha), utf8.encode('foto ficticia $i ' * 200));
        }
      },
    );

    test('un nombre de foto no puede salirse de su carpeta', () async {
      final zip = ZipDecoder().decodeBytes(await respaldar(contrasena: null));
      final m = jsonDecode(utf8.decode(zip.findFile('manifest.json')!.content));
      (m as Map<String, Object?>)['adjuntos'] = {'../rodaje.db': 3};
      final nuevo = Archive()
        ..add(ArchiveFile.string('manifest.json', jsonEncode(m)))
        ..add(ArchiveFile.string('attachments/../rodaje.db', 'xxx'));
      for (final f in zip.files.where((f) => f.name != 'manifest.json')) {
        nuevo.add(ArchiveFile.bytes(f.name, f.content));
      }
      await expectLater(
        preparar(ZipEncoder().encodeBytes(nuevo), contrasena: null),
        throwsA(isA<RespaldoDanado>()),
      );
      expect(enCarpeta(), {'rodaje.db'});
    });

    test('se borran solo las que no usa ni la copia anterior', () async {
      await llenar(base);
      final [inicial, vigente, borrada] = await adjuntar();
      await borrarFotosSinUso(base, archivo);
      expect(guardadas(), {inicial, vigente});

      // Se restaura un respaldo sin fotos: la copia anterior aún las usa.
      almacen.guardar(utf8.encode('suelta'));
      final otra = await abrirBase(File(p.join(carpeta.path, 'otra.db')));
      final vacio = await crearRespaldo(
        otra,
        adjuntos: almacen,
        contrasena: _clave,
        kdf: _kdf,
      );
      await otra.close();
      await reemplazarBase(
        await preparar(vacio),
        actual: base,
        archivo: archivo,
      );
      base = await abrirBase(archivo);
      await borrarFotosSinUso(base, archivo);
      expect(guardadas(), {inicial, vigente});

      File('${archivo.path}.antes-de-restaurar').deleteSync();
      await borrarFotosSinUso(base, archivo);
      expect(guardadas(), isEmpty);
      expect(borrada, isNotEmpty);
    });
  });

  test('una base vacía también se respalda', () async {
    final lista = await preparar(await respaldar());
    expect(lista.resumen.motos, isEmpty);
    expect(lista.resumen.desde, isNull);
    lista.descartar();
  });

  test('restaura sobre una base cifrada y sigue cifrada', () async {
    await llenar(base);
    final r = await respaldar();
    await base.close();
    archivo.deleteSync();
    final clave = ClaveBase('ab' * 32);
    base = await abrirBase(archivo, clave: clave);
    await base.customSelect('SELECT 1').get();

    final lista = await preparar(r, clave: clave);
    await reemplazarBase(lista, actual: base, archivo: archivo, clave: clave);
    base = await abrirBase(archivo, clave: clave);
    expect(await apodos(base), ['La Negra']);
    final inicio = latin1.decode(archivo.readAsBytesSync().sublist(0, 15));
    expect(inicio, isNot('SQLite format 3'));
  });

  group('no toca nada si', () {
    setUp(() => llenar(base));

    test('falta la contraseña o no es correcta', () async {
      final r = await respaldar();
      await rechaza<FaltaContrasena>(preparar(r, contrasena: null));
      await rechaza<ContrasenaErrada>(preparar(r, contrasena: 'otra'));
      expect(await apodos(base), ['La Negra']);
    });

    test('el archivo no es un respaldo', () async {
      await rechaza<NoEsRespaldo>(preparar(utf8.encode('hola, mundo')));
      await rechaza<NoEsRespaldo>(preparar(Uint8List(0)));
      final zip = Archive()..add(ArchiveFile.string('foto.txt', 'x'));
      await rechaza<NoEsRespaldo>(preparar(ZipEncoder().encodeBytes(zip)));
    });

    test('el ZIP está incompleto', () async {
      final r = await respaldar(contrasena: null);
      await rechaza<RespaldoDanado>(
        preparar(r.sublist(0, r.length ~/ 2), contrasena: null),
      );
    });

    /// Reescribe un respaldo sin cifrar.
    Future<Uint8List> alterar(
      void Function(Map<String, Object?> manifiesto, Map<String, String> datos)
      cambio, {
      bool recalcular = true,
    }) async {
      final zip = ZipDecoder().decodeBytes(await respaldar(contrasena: null));
      final datos = {for (final f in zip.files) f.name: utf8.decode(f.content)};
      final m =
          jsonDecode(datos.remove('manifest.json')!) as Map<String, Object?>;
      cambio(m, datos);
      final nuevo = Archive();
      if (recalcular) {
        final tablas = m['tablas']! as Map<String, Object?>;
        for (final MapEntry(:key, :value) in datos.entries) {
          tablas[p.basenameWithoutExtension(key)] = {
            'filas': '\n'.allMatches(value).length,
            'sha256': _sha(value),
          };
        }
      }
      nuevo.add(ArchiveFile.string('manifest.json', jsonEncode(m)));
      for (final MapEntry(:key, :value) in datos.entries) {
        nuevo.add(ArchiveFile.string(key, value));
      }
      return ZipEncoder().encodeBytes(nuevo);
    }

    Future<void> danado(Uint8List r, String motivo) => rechaza<RespaldoDanado>(
      preparar(r, contrasena: null).onError<RespaldoDanado>((e, _) {
        expect(e.motivo, contains(motivo));
        throw e;
      }),
    );

    test('se cambió un dato sin cuadrar el manifiesto', () async {
      final r = await alterar(recalcular: false, (_, d) {
        d['data/cost_lines.jsonl'] = d['data/cost_lines.jsonl']!.replaceFirst(
          '1200000',
          '1300000',
        );
      });
      await danado(r, 'alterada');
    });

    test('falta una tabla o sobra un archivo', () async {
      await danado(
        await alterar(
          recalcular: false,
          (_, d) => d.remove('data/entries.jsonl'),
        ),
        'falta la tabla entries',
      );
      await danado(
        await alterar(recalcular: false, (_, d) => d['../fuera.txt'] = 'x'),
        'sobra',
      );
    });

    test('una referencia apunta a una moto que no está', () async {
      await danado(
        await alterar((_, d) => d['data/vehicles.jsonl'] = ''),
        'referencias',
      );
    });

    test('una fila rompe una regla de la base', () async {
      final r = await alterar((_, d) {
        d['data/entries.jsonl'] = d['data/entries.jsonl']!.replaceFirst(
          '"kind":"wash"',
          '"kind":"cohete"',
        );
      });
      await danado(r, 'entries no es válida');
    });

    test('una columna no existe en el esquema', () async {
      final r = await alterar((_, d) {
        d['data/vehicles.jsonl'] = d['data/vehicles.jsonl']!.replaceFirst(
          '"nickname"',
          '"nickname) VALUES (1); DROP TABLE entries; --"',
        );
      });
      await danado(r, 'columnas inesperadas');
    });

    test('lo creó una versión más nueva', () async {
      await rechaza<RespaldoMasNuevo>(
        preparar(
          await alterar((m, _) => m['esquema'] = versionEsquema + 1),
          contrasena: null,
        ),
      );
      await rechaza<RespaldoMasNuevo>(
        preparar(await alterar((m, _) => m['formato'] = 3), contrasena: null),
      );
    });
  });

  test('un intento interrumpido no estorba al siguiente', () async {
    await llenar(base);
    final r = await respaldar();
    File('${archivo.path}.restaurando').writeAsStringSync('a medias');
    File('${archivo.path}.restaurando-journal').writeAsStringSync('a medias');
    final lista = await preparar(r);
    expect(lista.resumen.registros, 2);
    lista.descartar();
    expect(enCarpeta(), {'rodaje.db'});
  });

  test('si la copia previa falla, la base actual queda como estaba', () async {
    await llenar(base);
    final lista = await preparar(await respaldar());
    // Una carpeta con ese nombre impide escribir la copia.
    final estorbo = Directory('${archivo.path}.antes-de-restaurar.tmp')
      ..createSync();
    File(p.join(estorbo.path, 'x')).createSync();
    await expectLater(
      reemplazarBase(lista, actual: base, archivo: archivo),
      throwsA(anything),
    );
    base = await abrirBase(archivo);
    expect(await apodos(base), ['La Negra']);
  });

  test('restaura todas las versiones publicadas del esquema', () async {
    final archivos = {
      for (final f in Directory('test/data/respaldo/publicados').listSync())
        p.basenameWithoutExtension(f.path): f as File,
    };
    expect(
      archivos.keys.toSet(),
      {for (var v = 1; v < versionEsquema; v++) 'esquema_v$v'},
      reason: 'guarda uno creado con la app de cada versión',
    );
    for (final f in archivos.values) {
      final lista = await preparar(f.readAsBytesSync());
      expect(lista.resumen.motos, ['La Negra']);
      expect(lista.resumen.registros, 2);
      await reemplazarBase(lista, actual: base, archivo: archivo);
      base = await abrirBase(archivo);
      expect(await base.select(base.procedures).get(), hasLength(35));
      expect(enCarpeta(), {'rodaje.db', 'rodaje.db.antes-de-restaurar'});
      // Migrado y guardado de nuevo, ya es un respaldo de la versión actual.
      (await preparar(await respaldar())).descartar();
    }
  });

  test('el nombre lleva la fecha', () {
    expect(
      nombreRespaldo(DateTime(2026, 12, 21, 23, 50)),
      'respaldo-2026-12-21.bmoto',
    );
  });

  test('la fila sin cambios conserva los decimales', () async {
    final e = await Escritor.crear(base, dispositivo: 'uno');
    await llenar(base);
    final moto = (await base.select(base.vehicles).getSingle()).id;
    await e.transaccion(
      (x) => x.insertar(
        base.vehicleSpecs,
        VehicleSpecsCompanion(
          id: const Value('s'),
          vehicleId: Value(moto),
          specKey: const Value('tire.front_kpa'),
          valueNum: const Value(200.1),
          unit: const Value('kPa'),
          sourceKind: const Value('user'),
          validFrom: const Value('2026-03-01'),
        ),
      ),
    );
    final lista = await preparar(await respaldar());
    await reemplazarBase(lista, actual: base, archivo: archivo);
    base = await abrirBase(archivo);
    final specs = await base.select(base.vehicleSpecs).get();
    expect(specs.map((s) => s.valueNum), containsAll([200.1, 12000.0]));
  });
}

String _sha(String texto) => [
  for (final b in const DartSha256().hashSync(utf8.encode(texto)).bytes)
    b.toRadixString(16).padLeft(2, '0'),
].join();
