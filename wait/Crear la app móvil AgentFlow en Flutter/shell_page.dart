import 'package:flutter/material.dart';
import '../../application/agent_flow_controller.dart';
import '../../data/repositories.dart';
import '../../domain/contracts.dart';
import '../../domain/models.dart';
import '../../services/assistant_adapters.dart';
import '../../services/local_notification_service.dart';
import 'assistant_page.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({required this.repository, required this.voiceProvider, required this.notifications, super.key});
  final AgentFlowRepository repository;
  final VoiceProvider voiceProvider;
  final NotificationService notifications;
  @override State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int index = 0;
  late final AgentFlowController controller;

  @override
  void initState() {
    super.initState();
    controller = AgentFlowController(repository: widget.repository, notifications: widget.notifications);
    controller.initialize();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: [AssistantPage(memory: LocalMemoryStore(), secrets: const SecureApiKeyStore(), voiceProvider: widget.voiceProvider), DashboardPage(controller: controller), AgentsPage(controller: controller), TasksPage(controller: controller), NewTaskPage(controller: controller), const AutomationsPage()][index]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (value) => setState(() => index = value),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'Astra'),
            NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Inicio'),
            NavigationDestination(icon: Icon(Icons.smart_toy_outlined), label: 'Agentes'),
            NavigationDestination(icon: Icon(Icons.task_alt), label: 'Tareas'),
            NavigationDestination(icon: Icon(Icons.add_circle_outline), label: 'Nueva'),
            NavigationDestination(icon: Icon(Icons.bolt_outlined), label: 'Reglas'),
          ],
        ),
      );
}

class PageHeader extends StatelessWidget {
  const PageHeader(this.title, {this.subtitle, super.key});
  final String title; final String? subtitle;
  @override Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          if (subtitle != null) ...[const SizedBox(height: 5), Text(subtitle!, style: TextStyle(color: Colors.blueGrey[200]))],
        ]),
      );
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({required this.controller, super.key});
  final AgentFlowController controller;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final state = controller.state;
          final waiting = controller.waitingTasks;
          return RefreshIndicator(
            onRefresh: controller.refresh,
            child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
              const PageHeader('AgentFlow', subtitle: 'Tu centro de operaciones por correo'),
              if (state.error != null) ErrorBanner(message: state.error!),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: OutlinedButton.icon(onPressed: () async { final granted = await controller.requestNotificationsPermission(); if (!context.mounted) return; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(granted ? 'Notificaciones activadas.' : 'Permiso de notificaciones no concedido.'))); }, icon: const Icon(Icons.notifications_none), label: const Text('Activar notificaciones'))),
              const SizedBox(height: 12),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Row(children: [
                Expanded(child: MetricCard(value: '${state.agents.length}', label: 'Agentes activos', icon: Icons.hub)),
                const SizedBox(width: 12), Expanded(child: MetricCard(value: '$waiting', label: 'Esperando respuesta', icon: Icons.schedule)),
              ])),
              const SizedBox(height: 25), const SectionTitle('Actividad de agentes'),
              ...state.agents.map((agent) => AgentCard(agent: agent)),
              const SizedBox(height: 22), const SectionTitle('Actividad reciente'),
              ...state.tasks.take(2).map((task) => TaskTile(task: task)),
            ],),
          );
        },
      );
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner({required this.message, super.key});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: Text(message, style: const TextStyle(color: Color(0xFFFF8A9B))));
}

class MetricCard extends StatelessWidget {
  const MetricCard({required this.value, required this.label, required this.icon, super.key});
  final String value, label; final IconData icon;
  @override Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: const Color(0xFF9B8CFF)), const SizedBox(height: 13), Text(value, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800)), Text(label, style: TextStyle(color: Colors.blueGrey[200], fontSize: 12)),
  ])));
}

class SectionTitle extends StatelessWidget { const SectionTitle(this.text, {super.key}); final String text; @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 10), child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))); }

class AgentCard extends StatelessWidget {
  const AgentCard({required this.agent, super.key}); final Agent agent;
  @override Widget build(BuildContext context) => Card(margin: const EdgeInsets.fromLTRB(20, 0, 20, 10), child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
    CircleAvatar(backgroundColor: const Color(0xFF292455), child: Text(agent.name[0], style: const TextStyle(color: Color(0xFFBFB5FF), fontWeight: FontWeight.bold))), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(agent.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), const SizedBox(height: 3), Text(agent.email, style: TextStyle(color: Colors.blueGrey[200], fontSize: 12)), const SizedBox(height: 8), Row(children: [const Icon(Icons.circle, color: Color(0xFF6FE0B1), size: 9), const SizedBox(width: 5), Text(agent.status, style: const TextStyle(color: Color(0xFF6FE0B1), fontSize: 12)), const Spacer(), Text('${agent.waiting} en espera', style: const TextStyle(color: Color(0xFFFFB454), fontSize: 12))]),
    ])), const Icon(Icons.chevron_right, color: Colors.blueGrey),
  ])));
}

class AgentsPage extends StatelessWidget {
  const AgentsPage({required this.controller, super.key});
  final AgentFlowController controller;
  @override Widget build(BuildContext context) => AnimatedBuilder(animation: controller, builder: (context, _) { final agents = controller.state.agents; return ListView(children: [const PageHeader('Agentes', subtitle: 'Conexiones autorizadas y contexto persistente'), ...agents.map((agent) => Card(margin: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: ExpansionTile(leading: CircleAvatar(child: Text(agent.name[0])), title: Text(agent.name, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(agent.email), childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18), children: [InfoLine(label: 'Autorización', value: agent.authorized ? 'Autorizado' : 'Pendiente', good: agent.authorized), InfoLine(label: 'Flujo', value: agent.workflow), InfoLine(label: 'Instrucciones permanentes', value: agent.instruction)]))) ]); });
}

class InfoLine extends StatelessWidget { const InfoLine({required this.label, required this.value, this.good = false, super.key}); final String label, value; final bool good; @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label.toUpperCase(), style: TextStyle(fontSize: 10, color: Colors.blueGrey[300], letterSpacing: 1)), const SizedBox(height: 3), Text(value, style: TextStyle(color: good ? const Color(0xFF6FE0B1) : Colors.white))])); }

class TasksPage extends StatefulWidget { const TasksPage({required this.controller, super.key}); final AgentFlowController controller; @override State<TasksPage> createState() => _TasksPageState(); }
class _TasksPageState extends State<TasksPage> {
  TaskStatus? filter;
  @override Widget build(BuildContext context) { return AnimatedBuilder(animation: widget.controller, builder: (context, _) { final visibleTasks = widget.controller.tasksByStatus(filter); return Column(children: [
    const PageHeader('Tareas', subtitle: 'Seguimiento de delegaciones y respuestas'), SizedBox(height: 42, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [ChoiceChip(label: Text('Todas'), selected: filter == null, onSelected: (_) => setState(() => filter = null)), ...TaskStatus.values.map((status) => Padding(padding: const EdgeInsets.only(left: 8), child: ChoiceChip(label: Text(status.label), selected: filter == status, onSelected: (_) => setState(() => filter = status))))])),
    const SizedBox(height: 12), Expanded(child: ListView(padding: const EdgeInsets.only(bottom: 20), children: visibleTasks.map((task) => TaskTile(task: task, onTap: () => showModalBottomSheet(context: context, showDragHandle: true, builder: (_) => TaskDetail(task: task))).toList())),
  ]); }); }
}

class TaskTile extends StatelessWidget { const TaskTile({required this.task, this.onTap, super.key}); final AgentTask task; final VoidCallback? onTap; @override Widget build(BuildContext context) => Card(margin: const EdgeInsets.fromLTRB(20, 0, 20, 10), child: ListTile(onTap: onTap, title: Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Padding(padding: const EdgeInsets.only(top: 7), child: Text('${task.agent} · ${task.updated}')), trailing: StatusPill(status: task.status))); }

class StatusPill extends StatelessWidget { const StatusPill({required this.status, super.key}); final TaskStatus status; @override Widget build(BuildContext context) { final color = switch (status) { TaskStatus.draft => const Color(0xFF8993A4), TaskStatus.sent => const Color(0xFF6D8BFF), TaskStatus.inProgress => const Color(0xFFFFB454), TaskStatus.replied => const Color(0xFF6FE0B1), TaskStatus.completed => const Color(0xFF53C5E8), TaskStatus.blocked => const Color(0xFFFF6B7A) }; return Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: color.withOpacity(.15), borderRadius: BorderRadius.circular(10)), child: Text(status.label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700))); } }

class TaskDetail extends StatelessWidget { const TaskDetail({required this.task, super.key}); final AgentTask task; @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 30), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(task.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 12), StatusPill(status: task.status), const SizedBox(height: 20), Text(task.description), if (task.response != null) ...[const SizedBox(height: 20), const Text('Respuesta del agente', style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 7), Text(task.response!, style: TextStyle(color: Colors.blueGrey[100]))]])); }

class NewTaskPage extends StatefulWidget { const NewTaskPage({required this.controller, super.key}); final AgentFlowController controller; @override State<NewTaskPage> createState() => _NewTaskPageState(); }
class _NewTaskPageState extends State<NewTaskPage> {
  String selected = 'Manus'; final title = TextEditingController(); final instructions = TextEditingController();
  @override void dispose() { title.dispose(); instructions.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => AnimatedBuilder(animation: widget.controller, builder: (context, _) { final agents = widget.controller.state.agents; return ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 30), children: [Text('Nueva tarea', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)), const SizedBox(height: 5), Text('Genera un correo listo para enviar', style: TextStyle(color: Colors.blueGrey[200])), const SizedBox(height: 28), const Text('Agente'), const SizedBox(height: 8), DropdownButtonFormField<String>(value: agents.any((agent) => agent.name == selected) ? selected : null, decoration: const InputDecoration(prefixIcon: Icon(Icons.smart_toy_outlined)), items: agents.map((agent) => DropdownMenuItem(value: agent.name, child: Text(agent.name))).toList(), onChanged: (value) => setState(() => selected = value!)), const SizedBox(height: 18), const Text('Título'), const SizedBox(height: 8), TextField(controller: title, decoration: const InputDecoration(hintText: 'Ej. Investigar mercado de agentes')), const SizedBox(height: 18), const Text('Instrucciones'), const SizedBox(height: 8), TextField(controller: instructions, maxLines: 6, decoration: const InputDecoration(hintText: 'Describe el resultado esperado, fuentes y formato de entrega')), const SizedBox(height: 24), FilledButton.icon(onPressed: widget.controller.state.isBusy || agents.isEmpty ? null : () async { if (title.text.trim().isEmpty) return; final agent = agents.firstWhere((item) => item.name == selected, orElse: () => agents.first); await widget.controller.createTask(agent: agent, title: title.text, instructions: instructions.text); if (!context.mounted) return; title.clear(); instructions.clear(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Borrador creado y guardado localmente.'))); }, icon: const Icon(Icons.mail_outline), label: const Padding(padding: EdgeInsets.all(14), child: Text('Generar correo de tarea'))), const SizedBox(height: 14), OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.code), label: const Text('Ver payload MCP'))]); });
}

class AutomationsPage extends StatefulWidget { const AutomationsPage({super.key}); @override State<AutomationsPage> createState() => _AutomationsPageState(); }
class _AutomationsPageState extends State<AutomationsPage> { @override Widget build(BuildContext context) => ListView(children: [const PageHeader('Automatizaciones', subtitle: 'Reglas que mantienen tu operación en marcha'), ...demoRules.map((rule) => Card(margin: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: SwitchListTile(value: rule.enabled, onChanged: (value) => setState(() => rule.enabled = value), title: Text(rule.name, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text('${rule.description}\n${rule.schedule}')), secondary: const Icon(Icons.bolt_outlined))))]); }
