import 'package:flutter/foundation.dart';
import '../domain/contracts.dart';
import '../domain/models.dart';
import '../services/local_notification_service.dart';

class AgentFlowController extends ChangeNotifier {
  AgentFlowController({required this.repository, required this.notifications});

  final AgentFlowRepository repository;
  final LocalNotificationService notifications;
  List<Agent> agents = const [];
  List<AgentTask> tasks = const [];
  bool isLoading = false;
  String? error;

  Future<void> initialize() async => refresh();

  Future<void> refresh() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      agents = await repository.listAgents();
      tasks = await repository.listTasks();
    } catch (exception) {
      error = exception.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<AgentTask> filteredTasks(TaskStatus? status) => status == null
      ? List.unmodifiable(tasks)
      : tasks.where((task) => task.status == status).toList(growable: false);

  int get pendingCount => tasks.where((task) =>
      task.status == TaskStatus.sent || task.status == TaskStatus.inProgress).length;

  Future<void> createTask(TaskDraft draft) async {
    await repository.delegateTask(draft);
    await refresh();
  }

  Future<void> setTaskStatus(String taskId, TaskStatus status) async {
    await repository.updateTaskStatus(taskId, status);
    await refresh();
  }

  Future<void> checkReplies() async {
    final before = {for (final task in tasks) task.id: task.response};
    final updated = await repository.checkReplies();
    tasks = updated;
    for (final task in updated) {
      if (task.response != null && task.response != before[task.id]) {
        await notifications.showReply(task);
      }
    }
    notifyListeners();
  }

  Future<bool> requestPermissions() => notifications.requestPermissions();
}
