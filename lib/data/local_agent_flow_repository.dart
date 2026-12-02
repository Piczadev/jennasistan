import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/contracts.dart';
import '../domain/models.dart';
import 'repositories.dart';

class LocalAgentFlowRepository implements AgentFlowRepository {
  LocalAgentFlowRepository(this.preferences);
  final SharedPreferences preferences;
  static const agentsKey = 'agentflow.agents';
  static const tasksKey = 'agentflow.tasks';

  @override
  Future<List<Agent>> listAgents() async {
    final raw = preferences.getString(agentsKey);
    if (raw == null) return demoAgents;
    return (jsonDecode(raw) as List<dynamic>)
        .map((item) => Agent.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<List<AgentTask>> listTasks() async {
    final raw = preferences.getString(tasksKey);
    if (raw == null) return demoTasks.map((task) => task.copy()).toList();
    return (jsonDecode(raw) as List<dynamic>)
        .map((item) => AgentTask.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveTasks(List<AgentTask> tasks) async => preferences.setString(
        tasksKey, jsonEncode(tasks.map((task) => task.toJson()).toList()));

  @override
  Future<void> delegateTask(TaskDraft draft) async {
    final tasks = await listTasks();
    tasks.insert(0, AgentTask(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: draft.title,
      agent: draft.agent.name,
      description: draft.instructions,
      status: TaskStatus.draft,
      updated: 'Ahora',
    ));
    await _saveTasks(tasks);
  }

  @override
  Future<List<AgentTask>> checkReplies() => listTasks();

  @override
  Future<TaskStatus> getTaskStatus(String taskId) async =>
      (await listTasks()).firstWhere((task) => task.id == taskId).status;

  @override
  Future<void> updateTaskStatus(String taskId, TaskStatus status) async {
    final tasks = await listTasks();
    final task = tasks.firstWhere((item) => item.id == taskId);
    task.status = status;
    task.updated = 'Ahora';
    await _saveTasks(tasks);
  }
}
