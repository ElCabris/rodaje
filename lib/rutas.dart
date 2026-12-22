import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:motor/motor.dart';

import 'armazon.dart';
import 'composicion.dart';
import 'features/analysis/presentation/alerta_pantalla.dart';
import 'features/analysis/presentation/alertas_pantalla.dart';
import 'features/analysis/presentation/analisis_pantalla.dart';
import 'features/analysis/presentation/costo_km_pantalla.dart';
import 'features/analysis/presentation/propiedad_pantalla.dart';
import 'features/dashboard/presentation/inicio.dart';
import 'features/documents/presentation/documento_pantalla.dart';
import 'features/documents/presentation/documentos_pantalla.dart';
import 'features/documents/presentation/multa_pantalla.dart';
import 'features/expenses/presentation/gasto_pantalla.dart';
import 'features/fuel/presentation/consumo_pantalla.dart';
import 'features/fuel/presentation/tanqueada_pantalla.dart';
import 'features/garage/presentation/cambio_tablero_pantalla.dart';
import 'features/garage/presentation/ficha_moto_pantalla.dart';
import 'features/garage/presentation/moto_pantalla.dart';
import 'features/garage/presentation/valor_pantalla.dart';
import 'features/maintenance/presentation/elegir_trabajos.dart';
import 'features/maintenance/presentation/falla_pantalla.dart';
import 'features/maintenance/presentation/intervencion_pantalla.dart';
import 'features/maintenance/presentation/reparacion_pantalla.dart';
import 'features/maintenance/presentation/trabajos_pantalla.dart';
import 'features/planner/presentation/plan_pantalla.dart';
import 'features/planner/presentation/planes_pantalla.dart';
import 'features/settings/presentation/avisos_pantalla.dart';
import 'features/settings/presentation/cifrado_pantalla.dart';
import 'features/settings/presentation/respaldo_pantalla.dart';
import 'features/timeline/domain/registro.dart';
import 'features/report/presentation/anuncio_pantalla.dart';
import 'features/report/presentation/exportar_csv_pantalla.dart';
import 'features/report/presentation/importar_csv_pantalla.dart';
import 'features/report/presentation/informe_pantalla.dart';
import 'features/report/presentation/valoracion_pantalla.dart';
import 'features/report/presentation/vender_pantalla.dart';
import 'features/tips/presentation/consejos_pantalla.dart';
import 'features/timeline/presentation/historial.dart';
import 'features/timeline/presentation/lectura_pantalla.dart';

abstract final class Rutas {
  static const inicio = '/';
  static const historial = '/historial';
  static const analisis = '/analisis';
  static const moto = '/moto';
  static const consumo = '/consumo';
  static const costoKm = '/costo-km';
  static const costoKmDelMes = '$costoKm?rango=mes';
  static const propiedad = '/propiedad';
  static const valor = '/valor';
  static const alertas = '/alertas';
  static const consejos = '/consejos';
  static const vender = '/vender';
  static const valoracion = '/valoracion';
  static const exportarCsv = '/exportar-csv';
  static const importarCsv = '/importar-csv';
  static const informe = '/informe';
  static const _anuncio = '/anuncio';
  static const _consejo = '/consejo';
  static const _alerta = '/alerta';
  static const cargando = '/cargando';
  static const error = '/error';
  static const bienvenida = '/bienvenida';
  static const nuevaMoto = '/nueva-moto';
  static const editarMoto = '/editar-moto';
  static const cambioTablero = '/cambio-tablero';
  static const lectura = '/lectura';
  static const tanqueada = '/tanqueada';
  static const gasto = '/gasto';
  static const lavada = '/lavada';
  static const aditivo = '/aditivo';
  static const taller = '/taller';
  static const falla = '/falla';
  static const reparacion = '/reparacion';
  static const planes = '/planes';
  static const plan = '/plan';

  /// Devuelve lo elegido a quien la abre.
  static const elegirTrabajo = '/elegir-trabajo';
  static const trabajos = '/trabajos';
  static const respaldo = '/respaldo';
  static const avisos = '/avisos';
  static const cifrado = '/cifrado';
  static const documentos = '/documentos';
  static const _documento = '/documento';
  static const _multa = '/multa';
  static const multaNueva = _multa;

  /// El formulario del taller con un trabajo ya puesto.
  static String alerta(String id) => '$_alerta?id=$id';
  static String consejo(String id) => '$_consejo?id=$id';

  /// Sin [id], uno nuevo.
  static String anuncio([String? id]) =>
      id == null ? _anuncio : '$_anuncio?id=$id';

  static String tallerCon(String procedimientoId) =>
      '$taller?trabajo=$procedimientoId';

  /// El formulario del taller para arreglar una falla.
  static String repararFalla(String fallaId) => '$taller?falla=$fallaId';

  /// Con qué se arregló una falla.
  static String elegirReparacion(String fallaId) => '$reparacion?id=$fallaId';

  /// [ruta] para una moto concreta, desde una notificación.
  static String deMoto(String ruta, String motoId) => '$ruta?moto=$motoId';

  static String documento(String id) => '$_documento?id=$id';

  /// Uno nuevo de [tipo]. Con [nombre], la renovación de uno propio.
  static String documentoNuevo(String tipo, {String? nombre}) => Uri(
    path: _documento,
    queryParameters: {'tipo': tipo, 'nombre': ?nombre},
  ).toString();

  static String multa(String id) => '$_multa?id=$id';

  static String corregirPlan(String id) => '$plan?id=$id';

  /// Formulario para corregir [r].
  static String corregir(Registro r) {
    final ruta = switch (r.tipo) {
      TipoRegistro.tanqueada => tanqueada,
      TipoRegistro.gasto => gasto,
      TipoRegistro.lavada => lavada,
      TipoRegistro.aditivo => aditivo,
      TipoRegistro.lectura => lectura,
      TipoRegistro.mantenimiento => taller,
      TipoRegistro.falla => falla,
    };
    return '$ruta?id=${r.id}';
  }
}

String? _id(GoRouterState estado) => estado.uri.queryParameters['id'];

/// Dónde debe estar la app en cada etapa. `null` si puede quedarse.
String? _desvio(Etapa etapa, String ruta) {
  final destino = switch (etapa) {
    Etapa.cargando => Rutas.cargando,
    Etapa.error => Rutas.error,
    Etapa.sinMoto => Rutas.bienvenida,
    Etapa.lista => null,
  };
  const deArranque = {Rutas.cargando, Rutas.error, Rutas.bienvenida};
  if (destino == null) return deArranque.contains(ruta) ? Rutas.inicio : null;
  // Sin motos todavía se puede recuperar un respaldo.
  if (etapa == Etapa.sinMoto && ruta == Rutas.respaldo) return null;
  return ruta == destino ? null : destino;
}

final rutasProvider = Provider<GoRouter>((ref) {
  final etapa = ValueNotifier(ref.read(etapaProvider));
  ref.listen(etapaProvider, (_, nueva) => etapa.value = nueva);

  final rutas = GoRouter(
    refreshListenable: etapa,
    redirect: (_, estado) => _desvio(etapa.value, estado.matchedLocation),
    routes: [
      GoRoute(
        path: Rutas.cargando,
        builder: (_, _) => const PantallaCargando(),
      ),
      GoRoute(path: Rutas.error, builder: (_, _) => const PantallaError()),
      GoRoute(
        path: Rutas.bienvenida,
        builder: (_, _) => const FichaMotoPantalla(esPrimera: true),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, rama) => Armazon(rama: rama),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: Rutas.inicio, builder: (_, _) => const Inicio()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rutas.historial,
                builder: (_, _) => const Historial(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rutas.analisis,
                builder: (_, _) => const AnalisisPantalla(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rutas.moto,
                builder: (_, _) => const MotoPantalla(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: Rutas.consumo, builder: (_, _) => const ConsumoPantalla()),
      GoRoute(
        path: Rutas.costoKm,
        builder: (_, estado) => CostoKmPantalla(
          rango:
              Rango.values.asNameMap()[estado.uri.queryParameters['rango']] ??
              Rango.trimestre,
        ),
      ),
      GoRoute(path: Rutas.alertas, builder: (_, _) => const AlertasPantalla()),
      GoRoute(
        path: Rutas.consejos,
        builder: (_, _) => const ConsejosPantalla(),
      ),
      GoRoute(
        path: Rutas._consejo,
        builder: (_, estado) =>
            ConsejoPantalla(estado.uri.queryParameters['id'] ?? ''),
      ),
      GoRoute(
        path: Rutas._alerta,
        builder: (_, estado) =>
            AlertaPantalla(estado.uri.queryParameters['id'] ?? ''),
      ),
      GoRoute(path: Rutas.vender, builder: (_, _) => const VenderPantalla()),
      GoRoute(path: Rutas.informe, builder: (_, _) => const InformePantalla()),
      GoRoute(
        path: Rutas.exportarCsv,
        builder: (_, _) => const ExportarCsvPantalla(),
      ),
      GoRoute(
        path: Rutas.importarCsv,
        builder: (_, _) => const ImportarCsvPantalla(),
      ),
      GoRoute(
        path: Rutas.valoracion,
        builder: (_, _) => const ValoracionPantalla(),
      ),
      GoRoute(
        path: Rutas._anuncio,
        builder: (_, estado) =>
            AnuncioPantalla(id: estado.uri.queryParameters['id']),
      ),
      GoRoute(
        path: Rutas.propiedad,
        builder: (_, _) => const PropiedadPantalla(),
      ),
      GoRoute(
        path: Rutas.valor,
        builder: (_, _) => Consumer(
          // Espera los datos, pero después no pisa lo que se escribe.
          builder: (_, ref, _) => switch (ref.watch(valorProvider).value) {
            null => const PantallaCargando(),
            final valor => ValorPantalla(valor),
          },
        ),
      ),
      GoRoute(
        path: Rutas.nuevaMoto,
        builder: (_, _) => const FichaMotoPantalla(),
      ),
      GoRoute(
        path: Rutas.editarMoto,
        builder: (_, _) => Consumer(
          builder: (_, ref, _) =>
              FichaMotoPantalla(moto: ref.read(motoActivaProvider).value),
        ),
      ),
      GoRoute(
        path: Rutas.cambioTablero,
        builder: (_, _) => const CambioTableroPantalla(),
      ),
      GoRoute(
        path: Rutas.lectura,
        builder: (_, estado) => LecturaPantalla(id: _id(estado)),
      ),
      GoRoute(
        path: Rutas.tanqueada,
        builder: (_, estado) => TanqueadaPantalla(id: _id(estado)),
      ),
      GoRoute(
        path: Rutas.taller,
        builder: (_, estado) => IntervencionPantalla(
          id: _id(estado),
          trabajoId: estado.uri.queryParameters['trabajo'],
          fallaId: estado.uri.queryParameters['falla'],
        ),
      ),
      GoRoute(
        path: Rutas.falla,
        builder: (_, estado) => FallaPantalla(id: _id(estado)),
      ),
      GoRoute(
        path: Rutas.reparacion,
        builder: (_, estado) => ReparacionPantalla(_id(estado)!),
      ),
      GoRoute(path: Rutas.planes, builder: (_, _) => const PlanesPantalla()),
      GoRoute(
        path: Rutas.plan,
        builder: (_, estado) => PlanPantalla(id: _id(estado)),
      ),
      GoRoute(
        path: Rutas.elegirTrabajo,
        builder: (_, _) => const ElegirTrabajos(soloUno: true),
      ),
      GoRoute(
        path: Rutas.trabajos,
        builder: (_, _) => const TrabajosPantalla(),
      ),
      GoRoute(
        path: Rutas.respaldo,
        builder: (_, _) => const RespaldoPantalla(),
      ),
      GoRoute(path: Rutas.avisos, builder: (_, _) => const AvisosPantalla()),
      GoRoute(path: Rutas.cifrado, builder: (_, _) => const CifradoPantalla()),
      GoRoute(
        path: Rutas.documentos,
        builder: (_, _) => const DocumentosPantalla(),
      ),
      GoRoute(
        path: Rutas._documento,
        builder: (_, estado) => DocumentoPantalla(
          id: _id(estado),
          tipo: estado.uri.queryParameters['tipo'],
          nombre: estado.uri.queryParameters['nombre'],
        ),
      ),
      GoRoute(
        path: Rutas._multa,
        builder: (_, estado) => MultaPantalla(id: _id(estado)),
      ),
      for (final (ruta, tipo) in [
        (Rutas.gasto, TipoRegistro.gasto),
        (Rutas.lavada, TipoRegistro.lavada),
        (Rutas.aditivo, TipoRegistro.aditivo),
      ])
        GoRoute(
          path: ruta,
          builder: (_, estado) => GastoPantalla(tipo, id: _id(estado)),
        ),
    ],
  );
  ref.onDispose(() {
    rutas.dispose();
    etapa.dispose();
  });
  return rutas;
});
