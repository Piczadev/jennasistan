import 'package:flutter/material.dart';
import 'data/local_agent_flow_repository.dart';
import 'services/provider_adapters.dart';
import 'services/local_notification_service.dart';
import 'presentation/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await LocalAgentFlowRepository.open();
  runApp(AgentFlowApp(
    repository: repository,
    voiceProvider: NoVoiceProvider(),
    notifications: AndroidNotificationService(),
  ));
}
