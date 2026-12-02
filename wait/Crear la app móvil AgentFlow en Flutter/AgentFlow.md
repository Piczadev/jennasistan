# AgentFlow

AgentFlow es un MVP móvil multiplataforma para una asistente 2D anime llamada **Astra**. La app permite conversar con un proveedor de IA, conservar memoria local y editar la personalidad (`soul`) sin acoplar la interfaz a un proveedor específico.

## Implementado en esta versión

- **Gemini real vía REST:** `GeminiAiProvider` usando `gemini-2.0-flash`.
- **Configuración desde UI:** API key, proveedor activo y personalidad editable.
- **Memoria local:** mensajes recientes persistidos en `SharedPreferences`.
- **Estado operativo local:** agentes y tareas persistidos como JSON en `SharedPreferences`; las nuevas tareas sobreviven al reinicio de la app.
- **Credencial segura:** API key guardada mediante `flutter_secure_storage`.
- **UI 2D anime:** avatar original de Astra, chat, estados de conexión y panel de configuración.
- **Arquitectura extensible:** los puertos `AiProvider`, `MemoryStore`, `SecretStore` y `VoiceProvider` permiten sustituir cada pieza.
- **Capa de voz integrada:** `AssistantPage` acepta un `VoiceProvider`, puede reproducir automáticamente la respuesta de Astra y ofrece un botón de reproducción en cada mensaje. El MVP arranca con `NoVoiceProvider` para no imponer un vendor.
- **Controller de aplicación:** `AgentFlowController` coordina carga, refresh, creación de tareas, cambios de estado y detección de nuevas respuestas.
- **Notificaciones Android preparadas:** `AndroidNotificationService` crea el canal de tareas, solicita `POST_NOTIFICATIONS` y muestra alertas de respuestas o demoras.
- **MCP apartado:** los contratos y repositorios MCP permanecen como diseño teórico; no se ejecutan ni se conectan en esta fase.

## Arquitectura

```text
lib/
├── application/
│   └── agent_flow_controller.dart  # Estado y casos de uso para la UI
├── core/config/                 # Configuración general
├── domain/
│   ├── models.dart              # Agentes, tareas y automatizaciones
│   ├── contracts.dart           # Repository, MCP, IA y voz
│   └── assistant_contracts.dart # ChatMessage, MemoryStore y SecretStore
├── data/                        # Demo y repositorio MCP teórico
├── services/
│   ├── assistant_adapters.dart  # Gemini, memoria local y secure storage
│   ├── local_agent_flow_repository.dart # Persistencia local de agentes y tareas
│   └── provider_adapters.dart   # Adaptadores nulos de IA/voz y transporte MCP teórico
└── presentation/
    ├── app.dart                 # Tema Material 3 oscuro
    └── pages/
        ├── assistant_page.dart # Astra: chat, soul, memoria y configuración
        └── shell_page.dart     # Navegación y módulos operativos
```

La guía detallada de permisos y notificaciones está en [`ANDROID_PERMISSIONS_NOTIFICATIONS.md`](ANDROID_PERMISSIONS_NOTIFICATIONS.md). El controller y el servicio de notificaciones se mantienen fuera de los widgets para que la UI pueda cambiar sin alterar la persistencia o el Android runtime.

## Cómo funciona Gemini

El flujo de una respuesta es:

1. El usuario escribe en `AssistantPage`.
2. El mensaje se guarda localmente mediante `MemoryStore`.
3. Se crea un contexto compacto con el `soul` y los últimos mensajes.
4. `GeminiAiProvider.complete()` llama a:

```text
POST https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent
```

5. La respuesta se guarda como otro `ChatMessage` local y se muestra en la conversación.
6. Si existe un `VoiceProvider` configurado y la opción de voz está activa, la respuesta se envía a `VoiceProvider.speak()`. El botón de altavoz de cada burbuja permite repetirla.

## Voz modular: TTS y STT

La app no incluye una cuenta ni una API key de voz. La infraestructura queda desacoplada mediante:

```dart
abstract interface class VoiceProvider {
  String get id;
  bool get isConfigured;
  Future<void> speak(String text);
  Future<String> transcribe(String audioPath);
}
```

Para conectar un proveedor, implementa este contrato y pásalo desde `main.dart`:

```dart
runApp(AgentFlowApp(
  repository: DemoAgentFlowRepository(),
  voiceProvider: MiVoiceProvider(apiKey: voiceKey),
));
```

El adaptador puede llamar un endpoint propio, ElevenLabs, Azure Speech, Google Cloud TTS, un motor local o cualquier gateway compatible. La UI no conoce el proveedor. `speak()` se usa para TTS; `transcribe()` queda preparado para añadir un botón de micrófono y convertir voz a texto sin modificar el dominio.

### Diseño de voz de Astra

- Timbre: femenino, cálido, claro y ligeramente juvenil; evitar una actuación exagerada.
- Idioma principal: `es-MX`.
- Ritmo: conversacional, pausas naturales y frases cortas.
- Personalidad: compañera de operaciones, segura y amable; no infantilizar la voz.
- Voz de referencia para pruebas TTS: `Sulafat` o `Vindemiatrix` en un proveedor que ofrezca voces equivalentes.

Para el video y narración de la propuesta, el prompt completo se encuentra en [`ASTRA_VIDEO_HIGGSFIELD_PROMPTS.md`](ASTRA_VIDEO_HIGGSFIELD_PROMPTS.md).

### Configurar la API key

Desde el teléfono, abre **Astra → botón de ajustes → Gemini API key**, introduce una key de Google AI Studio y pulsa **Guardar configuración**.

Para instalar y ejecutar:

```bash
cd /home/ubuntu/agentflow
flutter pub get
flutter analyze
flutter run
```

Android:

```bash
flutter devices
flutter run -d <android-device-id>
flutter build apk --release
```

iOS, en macOS con Xcode:

```bash
flutter devices
flutter run -d <ios-device-id>
flutter build ipa --release
```

### Nota de seguridad

Esta implementación permite que el MVP funcione directamente desde el dispositivo, pero una API key dentro de una app móvil puede extraerse mediante ingeniería inversa. Para producción se recomienda sustituir `GeminiAiProvider` por un proxy backend autenticado y enviar desde la app sólo un token de sesión de corta duración.

## Memoria, texto y soul

- `soul`: se almacena localmente con la clave `agentflow.soul`.
- Mensajes: se almacenan localmente con la clave `agentflow.messages`, limitados a los últimos 80.
- API key: se almacena en `flutter_secure_storage` con la clave `agentflow.gemini.api_key`.
- El botón de borrar memoria elimina los mensajes locales; no borra el `soul` ni la API key.

La implementación actual no usa una base vectorial ni sincroniza la memoria con la nube. Esto es intencional para mantener privacidad y simplicidad en el MVP.

## Android-first

La primera versión prioriza Android. El dominio es multiplataforma, pero el runtime inicial está pensado para añadir notificaciones, sincronización periódica, intents, micrófono y tareas en segundo plano con adaptadores específicos de Android.

El repositorio operativo inicial es `LocalAgentFlowRepository`, que restaura agentes y tareas desde `SharedPreferences`. Las pantallas Dashboard, Agentes y Tareas ya consultan el repositorio, mientras que MCP continúa separado.

La guía de implementación por fases está en [`ANDROID_FIRST_ROADMAP.md`](ANDROID_FIRST_ROADMAP.md).

## MCP: sólo teórico en esta fase

Los contratos existentes siguen preparados para una fase posterior:

- `list_agents`
- `delegate_task`
- `check_replies`
- `get_task_status`

`McpAgentFlowRepository` y `McpTransport` están apartados y no se inyectan en la aplicación actual. No se realizan llamadas MCP en el asistente.

## Módulos operativos conservados

La app mantiene Dashboard, Agentes, Tareas, Nueva tarea y Automatizaciones como módulos secundarios. Esos módulos siguen usando datos demo y podrán conectarse a MCP o a un backend después de estabilizar el asistente.

## Validación

Este sandbox no incluye Flutter/Dart, por lo que aquí sólo se puede realizar validación estática. En una estación con Flutter 3.24+ se debe ejecutar `flutter pub get`, `flutter analyze` y `flutter run` antes de generar APK o IPA.

## Licencia

Proyecto de demostración para PiczaLabs / Yahir Rivera Flores.
