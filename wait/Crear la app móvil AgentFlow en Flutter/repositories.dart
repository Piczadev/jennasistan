import '../domain/contracts.dart';
import '../domain/models.dart';

class DemoAgentFlowRepository implements AgentFlowRepository {
  DemoAgentFlowRepository({List<Agent>? agents, List<AgentTask>? tasks})
      : _agents = agents ?? demoAgents,
        _tasks = tasks ?? demoTasks;
  final List<Agent> _agents;
  final List<AgentTask> _tasks;

  @override
  Future<List<Agent>> listAgents() async => List.unmodifiable(_agents);
  @override
  Future<List<AgentTask>> listTasks() async => List.unmodifiable(_tasks);
  @override
  Future<void> delegateTask(TaskDraft draft) async => _tasks.insert(0, AgentTask(id: DateTime.now().microsecondsSinceEpoch.toString(), title: draft.title, agent: draft.agent.name, description: draft.instructions, status: TaskStatus.draft, updated: 'Ahora'));
  @override
  Future<void> updateTaskStatus(String taskId, TaskStatus status, {String? response}) async {
    final task = _tasks.firstWhere((item) => item.id == taskId);
    task.status = status;
    task.response = response ?? task.response;
  }
  @override
  Future<List<AgentTask>> checkReplies() async => List.unmodifiable(_tasks);
  @override
  Future<TaskStatus> getTaskStatus(String taskId) async => _tasks.firstWhere((t) => t.id == taskId).status;
}

class McpAgentFlowRepository implements AgentFlowRepository {
  McpAgentFlowRepository(this.transport);
  final McpTransport transport;

  @override
  Future<List<Agent>> listAgents() async {
    await transport.callTool('list_agents', {});
    return const [];
  }
  @override
  Future<List<AgentTask>> listTasks() async => const [];
  @override
  Future<void> delegateTask(TaskDraft draft) async => transport.callTool('delegate_task', {'agent': draft.agent.email, 'title': draft.title, 'instructions': draft.instructions});
  @override
  Future<void> updateTaskStatus(String taskId, TaskStatus status, {String? response}) async => transport.callTool('update_task_status', {'task_id': taskId, 'status': status.name, if (response != null) 'response': response});
  @override
  Future<List<AgentTask>> checkReplies() async {
    await transport.callTool('check_replies', {});
    return const [];
  }
  @override
  Future<TaskStatus> getTaskStatus(String taskId) async {
    await transport.callTool('get_task_status', {'task_id': taskId});
    return TaskStatus.inProgress;
  }
}

const demoAgents = <Agent>[
  Agent(name: 'Manus', email: 'degendev8185@manus.bot', workflow: 'degendev8185-agent@manus.bot', authorized: true, instruction: 'Trabaja con fuentes verificables y entrega resultados accionables.', status: 'Activo', waiting: 2, lastActivity: 'Hace 18 min'),
  Agent(name: 'Cue', email: 'cueagentf@bot.cue.im', workflow: '—', authorized: true, instruction: 'Responde con estado, bloqueos y siguiente acción recomendada.', status: 'Activo', waiting: 1, lastActivity: 'Hace 42 min'),
];

final demoTasks = <AgentTask>[
  AgentTask(id: 'daily-newsletter', title: 'Boletín diario: fuentes y diapositivas', agent: 'Manus', description: 'Recolectar fuentes relevantes, priorizarlas y organizarlas en diapositivas para el boletín diario.', status: TaskStatus.inProgress, updated: 'Hoy, 08:00', response: 'Recolección en curso. Próxima actualización en 35 minutos.'),
  AgentTask(id: 'integration-check', title: 'Validar estado de integraciones', agent: 'Cue', description: 'Revisar conexiones activas y reportar cualquier bloqueo de autorización.', status: TaskStatus.replied, updated: 'Hoy, 07:22', response: 'Todas las integraciones están operativas. No se detectan bloqueos.'),
  AgentTask(id: 'weekly-incidents', title: 'Resumen de incidencias de la semana', agent: 'Manus', description: 'Consolidar incidencias abiertas y agruparlas por prioridad.', status: TaskStatus.sent, updated: 'Ayer, 19:40'),
];

final demoRules = <AutomationRule>[
  AutomationRule(name: 'Crear boletín diario', description: 'Crea la tarea para Manus cada mañana y la deja lista para envío.', schedule: 'Todos los días · 08:00', enabled: true),
  AutomationRule(name: 'Detectar respuestas por correo', description: 'Marca una tarea como respondida cuando llega un correo del agente.', schedule: 'Al recibir correo', enabled: true),
  AutomationRule(name: 'Aviso por demora', description: 'Avisa si una tarea lleva más de 12 horas sin respuesta.', schedule: 'Cada hora', enabled: false),
];
