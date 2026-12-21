import 'package:motor/motor.dart';

import '../core/formato.dart';
import '../features/analysis/domain/alertas.dart';
import '../features/maintenance/domain/intervencion.dart';
import 'textos.g.dart';
import 'textos_taller.dart';

String textoNivel(Textos t, Nivel n) => switch (n) {
  Nivel.informativo => t.nivelInformativo,
  Nivel.advertencia => t.nivelAdvertencia,
  Nivel.prioritaria => t.nivelPrioritaria,
};

String textoEstado(Textos t, AlertaDeMoto a) => switch (a.estado) {
  EstadoAlerta.nueva => t.estadoNueva,
  EstadoAlerta.confirmada =>
    a.vigente ? t.estadoConfirmada : t.estadoConfirmadaPasada,
  EstadoAlerta.descartada => switch (a.guardada.razon) {
    null => t.estadoDescartada,
    final r => t.estadoDescartadaPor(textoRazon(t, r)),
  },
  EstadoAlerta.resuelta => t.estadoResuelta,
  EstadoAlerta.obsoleta => t.estadoObsoleta,
};

String textoRazon(Textos t, RazonDescarte r) => switch (r) {
  RazonDescarte.trafico => t.razonTrafico,
  RazonDescarte.terreno => t.razonTerreno,
  RazonDescarte.clima => t.razonClima,
  RazonDescarte.carga => t.razonCarga,
  RazonDescarte.registroErrado => t.razonRegistroErrado,
  RazonDescarte.otra => t.razonOtra,
};

/// Lo que se cambió: un procedimiento por su código o su id, o un repuesto por
/// su clave.
String _pieza(Textos t, String clave, List<Procedimiento> procedimientos) {
  for (final p in procedimientos) {
    if (p.id == clave) return textoProcedimiento(t, p);
  }
  for (final p in procedimientos) {
    if (p.codigo == clave && p.accion == Accion.reemplazar) return p.nombre;
  }
  final s = clave.replaceAll('-', ' ');
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

Fecha _mesDe(Alerta a) {
  final [anio, mes] = a.huella
      .split(':')
      .last
      .split('-')
      .map(int.parse)
      .toList();
  return Fecha(anio, mes, 1);
}

String textoTituloAlerta(
  Textos t,
  Alerta a,
  List<Procedimiento> procedimientos,
) => switch (a.regla) {
  'consumo.pico' => t.alertaPico,
  'consumo.tendencia' => t.alertaTendencia,
  'pieza.reincidente' => t.alertaPieza(
    _pieza(t, a.componentes.first, procedimientos),
  ),
  'correctivos.frecuencia' => t.alertaCorrectivos,
  'mantenimiento.omitido' => t.alertaOmitido(
    _pieza(t, a.componentes.first, procedimientos),
  ),
  'gasto.mensual' => t.alertaGasto(Formato.mes(_mesDe(a))),
  _ => a.regla,
};

String _pct(num fraccion) => '${(fraccion * 100).round()} %';
String _probabilidad(num p) => '${Formato.numero(p * 100, decimales: 1)} %';
String _kmPorGalon(num l100) =>
    Formato.numero(mlPorGalon / (10 * l100), decimales: 1);

/// Qué se detectó, con las cifras con que se calculó.
List<String> textoDetectado(Textos t, Alerta a) {
  final c = a.calculo;
  num v(String clave) => c[clave] ?? 0;
  int n(String clave) => v(clave).round();
  return switch (a.regla) {
    'consumo.pico' => [
      t.detectadoPico(
        _kmPorGalon(v('observado_l100')),
        _kmPorGalon(v('mediana_l100')),
        _pct(v('delta')),
      ),
      t.tanquesSeguidos(n('seguidas')),
      t.comparadoConTanques(n('n_base')),
    ],
    'consumo.tendencia' => [
      t.detectadoTendencia(n('n'), _pct(v('subida'))),
      t.porAzar(_probabilidad(v('p'))),
    ],
    'pieza.reincidente' => [
      t.detectadoPieza(
        Formato.km(v('duracion_m')),
        Formato.km(v('esperada_m')),
      ),
      t.vecesSeguidas(n('seguidas')),
    ],
    'correctivos.frecuencia' => [
      t.detectadoCorrectivos(
        n('recientes'),
        Formato.km(v('exposicion_reciente_m')),
        n('previos'),
        Formato.km(v('exposicion_previa_m')),
      ),
      t.porAzar(_probabilidad(v('p'))),
    ],
    'mantenimiento.omitido' => [
      t.detectadoOmitido(_pct(v('exceso'))),
      if (v('restante_m') < 0) t.pasadoKm(Formato.km(-v('restante_m'))),
      if (v('restante_dias') < 0) t.pasadoDias(-n('restante_dias')),
    ],
    'gasto.mensual' => [
      t.detectadoGasto(
        Formato.mes(_mesDe(a)),
        Formato.dinero(v('importe')),
        Formato.dinero(v('mediana')),
        _pct(v('delta')),
      ),
      t.comparadoConMeses(n('n_base')),
    ],
    _ => [for (final MapEntry(:key, :value) in c.entries) '$key: $value'],
  };
}

String textoCausa(Textos t, String codigo) => switch (codigo) {
  'presion_llantas_baja' => t.causaPresion,
  'filtro_aire_sucio' => t.causaFiltroAire,
  'freno_rozando' => t.causaFreno,
  'cadena_seca_o_tensa' => t.causaCadena,
  'bujia_desgastada' => t.causaBujia,
  'mezcla_o_inyeccion' => t.causaMezcla,
  'trafico_clima_o_carga' => t.causaTrafico,
  'causa_de_fondo_sin_resolver' => t.causaDeFondo,
  'calidad_del_repuesto' => t.causaCalidad,
  'instalacion_o_ajuste' => t.causaInstalacion,
  'condiciones_de_uso' => t.causaCondiciones,
  'desgaste_general' => t.causaDesgaste,
  'mantenimiento_preventivo_insuficiente' => t.causaPreventivo,
  'uso_mas_exigente' => t.causaUso,
  _ => codigo,
};

String textoComponente(
  Textos t,
  String codigo,
  List<Procedimiento> procedimientos,
) => switch (codigo) {
  'llantas' => t.componenteLlantas,
  'filtro_aire' => t.componenteFiltroAire,
  'frenos' => t.componenteFrenos,
  'cadena' => t.componenteCadena,
  'bujia' => t.componenteBujia,
  _ => _pieza(t, codigo, procedimientos),
};

String textoQueHacer(Textos t, String codigo) => switch (codigo) {
  'medir_presion_en_frio' => t.hacerPresion,
  'revisar_filtro_aire' => t.hacerFiltroAire,
  'girar_rueda_libre' => t.hacerRueda,
  'verificar_registros' => t.hacerRegistros,
  'revisar_sistema_completo' => t.hacerSistema,
  'comparar_marca_referencia' => t.hacerMarca,
  'revision_general' => t.hacerRevision,
  'revisar_planes' => t.hacerPlanes,
  'programar_mantenimiento' => t.hacerProgramar,
  'registrar_si_ya_se_hizo' => t.hacerRegistrar,
  'revisar_gastos_del_mes' => t.hacerGastos,
  _ => codigo,
};
