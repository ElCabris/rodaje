import 'package:rodaje/data/db/apertura.dart';
import 'package:rodaje/data/db/llavero.dart';

/// Un almacén seguro en memoria.
final class LlaveroDePrueba implements Llavero {
  LlaveroDePrueba({this.disponible = true});

  @override
  final bool disponible;
  ClaveBase? guardada;

  @override
  Future<ClaveBase?> leer() async => guardada;

  @override
  Future<void> guardar(ClaveBase clave) async => guardada = clave;

  @override
  Future<void> borrar() async => guardada = null;
}
