import 'package:flutter/material.dart';
import '../domain/contracts.dart';
import '../services/local_notification_service.dart';
import 'pages/shell_page.dart';

class AgentFlowApp extends StatelessWidget {
  const AgentFlowApp({required this.repository, required this.voiceProvider, required this.notifications, super.key});
  final AgentFlowRepository repository;
  final VoiceProvider voiceProvider;
  final NotificationService notifications;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'AgentFlow',
        theme: ThemeData.dark(useMaterial3: true).copyWith(
          scaffoldBackgroundColor: const Color(0xFF0B1018),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C6CFF), brightness: Brightness.dark),
          cardTheme: const CardThemeData(color: Color(0xFF151D2B), margin: EdgeInsets.zero),
          inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: const Color(0xFF151D2B), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
        ),
        home: ShellPage(repository: repository, voiceProvider: voiceProvider, notifications: notifications),
      );
}
