class ChatMessage {
  const ChatMessage({required this.role, required this.text, required this.createdAt});
  final String role;
  final String text;
  final DateTime createdAt;
}

abstract interface class MemoryStore {
  Future<String> readSoul();
  Future<void> saveSoul(String value);
  Future<List<ChatMessage>> readMessages();
  Future<void> appendMessage(ChatMessage message);
  Future<void> clearMessages();
}

abstract interface class SecretStore {
  Future<String?> readApiKey();
  Future<void> saveApiKey(String value);
  Future<void> deleteApiKey();
}
