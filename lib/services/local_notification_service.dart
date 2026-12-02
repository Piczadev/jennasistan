import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import '../domain/models.dart';

abstract interface class LocalNotificationService {
  Future<void> initialize();
  Future<bool> requestPermissions();
  Future<void> showReply(AgentTask task);
  Future<void> showDelayed(AgentTask task);
}

class NoNotificationService implements LocalNotificationService {
  @override Future<void> initialize() async {}
  @override Future<bool> requestPermissions() async => false;
  @override Future<void> showReply(AgentTask task) async {}
  @override Future<void> showDelayed(AgentTask task) async {}
}

class AndroidNotificationService implements LocalNotificationService {
  final FlutterLocalNotificationsPlugin plugin = FlutterLocalNotificationsPlugin();
  static const channel = AndroidNotificationChannel('agentflow_tasks', 'AgentFlow tasks', description: 'Respuestas y avisos de tareas', importance: Importance.high);

  @override
  Future<void> initialize() async {
    const settings = AndroidInitializationSettings('@mipmap/ic_launcher');
    await plugin.initialize(const InitializationSettings(android: settings));
    await plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel);
  }

  @override
  Future<bool> requestPermissions() async => (await Permission.notification.request()).isGranted;

  @override
  Future<void> showReply(AgentTask task) => plugin.show(
        task.id.hashCode,
        'Respuesta recibida',
        '${task.agent}: ${task.title}',
        NotificationDetails(android: AndroidNotificationDetails(channel.id, channel.name, channelDescription: channel.description, importance: Importance.high, priority: Priority.high)),
        payload: 'task:${task.id}',
      );

  @override
  Future<void> showDelayed(AgentTask task) => plugin.show(
        task.id.hashCode,
        'Tarea demorada',
        '${task.agent}: ${task.title}',
        NotificationDetails(android: AndroidNotificationDetails(channel.id, channel.name, channelDescription: channel.description, importance: Importance.defaultImportance)),
        payload: 'task:${task.id}',
      );
}
