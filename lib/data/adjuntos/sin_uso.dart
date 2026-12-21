import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart';

import '../db/apertura.dart';
import '../db/base.dart';
import 'almacen.dart';

/// Borra las fotos que ya no usa [base], abierta desde [archivo], ni la copia
/// que queda al restaurar un respaldo.
///
/// Si algo falla no borra nada: sobrar una foto es mejor que perderla.
Future<void> borrarFotosSinUso(
  BaseRodaje base,
  File archivo, {
  ClaveBase? clave,
}) async {
  final almacen = AlmacenDeAdjuntos.junto(archivo);
  if (!almacen.carpeta.existsSync()) return;
  try {
    final usadas = {
      for (final f in await base.customSelect(consultaAdjuntosVigentes).get())
        f.read<String>('sha256'),
    };
    final copia = File('${archivo.path}.antes-de-restaurar');
    if (copia.existsSync()) {
      final db = sqlite3.open(copia.path, mode: OpenMode.readOnly);
      try {
        configurarConexion(db, clave?.hex);
        for (final f in db.select(consultaAdjuntosVigentes)) {
          usadas.add(f['sha256'] as String);
        }
      } finally {
        db.close();
      }
    }
    almacen.conservarSolo(usadas);
  } on Object catch (e) {
    debugPrint('No se revisaron las fotos sin uso: $e');
  }
}
