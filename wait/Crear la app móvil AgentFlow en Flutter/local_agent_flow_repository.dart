import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/contracts.dart';
import '../domain/models.dart';
import 'repositories.dart';

class LocalAgentFlowRepository implements AgentFlowRepository {
  LocalAgentFlowRepository._(this._prefs, this._agents, this._tasks);

  static const _agentsKey = 'agentflow.agents';
  static const _tasksKey = 'agentflow.tasks';

  final SharedPreferences _prefs;
  final List<Agent> _agents;
  final List<AgentTask> _tasks;

  static Future<LocalAgentFlowRepository> open() async {
    final prefs = await SharedPreferences.getInstance();
    final agents = _readAgents(prefs.getString(_agentsKey));
    final tasks = _readTasks(prefs.getString(_tasksKey));
    final repository = LocalAgentFlowRepository._(
      prefs,
      agents.isEmpty ? List<Agent>.from(demoAgents) : agents,
      tasks.isEmpty ? _copyTasks(demoTasks) : tasks,
    );
    await repository._persist();
    return repository;
  }

  @override
  Future<List<Agent>> listAgents() async => List.unmodifiable(_agents);

  @override
  Future<List<AgentTask>> listTasks() async => List.unmodifiable(_tasks);

  @override
  Future<void> delegateTask(TaskDraft draft) async {
    _tasks.insert(
      0,
      AgentTask(
        id: 'task-${DateTime.now().microsecondsSinceEpoch}',
        title: draft.title,
        agent: draft.agent.name,
        description: draft.instructions,
        status: TaskStatus.draft,
        updated: 'Ahora',
      ),
    );
    await _persist();
  }

  @override
  Future<List<AgentTask>> checkReplies() async => List.unmodifiable(_tasks);

  @override
  Future<TaskStatus> getTaskStatus(String taskId) async =>
      _tasks.firstWhere((task) => task.id == taskId).status;

  Future<void> updateTaskStatus(String taskId, TaskStatus status, {String? response}) async {
    final task = _tasks.firstWhere((item) => item.id == taskId);
    task.status = status;
    task.response = response ?? task.response;
    await _persist();
  }

  Future<void> clearLocalState() async {
    _agents
      ..clear()
      ..addAll(demoAgents);
    _tasks
      ..clear()
      ..addAll(_copyTasks(demoTasks));
    await _persist();
  }

  Future<void> _persist() async {
    await _prefs.setString(
      _agentsKey,
      jsonEncode(_agents.map(_agentToJson).toList(growable: false)),
    );
    await _prefs.setString(
      _tasksKey,
      jsonEncode(_tasks.map(_taskToJson).toList(growable: false)),
    );
  }

  static List<Agent> _readAgents(String? raw) {
    if (raw == null || raw.isEmpty) return <Agent>[];
    try {
      final values = jsonDecode(raw) as List<dynamic>;
      return values.map((value) => _agentFromJson(value as Map<String, dynamic>)).toList();
    } catch (_) {
      return <Agent>[];
    }
  }

  static List<AgentTask> _readTasks(String? raw) {
    if (raw == null || raw.isEmpty) return <AgentTask>[];
    try {
      final values = jsonDecode(raw) as List<dynamic>;
      return values.map((value) => _taskFromJson(value as Map<String, dynamic>)).toList();
    } catch (_) {
      return <AgentTask>[];
    }
  }

  static Agent _agentFromJson(Map<String, dynamic> value) => Agent(
        name: value['name'] as String? ?? 'Agente',
        email: value['email'] as String? ?? '',
        workflow: value['workflow'] as String? ?? '—',
        authorized: value['authorized'] as bool? ?? false,
        instruction: value['instruction'] as String? ?? '',
        status: value['status'] as String? ?? 'Desconectado',
        waiting: value['waiting'] as int? ?? 0,
        lastActivity: value['lastActivity'] as String? ?? 'Sin actividad',
      );

  static AgentTask _taskFromJson(Map<String, dynamic> value) => AgentTask(
        id: value['id'] as String? ?? 'task-restored',
        title: value['title'] as String? ?? 'Tarea restaurada',
        agent: value['agent'] as String? ?? 'Sin agente',
        description: value['description'] as String? ?? '',
        status: TaskStatus.values.firstWhere(
          (status) => status.name == value['status'],
          orElse: () => TaskStatus.draft,
        ),
        updated: value['updated'] as String? ?? 'Desconocido',
        response: value['response'] as String?,
      );

  static Map<String, dynamic> _agentToJson(Agent value) => {
        'name': value.name,
        'email': value.email,
        'workflow': value.workflow,
        'authorized': value.authorized,
        'instruction': value.instruction,
        'status': value.status,
        'waiting': value.waiting,
        'lastActivity': value.lastActivity,
      };

  static Map<String, dynamic> _taskToJson(AgentTask value) => {
        'id': value.id,
        'title': value.title,
        'agent': value.agent,
        'description': value.description,
        'status': value.status.name,
        'updated': value.updated,
        'response': value.response,
      };

  static List<AgentTask> _copyTasks(List<AgentTask> source) => source
      .map(
        (task) => AgentTask(
          id: task.id,
          title: task.title,
          agent: task.agent,
          description: task.description,
          status: task.status,
          updated: task.updated,
          response: task.response,
        ),
      )
      .toList();
}
