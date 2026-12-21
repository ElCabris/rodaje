import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import '../../../composicion.dart';
import '../../../core/formato.dart';
import '../../../core/widgets/barras.dart';
import '../../../l10n/textos.g.dart';
import '../../../l10n/textos_analisis.dart';
import '../../../rutas.dart';
import '../../expenses/domain/gasto.dart';
import '../domain/costos.dart';

/// Cuánto cuesta cada kilómetro, en qué se va y cómo cambió.
class CostoKmPantalla extends ConsumerStatefulWidget {
  const CostoKmPantalla({this.rango = Rango.trimestre, super.key});

  /// El que se ve al abrir.
  final Rango rango;

  @override
  ConsumerState<CostoKmPantalla> createState() => _CostoKmPantallaState();
}

class _CostoKmPantallaState extends ConsumerState<CostoKmPantalla> {
  late Rango? _rango = widget.rango;
  var _atras = 0;
  var _base = BaseCosto.causado;
  var _contra = Contra.anterior;
  final _excluidas = <String>{};
  var _recurrentes = true;
  var _extraordinarios = true;

  void _verRango(Rango? r) => setState(() {
    _rango = r;
    _atras = 0;
  });

  /// Sin ninguno de los dos no quedaría nada que sumar: al apagar el último se
  /// enciende el otro.
  void _filtrarTipo({bool? recurrentes, bool? extraordinarios}) => setState(() {
    _recurrentes = recurrentes ?? (extraordinarios! ? _recurrentes : true);
    _extraordinarios =
        extraordinarios ?? (recurrentes! ? _extraordinarios : true);
  });

  @override
  Widget build(BuildContext context) {
    final t = Textos.of(context);
    final lineas = ref.watch(lineasCostoProvider).value;
    final linea = ref.watch(lineaProvider).value;
    final categorias = {
      for (final c
          in ref.watch(categoriasProvider).value ?? const <CategoriaGasto>[])
        c.codigo: c.nombre,
    };
    final a = lineas == null || linea == null
        ? null
        : analizarCostos(
            ConsultaCostos(
              rango: _rango,
              atras: _atras,
              base: _base,
              contra: _contra,
              categoriasExcluidas: _excluidas,
              recurrentes: _recurrentes,
              extraordinarios: _extraordinarios,
            ),
            lineas: lineas,
            linea: linea,
            hoy: ref.watch(hoyProvider)(),
          );
    final usadas =
        {for (final l in lineas ?? const <LineaCosto>[]) l.categoria}.toList()
          ..sort((x, y) => (categorias[x] ?? x).compareTo(categorias[y] ?? y));
    return Scaffold(
      appBar: AppBar(title: Text(t.costoPorKm)),
      body: a == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (final r in [...Rango.values, null])
                      ChoiceChip(
                        label: Text(textoRango(t, r)),
                        selected: r == _rango,
                        onSelected: (_) => _verRango(r),
                      ),
                  ],
                ),
                _navegar(t, a),
                SegmentedButton(
                  segments: [
                    ButtonSegment(
                      value: BaseCosto.caja,
                      label: Text(t.baseCaja),
                    ),
                    ButtonSegment(
                      value: BaseCosto.causado,
                      label: Text(t.baseCausado),
                    ),
                  ],
                  selected: {_base},
                  onSelectionChanged: (s) => setState(() => _base = s.first),
                ),
                const SizedBox(height: 4),
                Text(
                  _base == BaseCosto.caja
                      ? t.baseCajaDetalle
                      : t.baseCausadoDetalle,
                ),
                const SizedBox(height: 16),
                _cifra(context, t, a, usadas, categorias),
                const SizedBox(height: 16),
                Barras([
                  for (final g in GrupoCosto.values)
                    if (gruposOperativos.contains(g)) _barra(t, a.operativo, g),
                ]),
                const Divider(height: 32),
                Text(
                  t.propiedadAparte,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(t.propiedadAparteDetalle),
                const SizedBox(height: 8),
                Barras([_barra(t, a.propiedad, GrupoCosto.propiedad)]),
                if (_rango != null) ...[
                  const Divider(height: 32),
                  _comparacion(context, t, a),
                ],
                const Divider(height: 32),
                Text(
                  t.queSeCuenta,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final c in usadas)
                      FilterChip(
                        label: Text(categorias[c] ?? c),
                        selected: !_excluidas.contains(c),
                        onSelected: (si) => setState(
                          () => si ? _excluidas.remove(c) : _excluidas.add(c),
                        ),
                      ),
                    FilterChip(
                      label: Text(t.recurrentes),
                      selected: _recurrentes,
                      onSelected: (si) => _filtrarTipo(recurrentes: si),
                    ),
                    FilterChip(
                      label: Text(t.extraordinarios),
                      selected: _extraordinarios,
                      onSelected: (si) => _filtrarTipo(extraordinarios: si),
                    ),
                  ],
                ),
                const Divider(height: 32),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t.costoTotal),
                  subtitle: Text(t.costoTotalDetalle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Rutas.propiedad),
                ),
              ],
            ),
    );
  }

  Widget _navegar(Textos t, AnalisisCostos a) => Row(
    children: [
      if (_rango != null)
        IconButton(
          tooltip: t.periodoAnterior,
          onPressed: a.hayAnterior ? () => setState(() => _atras++) : null,
          icon: const Icon(Icons.chevron_left),
        ),
      Expanded(
        child: Text(
          textoFechas(t, a.periodo),
          textAlign: _rango == null ? TextAlign.start : TextAlign.center,
        ),
      ),
      if (_rango != null)
        IconButton(
          tooltip: t.periodoSiguiente,
          onPressed: _atras > 0 ? () => setState(() => _atras--) : null,
          icon: const Icon(Icons.chevron_right),
        ),
    ],
  );

  Barra _barra(Textos t, CostoDePeriodo c, GrupoCosto g) {
    final total = c.resumen.porGrupo[g] ?? 0;
    final porKm = c.porKmDe(g);
    return (
      nombre: textoGrupo(t, g),
      valor: total,
      texto: porKm == null
          ? Formato.dinero(total)
          : t.porKm(Formato.dinero(porKm)),
    );
  }

  Widget _cifra(
    BuildContext context,
    Textos t,
    AnalisisCostos a,
    List<String> usadas,
    Map<String, String> categorias,
  ) {
    final estilo = Theme.of(context).textTheme;
    final porKm = a.operativo.porKm;
    final medido = porKm.periodo;
    final fuera = [
      for (final c in usadas)
        if (_excluidas.contains(c)) categorias[c] ?? c,
      if (!_recurrentes) t.recurrentes,
      if (!_extraordinarios) t.extraordinarios,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (porKm.valor case final x?) ...[
          Text(t.porKm(Formato.dinero(x)), style: estilo.headlineMedium),
          Text(
            t.operativoDe(
              Formato.dinero(a.operativo.resumen.total),
              Formato.km(a.operativo.distanciaM!),
              porKm.n,
            ),
          ),
          // Las lecturas pueden no llegar a los extremos del periodo.
          if (medido != a.periodo) Text(t.soloMedido(textoFechas(t, medido!))),
        ] else ...[
          Text(textoSinCosto(t, porKm.motivo!), style: estilo.titleMedium),
          Text(t.totalOperativo(Formato.dinero(a.operativo.resumen.total))),
        ],
        if (fuera.isNotEmpty)
          Semantics(
            liveRegion: true,
            child: Text(
              t.sinContar(fuera.join(', ')),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
  }

  Widget _comparacion(BuildContext context, Textos t, AnalisisCostos a) {
    final estilo = Theme.of(context).textTheme;
    final c = a.comparacion;
    final motivo = c == null || c.hayCifra
        ? null
        : c.actual.porKm.motivo ?? c.anterior.porKm.motivo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.compararCon, style: estilo.titleSmall),
        // Hace un año y el año anterior son lo mismo.
        if (_rango != Rango.anio)
          Wrap(
            spacing: 8,
            children: [
              for (final (x, texto) in [
                (Contra.anterior, t.contraAnterior),
                (Contra.anioPasado, t.contraAnioPasado),
              ])
                ChoiceChip(
                  label: Text(texto),
                  selected: x == _contra,
                  onSelected: (_) => setState(() => _contra = x),
                ),
            ],
          ),
        const SizedBox(height: 4),
        if (c == null)
          Text(t.sinPeriodoAnterior)
        else ...[
          Text(
            a.enCurso
                ? t.mismosDias(textoFechas(t, a.otro!))
                : textoFechas(t, a.otro!),
          ),
          if (motivo != null)
            Text(t.noSeCompara(textoSinCosto(t, motivo)))
          else ...[
            Text(
              c.delta == null
                  ? t.diferenciaPorKm(_conSigno(c.diferencia!))
                  : textoDelta(t, c.delta!),
              style: estilo.titleLarge,
            ),
            for (final MapEntry(:key, :value) in c.porGrupo.entries)
              MergeSemantics(
                child: Row(
                  children: [
                    Expanded(child: Text(textoGrupo(t, key))),
                    Text(t.porKm(_conSigno(value))),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Text(t.noEsTendencia, style: estilo.bodySmall),
          ],
        ],
      ],
    );
  }

  static String _conSigno(double centesimas) {
    final texto = Formato.dinero(centesimas);
    return centesimas > 0 && !texto.endsWith(' 0') ? '+$texto' : texto;
  }
}
