import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

abstract interface class NotificationService {
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<void> showTaskReply({required String taskId, required String title, required String body});
  Future<void> showTaskDelayed({required String taskId, required String title, required String body});
}

class AndroidNotificationService implements NotificationService {
  AndroidNotificationService({FlutterLocalNotificationsPlugin? plugin}) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _channelId = 'agentflow_tasks';
  static const _channelName = 'Tareas de AgentFlow';
  static const _channelDescription = 'Respuestas, cambios de estado y alertas de tareas.';

  final FlutterLocalNotificationsPlugin _plugin;

  @override
  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
    await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: _channelDescription,
            importance: Importance.high,
          ),
        );
  }

  @override
  Future<bool> requestPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  @override
  Future<void> showTaskReply({required String taskId, required String title, required String body}) => _show(
        id: _stableId(taskId, 1),
        title: title,
        body: body,
        payload: 'task:$taskId',
      );

  @override
  Future<void> showTaskDelayed({required String taskId, required String title, required String body}) => _show(
        id: _stableId(taskId, 2),
        title: title,
        body: body,
        payload: 'task:$taskId',
      );

  Future<void> _show({required int id, required String title, required String body, required String payload}) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.status,
        icon: '@mipmap/ic_launcher',
      ),
    );
    await _plugin.show(id, title, body, details, payload: payload);
  }

  int _stableId(String taskId, int salt) {
    var hash = salt;
    for (final codeUnit in taskId.codeUnits) {
      hash = 0x1fffffff & (hash * 31 + codeUnit);
    }
    return hash;
  }
}

class NoNotificationService implements NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> showTaskReply({required String taskId, required String title, required String body}) async {}

  @override
  Future<void> showTaskDelayed({required String taskId, required String title, required String body}) async {}
}
