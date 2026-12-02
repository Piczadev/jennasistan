import 'package:flutter/foundation.dart';

import '../domain/contracts.dart';
import '../domain/models.dart';
import '../services/local_notification_service.dart';

class AgentFlowState {
  const AgentFlowState({
    this.agents = const [],
    this.tasks = const [],
    this.isLoading = false,
    this.isBusy = false,
    this.error,
    this.lastSyncAt,
  });

  final List<Agent> agents;
  final List<AgentTask> tasks;
  final bool isLoading;
  final bool isBusy;
  final String? error;
  final DateTime? lastSyncAt;

  AgentFlowState copyWith({
    List<Agent>? agents,
    List<AgentTask>? tasks,
    bool? isLoading,
    bool? isBusy,
    String? error,
    bool clearError = false,
    DateTime? lastSyncAt,
  }) => AgentFlowState(
        agents: agents ?? this.agents,
        tasks: tasks ?? this.tasks,
        isLoading: isLoading ?? this.isLoading,
        isBusy: isBusy ?? this.isBusy,
        error: clearError ? null : error ?? this.error,
        lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      );
}

class AgentFlowController extends ChangeNotifier {
  AgentFlowController({required AgentFlowRepository repository, NotificationService? notifications})
      : _repository = repository,
        _notifications = notifications ?? NoNotificationService();

  final AgentFlowRepository _repository;
  final NotificationService _notifications;
  AgentFlowState _state = const AgentFlowState();
  AgentFlowState get state => _state;

  bool _disposed = false;

  Future<void> initialize() async {
    _set(_state.copyWith(isLoading: true, clearError: true));
    try {
      await _notifications.initialize();
      await refresh();
    } catch (error) {
      _set(_state.copyWith(isLoading: false, error: _message(error)));
    }
  }

  Future<void> refresh() async {
    try {
      final results = await Future.wait([
        _repository.listAgents(),
        _repository.listTasks(),
      ]);
      _set(_state.copyWith(
        agents: results[0] as List<Agent>,
        tasks: results[1] as List<AgentTask>,
        isLoading: false,
        isBusy: false,
        lastSyncAt: DateTime.now(),
        clearError: true,
      ));
    } catch (error) {
      _set(_state.copyWith(isLoading: false, isBusy: false, error: _message(error)));
      rethrow;
    }
  }

  Future<void> createTask({required Agent agent, required String title, required String instructions}) async {
    if (title.trim().isEmpty) throw ArgumentError.value(title, 'title', 'No puede estar vacío');
    _set(_state.copyWith(isBusy: true, clearError: true));
    try {
      await _repository.delegateTask(TaskDraft(
        agent: agent,
        title: title.trim(),
        instructions: instructions.trim(),
      ));
      await refresh();
    } catch (error) {
      _set(_state.copyWith(isBusy: false, error: _message(error)));
      rethrow;
    }
  }

  Future<void> setTaskStatus(String taskId, TaskStatus status, {String? response}) async {
    _set(_state.copyWith(isBusy: true, clearError: true));
    try {
      await _repository.updateTaskStatus(taskId, status, response: response);
      await refresh();
    } catch (error) {
      _set(_state.copyWith(isBusy: false, error: _message(error)));
      rethrow;
    }
  }

  Future<void> checkReplies() async {
    _set(_state.copyWith(isBusy: true, clearError: true));
    try {
      final previous = {for (final task in state.tasks) task.id: task};
      final refreshed = await _repository.checkReplies();
      for (final task in refreshed) {
        final old = previous[task.id];
        if (task.status == TaskStatus.replied && old?.status != TaskStatus.replied) {
          await _notifications.showTaskReply(
            taskId: task.id,
            title: 'Respuesta de ${task.agent}',
            body: task.response ?? task.title,
          );
        }
      }
      await refresh();
    } catch (error) {
      _set(_state.copyWith(isBusy: false, error: _message(error)));
      rethrow;
    }
  }

  Future<bool> requestNotificationsPermission() => _notifications.requestPermission();

  Future<void> notifyDelayedTask(AgentTask task) => _notifications.showTaskDelayed(
        taskId: task.id,
        title: 'Tarea demorada',
        body: '${task.agent}: ${task.title}',
      );

  List<AgentTask> tasksByStatus(TaskStatus? status) => status == null
      ? state.tasks
      : state.tasks.where((task) => task.status == status).toList(growable: false);

  int get waitingTasks => state.tasks.where((task) => task.status == TaskStatus.sent || task.status == TaskStatus.inProgress).length;

  void _set(AgentFlowState next) {
    if (_disposed) return;
    _state = next;
    notifyListeners();
  }

  String _message(Object error) => error is Exception ? error.toString().replaceFirst('Exception: ', '') : '$error';

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
