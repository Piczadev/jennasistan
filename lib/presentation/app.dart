import 'package:flutter/material.dart';
import '../domain/contracts.dart';
import '../services/local_notification_service.dart';
import 'pages/shell_page.dart';

class AgentFlowApp extends StatelessWidget {
  const AgentFlowApp({required this.repository, required this.voiceProvider, required this.notificationService, super.key});
  final AgentFlowRepository repository;
  final VoiceProvider voiceProvider;
  final LocalNotificationService notificationService;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'AgentFlow',
        theme: ThemeData.dark(useMaterial3: true).copyWith(
          scaffoldBackgroundColor: const Color(0xFF0B1018),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C6CFF), brightness: Brightness.dark),
          cardTheme: CardThemeData(color: const Color(0xFF151D2B), margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), elevation: 0),
          navigationBarTheme: NavigationBarThemeData(backgroundColor: const Color(0xFF101722), indicatorColor: const Color(0xFF3A2E69), labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.blueGrey[100]))),
          filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), backgroundColor: const Color(0xFF765BE3), foregroundColor: Colors.white)),
          inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: const Color(0xFF151D2B), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
        ),
        home: ShellPage(repository: repository, voiceProvider: voiceProvider, notificationService: notificationService),
      );
}
