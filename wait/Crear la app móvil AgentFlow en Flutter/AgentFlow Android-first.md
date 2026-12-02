# AgentFlow Android-first

## Objetivo de la primera versión

La primera versión se prioriza para Android porque permite iterar con mayor libertad sobre almacenamiento local, notificaciones, ejecución en segundo plano, integración con micrófono y conexiones HTTP persistentes. El dominio y los contratos siguen siendo multiplataforma para no cerrar la puerta a iOS después.

## Ya preparado

- Repositorio local persistente con `SharedPreferences`.
- Agentes y tareas serializados como JSON.
- Restauración automática del estado al arrancar la aplicación.
- Nuevas tareas guardadas inmediatamente después de crearse.
- `AgentFlowRepository` sigue siendo el puerto principal; más adelante puede sustituirse por MCP, backend HTTP o sincronización híbrida.
- `VoiceProvider` sigue desacoplado y puede conectarse a TTS/STT remoto o local.
- Gemini continúa detrás de `AiProvider`, sin invadir la UI.
- Soul, mensajes y credenciales permanecen separados de las tareas operativas.

## Capas previstas

```text
UI Flutter
  ↓
Application controllers / use cases
  ↓
Domain contracts
  ├── LocalAgentFlowRepository        Android MVP
  ├── McpAgentFlowRepository          fase posterior
  ├── GeminiAiProvider                proveedor inicial de texto
  ├── VoiceProvider                   TTS/STT reemplazable
  └── Android runtime adapters        notificaciones, intents, background work
```

## Siguiente implementación Android

### 1. Controlador de aplicación

Crear `AgentFlowController` para coordinar:

- cargar agentes y tareas;
- crear un borrador;
- enviar o marcar una tarea;
- consultar respuestas;
- actualizar estados;
- emitir un stream de cambios a las pantallas.

Esto evitará que cada pantalla llame directamente al repositorio.

### 2. Estado de tarea explícito

El modelo debe evolucionar para almacenar:

- `createdAt` y `updatedAt` como `DateTime`;
- `sentAt` y `respondedAt` opcionales;
- correo de destino y `threadId`;
- `lastError` y `retryCount`;
- `source` (`local`, `mcp`, `email`, `sync`);
- `metadata` para payloads del proveedor.

La UI puede seguir mostrando fechas formateadas en español, pero el dominio debe conservar timestamps reales.

### 3. Notificaciones Android

Después de definir la lógica de tareas, añadir un adaptador Android para:

- notificación al recibir una respuesta;
- alerta cuando una tarea exceda el umbral de demora;
- acción rápida para abrir la tarea;
- deep link hacia el detalle de la respuesta.

La notificación debe ser un adaptador, no una dependencia del dominio.

### 4. Ejecución en segundo plano

Para sincronización periódica:

- usar un scheduler Android compatible con restricciones de batería;
- tratar la sincronización como operación idempotente;
- guardar `lastSyncAt` y el resultado de cada intento;
- aplicar backoff cuando falle el proveedor;
- no ejecutar llamadas MCP o email directamente desde widgets.

### 5. Integración de voz

El flujo propuesto es:

```text
Respuesta de Astra
  → VoiceProvider.speak(text)
  → audio local o stream
  → reproductor Android
```

Para entrada de voz:

```text
Micrófono Android
  → grabación temporal
  → VoiceProvider.transcribe(path)
  → campo de chat
  → AiProvider.complete(prompt)
```

La primera implementación puede usar un proveedor remoto. Después se puede añadir un proveedor local Android si el dispositivo y el modelo lo permiten.

## Límites actuales

El proyecto se encuentra en un sandbox sin Flutter/Dart ni Android SDK instalado. Por eso todavía no se puede generar APK ni probar permisos, notificaciones o foreground services aquí. En macOS/Linux con Flutter configurado se debe ejecutar:

```bash
cd /home/ubuntu/agentflow
flutter pub get
flutter analyze
flutter run -d <android-device-id>
```

La carpeta `android/` todavía no contiene un scaffold nativo generado. Debe crearse desde una estación Flutter con:

```bash
flutter create --platforms=android .
```

Antes de ejecutarlo, conservar los archivos de `lib/`, `assets/`, `pubspec.yaml` y las configuraciones propias del proyecto.
