import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/contracts.dart';
import '../../domain/assistant_contracts.dart';
import '../../services/assistant_adapters.dart';

enum AstraAnimationState { idle, waving, thinking, talking }

class AssistantPage extends StatefulWidget {
  const AssistantPage({required this.memory, required this.secrets, required this.voiceProvider, super.key});
  final MemoryStore memory;
  final SecretStore secrets;
  final VoiceProvider voiceProvider;
  @override State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> with SingleTickerProviderStateMixin {
  final input = TextEditingController();
  final keyInput = TextEditingController();
  final soulInput = TextEditingController();
  List<ChatMessage> messages = [];
  String soul = '';
  String? apiKey;
  String? speakingText;
  bool loading = true;
  bool sending = false;
  bool voiceEnabled = true;
  AstraAnimationState characterState = AstraAnimationState.idle;
  Timer? characterStateTimer;
  late final AnimationController ambientController;

  double get ambientWave => math.sin(ambientController.value * math.pi);

  @override
  void initState() {
    super.initState();
    ambientController = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600))..repeat(reverse: true);
    _load();
  }
  @override
  void dispose() { characterStateTimer?.cancel(); ambientController.dispose(); input.dispose(); keyInput.dispose(); soulInput.dispose(); super.dispose(); }

  void _setCharacterState(AstraAnimationState state, {Duration? resetAfter}) {
    characterStateTimer?.cancel();
    if (mounted) setState(() => characterState = state);
    if (resetAfter != null) {
      characterStateTimer = Timer(resetAfter, () {
        if (mounted) setState(() => characterState = AstraAnimationState.idle);
      });
    }
  }

  void _greetAstra() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.mediumImpact();
    _setCharacterState(AstraAnimationState.waving, resetAfter: const Duration(milliseconds: 1800));
  }

  String get characterStateLabel => switch (characterState) {
        AstraAnimationState.idle => 'Lista para ayudarte',
        AstraAnimationState.waving => '¡Hola, Piczadev!',
        AstraAnimationState.thinking => 'Procesando tu idea…',
        AstraAnimationState.talking => 'Tengo una respuesta para ti',
      };

  IconData get characterStateIcon => switch (characterState) {
        AstraAnimationState.idle => Icons.auto_awesome,
        AstraAnimationState.waving => Icons.waving_hand,
        AstraAnimationState.thinking => Icons.psychology,
        AstraAnimationState.talking => Icons.forum_rounded,
      };

  Future<void> _load() async {
    messages = await widget.memory.readMessages();
    soul = await widget.memory.readSoul();
    apiKey = await widget.secrets.readApiKey();
    keyInput.text = apiKey ?? '';
    soulInput.text = soul;
    if (messages.isEmpty) {
      messages = [ChatMessage(role: 'assistant', text: 'Hola, Piczadev. Soy Astra, tu compañera de operaciones.', createdAt: DateTime.now())];
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _send() async {
    final text = input.text.trim();
    if (text.isEmpty || sending) return;
    input.clear();
    final userMessage = ChatMessage(role: 'user', text: text, createdAt: DateTime.now());
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
    _setCharacterState(AstraAnimationState.thinking);
    setState(() { messages.add(userMessage); sending = true; });
    await widget.memory.appendMessage(userMessage);
    try {
      final recent = messages.length <= 12 ? messages : messages.sublist(messages.length - 12);
      final context = recent.map((item) => '${item.role}: ${item.text}').join('\n');
      final answer = await GeminiAiProvider(apiKey: apiKey ?? '').complete('SOUL DE LA ASISTENTE:\n$soul\n\nMEMORIA RECIENTE:\n$context\n\nResponde con claridad y calidez.');
      final response = ChatMessage(role: 'assistant', text: answer, createdAt: DateTime.now());
      await widget.memory.appendMessage(response);
      _setCharacterState(AstraAnimationState.talking, resetAfter: const Duration(milliseconds: 2600));
      HapticFeedback.lightImpact();
      if (mounted) setState(() => messages.add(response));
      if (voiceEnabled) await _speak(response.text);
    } catch (_) {
      if (mounted) setState(() => messages.add(ChatMessage(role: 'assistant', text: 'Todavía no estoy conectada. Abre Configuración y agrega tu API key de Gemini.', createdAt: DateTime.now())));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> _speak(String text) async {
    if (!widget.voiceProvider.isConfigured || speakingText != null) return;
    setState(() => speakingText = text);
    try { await widget.voiceProvider.speak(text); } finally { if (mounted) setState(() => speakingText = null); }
  }

  Future<void> _saveSettings() async {
    await widget.secrets.saveApiKey(keyInput.text);
    await widget.memory.saveSoul(soulInput.text);
    apiKey = keyInput.text.trim();
    soul = soulInput.text.trim();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Configuración guardada de forma local.')));
  }

  void _openSettings() => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.of(context).viewInsets.bottom + 24),
          child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Configuración del asistente', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 16), const Text('Gemini API key'), const SizedBox(height: 8),
            TextField(controller: keyInput, obscureText: true, decoration: const InputDecoration(hintText: 'AIza…', prefixIcon: Icon(Icons.key_outlined))),
            const SizedBox(height: 18), const Text('Soul / personalidad'), const SizedBox(height: 8),
            TextField(controller: soulInput, maxLines: 5, decoration: const InputDecoration(hintText: 'Cómo debe pensar, hablar y comportarse…')),
            const SizedBox(height: 18), ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.memory_outlined), title: const Text('Memoria local'), subtitle: const Text('Conversaciones y contexto reciente en SharedPreferences.'), trailing: IconButton(onPressed: () async { await widget.memory.clearMessages(); if (mounted) setState(() => messages = []); }, icon: const Icon(Icons.delete_outline))),
            const SizedBox(height: 12), FilledButton.icon(onPressed: _saveSettings, icon: const Icon(Icons.save_outlined), label: const Text('Guardar configuración')),
          ])),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final header = Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 14, 8),
      child: Row(children: [
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Mi asistente', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          SizedBox(height: 4), Text('Tu espacio privado de pensamiento', style: TextStyle(color: Color(0xFFA7A6B8))),
        ])),
        IconButton(onPressed: _openSettings, icon: const Icon(Icons.tune_rounded)),
      ]),
    );
    final avatar = AnimatedBuilder(
      animation: ambientController,
      builder: (context, _) {
        final wave = ambientWave;
        final motion = switch (characterState) {
          AstraAnimationState.idle => wave,
          AstraAnimationState.waving => math.sin(ambientController.value * math.pi * 3).abs(),
          AstraAnimationState.thinking => .35 + (wave * .4),
          AstraAnimationState.talking => .55 + (wave * .9),
        };
        final rotation = switch (characterState) {
          AstraAnimationState.idle => (wave - .5) * .018,
          AstraAnimationState.waving => math.sin(ambientController.value * math.pi * 3) * .035,
          AstraAnimationState.thinking => (wave - .5) * -.028,
          AstraAnimationState.talking => math.sin(ambientController.value * math.pi * 2) * .012,
        };
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Transform.translate(
            offset: Offset(0, -3 * motion),
            child: Transform.scale(
              scale: 1 + (motion * .008),
              child: Container(
                height: 154,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: const LinearGradient(colors: [Color(0xFF33245D), Color(0xFF172B45)]),
                  border: Border.all(color: Color(0xFF705AC0).withValues(alpha: .7)),
                  boxShadow: [BoxShadow(color: const Color(0xFF7C55FF).withValues(alpha: .14 + (motion * .12)), blurRadius: 24 + (motion * 14), spreadRadius: 1)],
                ),
                clipBehavior: Clip.antiAlias,
                child: GestureDetector(
                  onTap: _greetAstra,
                  behavior: HitTestBehavior.opaque,
                  child: Row(children: [
                  Stack(alignment: Alignment.center, children: [
                    Positioned(width: 150 + (motion * 18), height: 150 + (motion * 18), child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFAA7CFF).withValues(alpha: .07 + (motion * .06))))),
                    Transform.rotate(angle: rotation, child: ClipRRect(borderRadius: const BorderRadius.horizontal(left: Radius.circular(26)), child: Image.asset('assets/agentflow_companion.png', width: 145, height: 154, fit: BoxFit.cover))),
                    Positioned(top: 18 + (motion * 12), right: 12, child: _GlowDot(opacity: .55 + (motion * .35))),
                  ]),
                  Expanded(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('Astra', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)), SizedBox(height: 5),
                    Text('Lista para convertir ideas en acciones.', style: TextStyle(color: Color(0xFFD6D0E8))), SizedBox(height: 10),
                    Row(children: [Icon(characterStateIcon, size: 15, color: Color(0xFF70E0B2)), SizedBox(width: 6), Flexible(child: Text(characterStateLabel, overflow: TextOverflow.ellipsis, style: TextStyle(color: Color(0xFF70E0B2), fontSize: 12)))]),
                  ]))),
                ]),
                ),
              ),
            ),
          ),
        );
      },
    );
    final composer = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: Row(children: [
        Expanded(child: TextField(controller: input, onSubmitted: (_) => _send(), decoration: const InputDecoration(hintText: 'Escribe algo para Astra…', prefixIcon: Icon(Icons.chat_bubble_outline)))),
        const SizedBox(width: 8), IconButton.filled(onPressed: sending ? null : _send, icon: sending ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.arrow_upward_rounded)),
      ]),
    );
    return AnimatedBuilder(
      animation: ambientController,
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(const Color(0xFF0B1018), const Color(0xFF17122A), ambientWave)!, const Color(0xFF0B1018)])),
        child: child,
      ),
      child: Column(children: [header, avatar, const SizedBox(height: 14), Expanded(child: ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: messages.map(_bubble).toList())), composer]),
    );
  }

  Widget _bubble(ChatMessage message) {
    final bubble = Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(15, 12, 8, 8),
      constraints: const BoxConstraints(maxWidth: 330),
      decoration: BoxDecoration(
        color: message.role == 'user' ? const Color(0xFF6B52B5) : const Color(0xFF192337),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(message.text),
        if (message.role == 'assistant') Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: widget.voiceProvider.isConfigured ? () => _speak(message.text) : null,
            icon: Icon(speakingText == message.text ? Icons.volume_up : Icons.volume_down_outlined, size: 18),
          ),
        ),
      ]),
    );
    return Align(alignment: message.role == 'user' ? Alignment.centerRight : Alignment.centerLeft, child: bubble);
  }
}

class _GlowDot extends StatelessWidget {
  const _GlowDot({required this.opacity});
  final double opacity;

  @override
  Widget build(BuildContext context) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF76F5D0).withValues(alpha: opacity), boxShadow: [BoxShadow(color: const Color(0xFF76F5D0).withValues(alpha: opacity * .7), blurRadius: 12, spreadRadius: 3)]),
      );
}
