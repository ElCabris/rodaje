import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/avisos.dart';

/// Hora del teléfono a la que llegan. Android puede retrasarlos unos minutos:
/// a cambio no hace falta el permiso de alarmas exactas.
const horaDeAviso = 9;

final class AvisadorLocal implements Avisador {
  AvisadorLocal(this._canal);

  /// Nombre del canal, visible en los ajustes de Android.
  final String _canal;
  final _plugin = FlutterLocalNotificationsPlugin();
  final _tocados = StreamController<String>.broadcast();
  late final Future<void> _listo = _iniciar();
  Future<void> _cola = Future.value();

  Future<void> _iniciar() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_aviso'),
      ),
      onDidReceiveNotificationResponse: (r) => _avisarToque(r.payload),
    );
    final inicio = await _plugin.getNotificationAppLaunchDetails();
    if (inicio?.didNotificationLaunchApp ?? false) {
      _avisarToque(inicio!.notificationResponse?.payload);
    }
  }

  void _avisarToque(String? ruta) {
    if (ruta != null && ruta.isNotEmpty) _tocados.add(ruta);
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  late final Stream<String> tocados = _tocados.stream;

  @override
  Future<bool> permitido() async {
    await _listo;
    return await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> pedirPermiso() async {
    await _listo;
    return await _android?.requestNotificationsPermission() ?? false;
  }

  /// Uno detrás de otro: dos programaciones a la vez dejarían avisos viejos.
  @override
  Future<void> programar(List<Aviso> avisos) =>
      _cola = _cola.catchError((_) {}).then((_) => _reemplazar(avisos));

  Future<void> _reemplazar(List<Aviso> avisos) async {
    await _listo;
    await _plugin.cancelAllPendingNotifications();
    final ahora = DateTime.now();
    for (final a in avisos) {
      final f = a.fecha;
      final cuando = DateTime(f.anio, f.mes, f.dia, horaDeAviso);
      if (!cuando.isAfter(ahora)) continue;
      await _plugin.zonedSchedule(
        id: a.id,
        title: a.titulo,
        body: a.texto,
        payload: a.ruta,
        // La hora local ya se convirtió: basta con el instante.
        scheduledDate: tz.TZDateTime.from(cuando, tz.UTC),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'recordatorios',
            _canal,
            styleInformation: BigTextStyleInformation(a.texto),
          ),
        ),
      );
    }
  }
}
