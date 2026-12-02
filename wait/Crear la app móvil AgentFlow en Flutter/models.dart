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
}

class AgentTask {
  AgentTask({required this.id, required this.title, required this.agent, required this.description, required this.status, required this.updated, this.response});
  final String id, title, agent, description, updated;
  TaskStatus status;
  String? response;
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
