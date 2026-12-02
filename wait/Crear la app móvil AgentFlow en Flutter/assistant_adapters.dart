import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/assistant_contracts.dart';
import '../domain/contracts.dart';

class GeminiAiProvider implements AiProvider {
  GeminiAiProvider({required this.apiKey, this.model = 'gemini-2.0-flash'});
  final String apiKey;
  final String model;
  final http.Client client = http.Client();

  @override
  String get id => 'gemini';

  @override
  Future<String> complete(String prompt) async {
    if (apiKey.trim().isEmpty) throw StateError('Configura una API key de Gemini.');
    final uri = Uri.https('generativelanguage.googleapis.com', '/v1beta/models/$model:generateContent', {'key': apiKey});
    final response = await client.post(uri, headers: {'Content-Type': 'application/json'}, body: jsonEncode({
      'contents': [{'role': 'user', 'parts': [{'text': prompt}]}],
      'generationConfig': {'temperature': 0.75, 'maxOutputTokens': 1200},
    }));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gemini ${response.statusCode}: ${response.body}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>? ?? const [];
    if (candidates.isEmpty) throw StateError('Gemini no devolvió candidatos.');
    final content = candidates.first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>? ?? const [];
    return parts.map((part) => (part as Map<String, dynamic>)['text'] ?? '').join().trim();
  }
}

class LocalMemoryStore implements MemoryStore {
  static const _soulKey = 'agentflow.soul';
  static const _messagesKey = 'agentflow.messages';
  final Future<SharedPreferences> _preferences = SharedPreferences.getInstance();

  @override
  Future<String> readSoul() async => (await _preferences).getString(_soulKey) ?? 'Eres una asistente anime cálida, precisa y proactiva. Responde en español y explica tus supuestos.';
  @override
  Future<void> saveSoul(String value) async => (await _preferences).setString(_soulKey, value);
  @override
  Future<List<ChatMessage>> readMessages() async {
    final raw = (await _preferences).getStringList(_messagesKey) ?? const [];
    return raw.map((item) { final data = jsonDecode(item) as Map<String, dynamic>; return ChatMessage(role: data['role'] as String, text: data['text'] as String, createdAt: DateTime.parse(data['createdAt'] as String)); }).toList();
  }
  @override
  Future<void> appendMessage(ChatMessage message) async {
    final messages = await readMessages();
    messages.add(message);
    final encoded = messages.takeLast(80).map((item) => jsonEncode({'role': item.role, 'text': item.text, 'createdAt': item.createdAt.toIso8601String()})).toList();
    await (await _preferences).setStringList(_messagesKey, encoded);
  }
  @override
  Future<void> clearMessages() async => (await _preferences).remove(_messagesKey);
}

extension<T> on Iterable<T> {
  Iterable<T> takeLast(int count) => length <= count ? this : skip(length - count);
}

class SecureApiKeyStore implements SecretStore {
  static const _key = 'agentflow.gemini.api_key';
  const SecureApiKeyStore();
  static const _storage = FlutterSecureStorage();
  @override Future<String?> readApiKey() => _storage.read(key: _key);
  @override Future<void> saveApiKey(String value) => _storage.write(key: _key, value: value.trim());
  @override Future<void> deleteApiKey() => _storage.delete(key: _key);
}
