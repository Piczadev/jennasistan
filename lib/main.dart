import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/local_agent_flow_repository.dart';
import 'presentation/app.dart';
import 'services/provider_adapters.dart';
import 'services/local_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(AgentFlowApp(
    repository: LocalAgentFlowRepository(preferences),
    voiceProvider: NoVoiceProvider(),
    notificationService: AndroidNotificationService(),
  ));
}
