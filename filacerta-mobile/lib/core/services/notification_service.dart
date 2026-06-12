import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings: settings);
  }

  Future<void> showFilaAtualizada({
    required int id,
    required String titulo,
    required String mensagem,
  }) async {
    const android = AndroidNotificationDetails(
      'fila_atualizada',
      'Fila atualizada',
      channelDescription: 'Avisos sobre posição na fila e convocações',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: android);
    await _plugin.show(
      id: id,
      title: titulo,
      body: mensagem,
      notificationDetails: details,
    );
  }
}
