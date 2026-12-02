import 'package:flutter_test/flutter_test.dart';
import 'package:agentflow/domain/models.dart';

void main() {
  test('los estados de tarea tienen etiquetas en español', () {
    expect(TaskStatus.inProgress.label, 'En curso');
    expect(TaskStatus.completed.label, 'Completada');
  });
}
