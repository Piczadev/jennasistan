import '../domain/contracts.dart';

class NoAiProvider implements AiProvider {
  @override
  String get id => 'none';
  @override
  Future<String> complete(String prompt) async => 'Proveedor de IA no configurado.';
}

class NoVoiceProvider implements VoiceProvider {
  @override
  String get id => 'none';
  @override
  bool get isConfigured => false;
  @override
  Future<void> speak(String text) async {}
  @override
  Future<String> transcribe(String audioPath) async => '';
}

class JsonMcpTransport implements McpTransport {
  JsonMcpTransport({required this.endpoint});
  final String endpoint;

  @override
  Future<Object?> callTool(String name, Map<String, dynamic> arguments) async {
    // Punto único para inyectar el transporte MCP real (HTTP, WebSocket o SDK).
    return {'tool': name, 'arguments': arguments, 'endpoint': endpoint};
  }
}
