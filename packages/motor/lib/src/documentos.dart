import 'fecha.dart';

/// Un documento que vence y se renueva, como el SOAT en Colombia.
///
/// Es un dato de un [PerfilRegional]: el motor no sabe de ningún país.
final class TipoDocumento {
  const TipoDocumento({
    required this.codigo,
    required this.nombre,
    required this.nombreLargo,
    required this.categoria,
    this.vigenciaMeses,
  });

  /// Lo que se guarda en la base: `soat`, `rtm`…
  final String codigo;

  /// Como lo dice la gente: «SOAT», «Tecnomecánica».
  final String nombre;
  final String nombreLargo;

  /// Código de la categoría de gasto donde va lo que se paga por él.
  final String categoria;

  /// Lo que suele durar, para proponer el vencimiento. `null` si no se sabe.
  final int? vigenciaMeses;
}

/// Lo que cambia de un país a otro: moneda y documentos periódicos.
final class PerfilRegional {
  const PerfilRegional({
    required this.pais,
    required this.moneda,
    required this.documentos,
  });

  /// ISO 3166-1 alfa-2.
  final String pais;

  /// ISO 4217.
  final String moneda;
  final List<TipoDocumento> documentos;

  TipoDocumento? documento(String codigo) {
    for (final d in documentos) {
      if (d.codigo == codigo) return d;
    }
    return null;
  }
}

/// El documento que el usuario nombra a su gusto. Va en cualquier país.
const codigoDocumentoPropio = 'custom';

/// Colombia, el país para el que nació la app.
const perfilColombia = PerfilRegional(
  pais: 'CO',
  moneda: 'COP',
  documentos: [
    TipoDocumento(
      codigo: 'soat',
      nombre: 'SOAT',
      nombreLargo: 'Seguro obligatorio de accidentes de tránsito',
      categoria: 'insurance',
      vigenciaMeses: 12,
    ),
    TipoDocumento(
      codigo: 'rtm',
      nombre: 'Tecnomecánica',
      nombreLargo: 'Revisión técnico-mecánica y de emisiones contaminantes',
      categoria: 'inspection',
      vigenciaMeses: 12,
    ),
  ],
);

/// Último día que cubre un documento que empieza en [desde] y dura [meses]: el
/// día antes del aniversario. Si ese día no existe, como el 29 de febrero, el
/// aniversario es el primero del mes siguiente.
Fecha vencimientoPropuesto(Fecha desde, int meses) {
  final aniversario = desde.masMeses(meses);
  return aniversario.dia == desde.dia ? aniversario.masDias(-1) : aniversario;
}

enum EstadoVigencia { vigente, proximo, vencido, sinBase }

/// Días antes del vencimiento en que un documento pasa a [EstadoVigencia.proximo].
const margenVigenciaDias = 30;

/// Lo que dice un documento: desde cuándo y hasta qué día, incluido.
typedef PeriodoDocumento = ({Fecha? desde, Fecha? vence});

final class Vigencia {
  const Vigencia(this.estado, {this.vence, this.diasRestantes, this.empieza});

  static const sinBase = Vigencia(EstadoVigencia.sinBase);

  final EstadoVigencia estado;

  /// Último día cubierto sin interrupción desde hoy, o el último que se cubrió.
  final Fecha? vence;

  /// 0 si vence hoy; negativo, los días que lleva vencido.
  final int? diasRestantes;

  /// Si hoy no hay cobertura pero ya se registró la siguiente: cuándo empieza.
  final Fecha? empieza;

  @override
  bool operator ==(Object other) =>
      other is Vigencia &&
      other.estado == estado &&
      other.vence == vence &&
      other.diasRestantes == diasRestantes &&
      other.empieza == empieza;

  @override
  int get hashCode => Object.hash(estado, vence, diasRestantes, empieza);

  @override
  String toString() =>
      'Vigencia(${estado.name}, vence: $vence, días: $diasRestantes, '
      'empieza: $empieza)';
}

/// Estado de un documento según sus renovaciones, en el día civil [hoy].
///
/// Manda la última renovación que ya empezó: una anterior no cuenta aunque diga
/// otra cosa. Una que empieza después de hoy solo alarga la cobertura si llega
/// sin hueco; si deja uno, hoy sigue vencido.
Vigencia vigenciaDe(
  Iterable<PeriodoDocumento> renovaciones,
  Fecha hoy, {
  int margenDias = margenVigenciaDias,
}) {
  final conFecha = [
    for (final r in renovaciones)
      if (r.vence != null) (desde: r.desde, vence: r.vence!),
  ];
  if (conFecha.isEmpty) return Vigencia.sinBase;
  // Sin fecha de inicio se sabe solo hasta cuándo cubre: ese día la ordena.
  Fecha inicio(({Fecha? desde, Fecha vence}) r) => r.desde ?? r.vence;
  conFecha.sort((a, b) {
    final c = inicio(a).compareTo(inicio(b));
    return c != 0 ? c : a.vence.compareTo(b.vence);
  });
  bool empezo(({Fecha? desde, Fecha vence}) r) =>
      r.desde == null || r.desde! <= hoy;
  final actual = conFecha.lastIndexWhere(empezo);
  if (actual < 0) {
    return Vigencia(EstadoVigencia.vencido, empieza: conFecha.first.desde);
  }
  var vence = conFecha[actual].vence;
  var siguiente = actual + 1;
  while (siguiente < conFecha.length &&
      conFecha[siguiente].desde! <= vence.masDias(1)) {
    vence = conFecha[siguiente].vence;
    siguiente++;
  }
  final dias = hoy.diasHasta(vence);
  if (dias < 0) {
    return Vigencia(
      EstadoVigencia.vencido,
      vence: vence,
      diasRestantes: dias,
      empieza: siguiente < conFecha.length ? conFecha[siguiente].desde : null,
    );
  }
  return Vigencia(
    dias <= margenDias ? EstadoVigencia.proximo : EstadoVigencia.vigente,
    vence: vence,
    diasRestantes: dias,
  );
}

enum EstadoMulta { pendiente, pagada, impugnada, anulada }

/// Lo que se debe por multas. Lo pagado ya está en los gastos y aquí no suma.
final class ResumenMultas {
  const ResumenMultas({
    required this.registradas,
    required this.pendientes,
    required this.totalPendiente,
    required this.pendientesSinValor,
    required this.impugnadas,
  });

  final int registradas;
  final int pendientes;

  /// Centésimas.
  final int totalPendiente;

  /// Pendientes de las que no se anotó el valor: no suman en [totalPendiente].
  final int pendientesSinValor;
  final int impugnadas;

  bool get sinMultas => registradas == 0;
  bool get hayPendientes => pendientes > 0;
}

ResumenMultas resumirMultas(
  Iterable<({EstadoMulta estado, int? valor})> multas,
) {
  var registradas = 0, pendientes = 0, total = 0, sinValor = 0, impugnadas = 0;
  for (final m in multas) {
    registradas++;
    switch (m.estado) {
      case EstadoMulta.pendiente:
        pendientes++;
        if (m.valor case final v?) {
          total += v;
        } else {
          sinValor++;
        }
      case EstadoMulta.impugnada:
        impugnadas++;
      case EstadoMulta.pagada || EstadoMulta.anulada:
        break;
    }
  }
  return ResumenMultas(
    registradas: registradas,
    pendientes: pendientes,
    totalPendiente: total,
    pendientesSinValor: sinValor,
    impugnadas: impugnadas,
  );
}
