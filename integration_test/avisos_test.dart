import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:motor/motor.dart';
import 'package:rodaje/core/avisos.dart';
import 'package:rodaje/data/avisos/avisador_local.dart';

/// Que Android acepta programar los avisos: el icono, el canal y los receptores
/// del manifiesto solo se pueden comprobar en un dispositivo.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('programar reemplaza lo que hubiera', (_) async {
    final avisador = AvisadorLocal('Recordatorios');
    final hoy = Fecha.deInstante(DateTime.now());
    Aviso aviso(int id, int dias) => Aviso(
      id: id,
      fecha: hoy.masDias(dias),
      titulo: 'Aviso ficticio $id',
      texto: 'Vencido: algo ficticio',
      ruta: '/planes?moto=ficticia',
    );
    Future<List<int>> pendientes() async => [
      for (final p
          in await FlutterLocalNotificationsPlugin()
              .pendingNotificationRequests())
        p.id,
    ]..sort();

    // Lo de ayer ya no se puede avisar.
    await avisador.programar([aviso(1, 30), aviso(100, 7), aviso(101, -1)]);
    expect(await pendientes(), [1, 100]);
    await avisador.programar([aviso(1, 60)]);
    expect(await pendientes(), [1]);
    await avisador.programar(const []);
    expect(await pendientes(), isEmpty);
  });
}
