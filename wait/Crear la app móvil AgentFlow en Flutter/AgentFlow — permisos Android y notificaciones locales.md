# AgentFlow — permisos Android y notificaciones locales

## Dependencias añadidas

`pubspec.yaml` ya incluye:

```yaml
flutter_local_notifications: ^19.0.0
permission_handler: ^12.0.0
```

Después de generar el scaffold Android y tener Flutter instalado:

```bash
cd /home/ubuntu/agentflow
flutter pub get
flutter analyze
```

## Servicio implementado

El código está en:

```text
lib/services/local_notification_service.dart
```

Incluye:

- `NotificationService`: contrato independiente del vendor.
- `AndroidNotificationService`: implementación con `flutter_local_notifications`.
- `NoNotificationService`: adaptador nulo para tests o plataformas no configuradas.
- Canal `agentflow_tasks`.
- Notificaciones para respuestas de agentes.
- Notificaciones para tareas demoradas.
- Payload `task:<taskId>` para abrir el detalle de la tarea.
- IDs deterministas para evitar duplicar la misma alerta.

Uso básico:

```dart
final notifications = AndroidNotificationService();
await notifications.initialize();
final granted = await notifications.requestPermission();

if (granted) {
  await notifications.showTaskReply(
    taskId: task.id,
    title: 'Respuesta de ${task.agent}',
    body: task.response ?? 'Hay una nueva respuesta disponible.',
  );
}
```

La solicitud de permiso debe ocurrir después de una acción explícita del usuario, por ejemplo al activar “Notificaciones de tareas” en Configuración. No conviene pedirlo inmediatamente al abrir Astra.

## AndroidManifest.xml

Después de ejecutar `flutter create --platforms=android .`, editar:

```text
android/app/src/main/AndroidManifest.xml
```

Añadir estos permisos directamente dentro de `<manifest>` y fuera de `<application>`:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.VIBRATE" />
```

`POST_NOTIFICATIONS` se solicita en runtime en Android 13 o superior. `RECEIVE_BOOT_COMPLETED` sólo debe mantenerse si AgentFlow va a reprogramar trabajos después de reiniciar el dispositivo.

Para una primera versión que sólo muestra notificaciones cuando la app está activa, se puede omitir `RECEIVE_BOOT_COMPLETED`.

## MainActivity.kt

El scaffold estándar normalmente crea:

```text
android/app/src/main/kotlin/<package>/MainActivity.kt
```

La primera versión puede conservar la actividad Flutter estándar:

```kotlin
package com.example.agentflow

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity()
```

No es necesario añadir un `MethodChannel` para las notificaciones básicas. El plugin gestiona el puente Android. Un `MethodChannel` sólo será necesario para capacidades nativas que el plugin no cubra, como un servicio persistente propio o integración especial con intents.

## Gradle y compileSdk

El proyecto debe usar un `compileSdk` compatible con el plugin de notificaciones y Android 13+. En el scaffold reciente de Flutter, conservar los valores generados por Flutter. Si el proyecto es antiguo, revisar:

```text
android/app/build.gradle
android/settings.gradle
```

Reglas prácticas:

- `compileSdk` igual o superior al API requerido por el plugin instalado.
- `minSdk` compatible con los dispositivos objetivo de AgentFlow.
- No editar manualmente versiones de Kotlin o AGP si Flutter ya las administra correctamente.
- Ejecutar siempre `flutter clean` después de cambiar la capa Gradle.

## Configuración de inicialización

Crear el servicio una sola vez en el composition root, no dentro de cada pantalla:

```dart
final notificationService = AndroidNotificationService();
await notificationService.initialize();
```

Luego inyectarlo en `AgentFlowApp`, `AgentFlowController` o un coordinador de aplicación:

```dart
AgentFlowApp(
  repository: repository,
  voiceProvider: voiceProvider,
  notificationService: notificationService,
)
```

La pantalla debe llamar a un caso de uso o controller; no debe conocer `FlutterLocalNotificationsPlugin`.

## Flujo recomendado de permisos

```text
Usuario abre Configuración
  ↓
Activa “Notificaciones de tareas”
  ↓
AgentFlowController.requestNotificationsPermission()
  ↓
NotificationService.requestPermission()
  ↓
Se guarda el resultado y se muestra el estado en UI
```

Estados útiles para la UI:

- `unknown`: nunca se preguntó.
- `granted`: permiso concedido.
- `denied`: permiso rechazado, todavía puede reintentarse.
- `permanentlyDenied`: abrir ajustes del sistema.
- `disabledInApp`: permiso del sistema existe, pero el usuario desactivó notificaciones de AgentFlow.

`permission_handler` permite consultar estos estados. La lógica de producto debe distinguir “permiso del sistema” de “preferencia interna de AgentFlow”.

## AgentFlowController

El controller está en:

```text
lib/application/agent_flow_controller.dart
```

Su responsabilidad es coordinar:

- `initialize()` para cargar el estado inicial.
- `refresh()` para consultar agentes y tareas.
- `createTask()` para crear y persistir una tarea.
- `setTaskStatus()` para modificar el estado.
- `checkReplies()` para sincronizar respuestas.
- `tasksByStatus()` para filtros de UI.
- `waitingTasks` para el contador del dashboard.

El controller no conoce `SharedPreferences`, Flutter notifications ni widgets. Sólo conoce `AgentFlowRepository` y, en una siguiente iteración, `NotificationService` como dependencia adicional.

## Evolución recomendada del controller

El siguiente paso es añadir:

```dart
Future<bool> requestNotificationsPermission();
Future<void> notifyTaskReply(AgentTask task);
Future<void> notifyDelayedTask(AgentTask task);
```

Después, `checkReplies()` podrá:

1. Capturar una copia de los estados anteriores.
2. Consultar el repositorio.
3. Detectar tareas que pasaron a `replied`.
4. Emitir una notificación sólo para esos cambios.
5. Persistir `lastSyncAt` para evitar alertas duplicadas.

La comparación debe hacerse por `task.id` y por una huella de respuesta, no sólo por posición en la lista.

## Notificación al tocarla

El payload generado por el servicio tiene este formato:

```text
task:<taskId>
```

Registrar un callback en `initialize()` para que el router abra el detalle correcto. La navegación debe ocurrir después de que `MaterialApp` y el `Navigator` estén montados; guardar temporalmente el payload si la app se abrió desde estado terminado.

## Android 13, batería y background

Las notificaciones locales no implican automáticamente sincronización en segundo plano. Son dos problemas distintos:

- Mostrar una notificación: `flutter_local_notifications`.
- Ejecutar `checkReplies()` sin que el usuario abra la app: scheduler/background adapter.

Para la primera versión Android:

1. Implementar notificaciones cuando la app está activa.
2. Añadir sincronización manual con pull-to-refresh.
3. Después incorporar un scheduler periódico.
4. Sólo usar foreground service si el caso de uso requiere ejecución continua real.

No pedir permisos de batería, ubicación o ejecución continua sin una funcionalidad concreta que los justifique.

## Checklist de validación en Android

```bash
cd /home/ubuntu/agentflow
flutter pub get
flutter clean
flutter run -d <android-device-id>
```

Validar manualmente:

- Android 12: el canal aparece y la notificación se muestra.
- Android 13+: aparece el prompt de `POST_NOTIFICATIONS` después de activar la opción.
- Permiso rechazado: la app sigue funcionando sin crashear.
- Tocar una notificación: abre la tarea correcta.
- Dos respuestas iguales: no generan duplicados.
- Reiniciar la app: agentes y tareas permanecen.
- Revocar permiso desde Ajustes: AgentFlow muestra estado degradado y no falla.

## Limitación del sandbox actual

Este entorno no incluye Flutter, Dart ni Android SDK, y el directorio `android/` aún no contiene el scaffold nativo. Por tanto, los archivos de Dart y la configuración están preparados, pero la validación final debe ejecutarse en una máquina con Flutter y Android SDK instalados.
