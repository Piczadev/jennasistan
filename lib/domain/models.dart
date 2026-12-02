enum TaskStatus { draft, sent, inProgress, replied, completed, blocked }

extension TaskStatusLabel on TaskStatus {
  String get label => switch (this) {
        TaskStatus.draft => 'Borrador',
        TaskStatus.sent => 'Enviada',
        TaskStatus.inProgress => 'En curso',
        TaskStatus.replied => 'Respondida',
        TaskStatus.completed => 'Completada',
        TaskStatus.blocked => 'Bloqueada',
      };
}

class Agent {
  const Agent({required this.name, required this.email, required this.workflow, required this.authorized, required this.instruction, required this.status, required this.waiting, required this.lastActivity});
  final String name, email, workflow, instruction, status, lastActivity;
  final bool authorized;
  final int waiting;

  factory Agent.fromJson(Map<String, dynamic> json) => Agent(
        name: json['name'] as String,
        email: json['email'] as String,
        workflow: json['workflow'] as String? ?? '—',
        authorized: json['authorized'] as bool? ?? false,
        instruction: json['instruction'] as String? ?? '',
        status: json['status'] as String? ?? 'Activo',
        waiting: json['waiting'] as int? ?? 0,
        lastActivity: json['lastActivity'] as String? ?? 'Sin actividad',
      );

  Map<String, dynamic> toJson() => {
        'name': name, 'email': email, 'workflow': workflow,
        'authorized': authorized, 'instruction': instruction,
        'status': status, 'waiting': waiting, 'lastActivity': lastActivity,
      };
}

class AgentTask {
  AgentTask({required this.id, required this.title, required this.agent, required this.description, required this.status, required this.updated, this.response});
  final String id, title, agent, description;
  TaskStatus status;
  String updated;
  String? response;

  factory AgentTask.fromJson(Map<String, dynamic> json) => AgentTask(
        id: json['id'] as String,
        title: json['title'] as String,
        agent: json['agent'] as String,
        description: json['description'] as String,
        status: TaskStatus.values.firstWhere((value) => value.name == json['status'], orElse: () => TaskStatus.draft),
        updated: json['updated'] as String,
        response: json['response'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'title': title, 'agent': agent, 'description': description,
        'status': status.name, 'updated': updated, 'response': response,
      };

  AgentTask copy() => AgentTask(id: id, title: title, agent: agent, description: description, status: status, updated: updated, response: response);
}

class AutomationRule {
  AutomationRule({required this.name, required this.description, required this.schedule, required this.enabled});
  final String name, description, schedule;
  bool enabled;
}

class TaskDraft {
  const TaskDraft({required this.agent, required this.title, required this.instructions});
  final Agent agent;
  final String title, instructions;
}
