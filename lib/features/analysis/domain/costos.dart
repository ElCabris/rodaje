import 'package:motor/motor.dart';

import '../../timeline/domain/registro.dart';

/// Contra qué se compara un periodo.
enum Contra { anterior, anioPasado }

/// Lo que se eligió ver en «Costo por km».
final class ConsultaCostos {
  const ConsultaCostos({
    this.rango = Rango.trimestre,
    this.atras = 0,
    this.base = BaseCosto.causado,
    this.contra = Contra.anterior,
    this.categoriasExcluidas = const {},
    this.recurrentes = true,
    this.extraordinarios = true,
  });

  /// `null`: desde el primer registro. Entonces no hay con qué comparar.
  final Rango? rango;

  /// Cuántos periodos hacia atrás. 0 es el que está en curso.
  final int atras;
  final BaseCosto base;
  final Contra contra;
  final Set<String> categoriasExcluidas;
  final bool recurrentes;
  final bool extraordinarios;

  FiltroCostos filtro(Set<GrupoCosto> grupos) => FiltroCostos(
    grupos: grupos,
    categoriasExcluidas: categoriasExcluidas,
    recurrentes: recurrentes,
    extraordinarios: extraordinarios,
  );
}

final class AnalisisCostos {
  const AnalisisCostos({
    required this.periodo,
    required this.enCurso,
    required this.operativo,
    required this.propiedad,
    required this.hayAnterior,
    this.otro,
    this.comparacion,
  });

  /// Lo que se analiza. Si está en curso, hasta hoy.
  final Periodo periodo;
  final bool enCurso;

  /// Combustible, mantenimiento y operación.
  final CostoDePeriodo operativo;

  /// SOAT, impuestos y accesorios: van aparte y no suman en [operativo].
  final CostoDePeriodo propiedad;

  /// Si antes de este periodo hay algo registrado.
  final bool hayAnterior;

  /// Con qué se comparó. `null` si no aplica.
  final Periodo? otro;
  final ComparacionCostos? comparacion;
}

/// `null` si la moto no tiene ningún registro.
AnalisisCostos? analizarCostos(
  ConsultaCostos c, {
  required List<LineaCosto> lineas,
  required List<Registro> linea,
  required Fecha hoy,
}) {
  final primero = linea.firstOrNull?.fecha;
  if (primero == null) return null;
  final puntos = linea.puntos;
  CostoDePeriodo costo(Periodo p, Set<GrupoCosto> grupos) =>
      costoDePeriodo(lineas, puntos, p, base: c.base, filtro: c.filtro(grupos));

  final Periodo periodo;
  final bool enCurso;
  Periodo? otro;
  if (c.rango case final rango?) {
    final entero = rango.que(
      rango.que(hoy).desde.masMeses(-rango.meses * c.atras),
    );
    final (:actual, :anterior) = periodosComparables(
      entero,
      mesesAtras: c.contra == Contra.anterior ? rango.meses : 12,
      hoy: hoy,
    );
    periodo = actual;
    enCurso = entero.contiene(hoy);
    // Antes del primer registro no hay nada con qué comparar.
    if (anterior.hasta > primero) otro = anterior;
  } else {
    periodo = Periodo(primero, hoy.masDias(1));
    enCurso = true;
  }
  final operativo = costo(periodo, gruposOperativos);
  return AnalisisCostos(
    periodo: periodo,
    enCurso: enCurso,
    operativo: operativo,
    propiedad: costo(periodo, const {GrupoCosto.propiedad}),
    hayAnterior: c.rango != null && periodo.desde > primero,
    otro: otro,
    comparacion: otro == null
        ? null
        : ComparacionCostos(operativo, costo(otro, gruposOperativos)),
  );
}
