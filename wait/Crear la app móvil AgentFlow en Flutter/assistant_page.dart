import 'package:flutter/material.dart';
import '../../domain/contracts.dart';
import '../../domain/assistant_contracts.dart';
import '../../services/assistant_adapters.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key, required this.memory, required this.secrets, required this.voiceProvider});
  final MemoryStore memory;
  final SecretStore secrets;
  final VoiceProvider voiceProvider;
  @override State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final input = TextEditingController();
  final keyInput = TextEditingController();
  final soulInput = TextEditingController();
  List<ChatMessage> messages = [];
  String soul = '';
  bool loading = true;
  bool sending = false;
  bool voiceEnabled = true;
  String? speakingText;
  String? apiKey;

  @override void initState() { super.initState(); _load(); }
  @override void dispose() { input.dispose(); keyInput.dispose(); soulInput.dispose(); super.dispose(); }

  Future<void> _load() async {
    messages = await widget.memory.readMessages();
    soul = await widget.memory.readSoul();
    apiKey = await widget.secrets.readApiKey();
    keyInput.text = apiKey ?? '';
    soulInput.text = soul;
    if (messages.isEmpty) messages = [ChatMessage(role: 'assistant', text: 'Hola, Piczadev. Soy tu compañera de operaciones. Puedo ayudarte a pensar, resumir y preparar tareas.', createdAt: DateTime.now())];
    if (mounted) setState(() => loading = false);
  }

  Future<void> _send() async {
    final text = input.text.trim();
    if (text.isEmpty || sending) return;
    input.clear();
    final userMessage = ChatMessage(role: 'user', text: text, createdAt: DateTime.now());
    setState(() { messages.add(userMessage); sending = true; });
    await widget.memory.appendMessage(userMessage);
    try {
      final provider = GeminiAiProvider(apiKey: apiKey ?? '');
      final context = messages.takeLast(12).map((item) => '${item.role}: ${item.text}').join('\n');
      final answer = await provider.complete('SOUl DE LA ASISTENTE:\n$soul\n\nMEMORIA RECIENTE:\n$context\n\nResponde al último mensaje con claridad y calidez.');
      final response = ChatMessage(role: 'assistant', text: answer, createdAt: DateTime.now());
      await widget.memory.appendMessage(response);
      if (mounted) setState(() => messages.add(response));
      if (voiceEnabled) await _speak(response.text);
    } catch (error) {
      if (mounted) setState(() => messages.add(ChatMessage(role: 'assistant', text: 'Todavía no estoy conectada. Abre Configuración y agrega tu API key de Gemini.', createdAt: DateTime.now())));
    } finally { if (mounted) setState(() => sending = false); }
  }

  Future<void> _speak(String text) async {
    if (!widget.voiceProvider.isConfigured || speakingText != null) return;
    if (mounted) setState(() => speakingText = text);
    try {
      await widget.voiceProvider.speak(text);
    } finally {
      if (mounted) setState(() => speakingText = null);
    }
  }

  Future<void> _saveSettings() async {
    await widget.secrets.saveApiKey(keyInput.text);
    await widget.memory.saveSoul(soulInput.text);
    apiKey = keyInput.text.trim(); soul = soulInput.text.trim();
    if (mounted) { Navigator.pop(context); setState(() {}); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Configuración guardada de forma local.'))); }
  }

  void _openSettings() => showModalBottomSheet(context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => Padding(padding: EdgeInsets.only(left: 20, right: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 24), child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Configuración del asistente', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)), const SizedBox(height: 6), Text('La API key se guarda en almacenamiento seguro del dispositivo.', style: TextStyle(color: Colors.blueGrey[300])), const SizedBox(height: 20), const Text('Proveedor activo'), const SizedBox(height: 8), const ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.auto_awesome, color: Color(0xFFB99CFF)), title: Text('Google Gemini'), subtitle: Text('gemini-2.0-flash · REST')), const SizedBox(height: 10), const Text('Gemini API key'), const SizedBox(height: 8), TextField(controller: keyInput, obscureText: true, decoration: const InputDecoration(hintText: 'AIza…', prefixIcon: Icon(Icons.key_outlined))), const SizedBox(height: 18), const Text('Voz de Astra'), const SizedBox(height: 8), ListTile(contentPadding: EdgeInsets.zero, leading: Icon(widget.voiceProvider.isConfigured ? Icons.record_voice_over : Icons.volume_off_outlined, color: const Color(0xFF70E0B2)), title: Text(widget.voiceProvider.isConfigured ? widget.voiceProvider.id : 'Sin proveedor conectado'), subtitle: Text(widget.voiceProvider.isConfigured ? 'TTS/STT disponible para el asistente.' : 'Inyecta un VoiceProvider para activar audio.'), trailing: Switch(value: voiceEnabled, onChanged: widget.voiceProvider.isConfigured ? (value) => setState(() => voiceEnabled = value) : null)), const SizedBox(height: 18), const Text('Soul / personalidad'), const SizedBox(height: 8), TextField(controller: soulInput, maxLines: 5, decoration: const InputDecoration(hintText: 'Cómo debe pensar, hablar y comportarse…')), const SizedBox(height: 18), const Text('Memoria local'), const SizedBox(height: 8), ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.memory_outlined, color: Color(0xFF70E0B2)), title: const Text('Conversaciones y contexto reciente'), subtitle: const Text('Se guarda localmente en SharedPreferences; sólo se envía al generar una respuesta.'), trailing: IconButton(onPressed: () async { await widget.memory.clearMessages(); if (mounted) setState(() => messages = []); }, icon: const Icon(Icons.delete_outline))), const SizedBox(height: 12), FilledButton.icon(onPressed: _saveSettings, icon: const Icon(Icons.save_outlined), label: const Text('Guardar configuración')),
  ]))));

  @override Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return DecoratedBox(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0B1018), Color(0xFF17122A)], begin: Alignment.topCenter, end: Alignment.bottomCenter)), child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 18, 14, 8), child: Row(children: [const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Mi asistente', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)), SizedBox(height: 4), Text('Tu espacio privado de pensamiento', style: TextStyle(color: Color(0xFFA7A6B8)))])), IconButton(onPressed: _openSettings, icon: const Icon(Icons.tune_rounded))])),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Container(height: 154, decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(colors: [Color(0xFF312354), Color(0xFF1A263F)]), border: Border.all(color: const Color(0xFF55427F))), child: Row(children: [ClipRRect(borderRadius: const BorderRadius.horizontal(left: Radius.circular(26)), child: Image.asset('assets/agentflow_companion.png', width: 145, height: 154, fit: BoxFit.cover)), const Expanded(child: Padding(padding: EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text('Astra', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)), SizedBox(height: 5), Text('Lista para ayudarte a convertir ideas en acciones.', style: TextStyle(color: Color(0xFFD6D0E8), height: 1.3)), SizedBox(height: 10), Row(children: [Icon(Icons.circle, size: 9, color: Color(0xFF70E0B2)), SizedBox(width: 6), Text('Gemini conectado', style: TextStyle(color: Color(0xFF70E0B2), fontSize: 12))])]))]))),
      const SizedBox(height: 14), Expanded(child: ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [if (messages.length > 1) ...messages.map(_bubble) else _emptyHint()])) ,
      Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 14), child: Row(children: [Expanded(child: TextField(controller: input, onSubmitted: (_) => _send(), decoration: const InputDecoration(hintText: 'Escribe algo para Astra…', prefixIcon: Icon(Icons.chat_bubble_outline)))), const SizedBox(width: 8), IconButton.filled(onPressed: sending ? null : _send, icon: sending ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.arrow_upward_rounded))])),
    ]));
  }

  Widget _bubble(ChatMessage message) => Align(alignment: message.role == 'user' ? Alignment.centerRight : Alignment.centerLeft, child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.fromLTRB(15, 12, 8, 8), constraints: const BoxConstraints(maxWidth: 330), decoration: BoxDecoration(color: message.role == 'user' ? const Color(0xFF6B52B5) : const Color(0xFF192337), borderRadius: BorderRadius.circular(18).copyWith(bottomRight: message.role == 'user' ? const Radius.circular(4) : null, bottomLeft: message.role != 'user' ? const Radius.circular(4) : null)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(message.text, style: const TextStyle(height: 1.35)), if (message.role == 'assistant') Align(alignment: Alignment.centerRight, child: IconButton(visualDensity: VisualDensity.compact, onPressed: widget.voiceProvider.isConfigured ? () => _speak(message.text) : null, icon: Icon(speakingText == message.text ? Icons.volume_up : Icons.volume_down_outlined, size: 18, color: const Color(0xFFB99CFF))))]));
  Widget _emptyHint() => const Padding(padding: EdgeInsets.only(top: 28), child: Column(children: [Icon(Icons.auto_awesome, size: 36, color: Color(0xFFB99CFF)), SizedBox(height: 10), Text('Pregúntame lo que necesites', style: TextStyle(color: Color(0xFFB7B1C8))) ]));
}
