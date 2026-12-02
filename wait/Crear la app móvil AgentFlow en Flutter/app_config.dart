class AppConfig {
  const AppConfig({this.mcpEndpoint, this.aiProviderId = 'none', this.voiceProviderId = 'none'});
  final String? mcpEndpoint;
  final String aiProviderId;
  final String voiceProviderId;

  bool get hasMcp => mcpEndpoint != null && mcpEndpoint!.trim().isNotEmpty;

  AppConfig copyWith({String? mcpEndpoint, String? aiProviderId, String? voiceProviderId}) => AppConfig(
        mcpEndpoint: mcpEndpoint ?? this.mcpEndpoint,
        aiProviderId: aiProviderId ?? this.aiProviderId,
        voiceProviderId: voiceProviderId ?? this.voiceProviderId,
      );
}
