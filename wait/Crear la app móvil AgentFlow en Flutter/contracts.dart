import 'models.dart';

abstract interface class AgentFlowRepository {
  Future<List<Agent>> listAgents();
  Future<List<AgentTask>> listTasks();
  Future<void> delegateTask(TaskDraft draft);
  Future<void> updateTaskStatus(String taskId, TaskStatus status, {String? response});
  Future<List<AgentTask>> checkReplies();
  Future<TaskStatus> getTaskStatus(String taskId);
}

abstract interface class McpTransport {
  Future<Object?> callTool(String name, Map<String, dynamic> arguments);
}

abstract interface class AiProvider {
  String get id;
  Future<String> complete(String prompt);
}

abstract interface class VoiceProvider {
  String get id;
  bool get isConfigured => id != 'none';
  Future<void> speak(String text);
  Future<String> transcribe(String audioPath);
}
