import 'dart:async';

import 'package:rodaje/core/avisos.dart';

/// Guarda lo que se habría programado en el teléfono.
final class AvisadorDePrueba implements Avisador {
  final _tocados = StreamController<String>.broadcast();
  var permiso = true;
  var preguntas = 0;
  List<Aviso> programados = const [];

  void tocar(String ruta) => _tocados.add(ruta);

  @override
  Stream<String> get tocados => _tocados.stream;

  @override
  Future<bool> permitido() async => permiso;

  @override
  Future<bool> pedirPermiso() async {
    preguntas++;
    return permiso;
  }

  @override
  Future<void> programar(List<Aviso> avisos) async => programados = avisos;
}
