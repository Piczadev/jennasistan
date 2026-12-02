# Astra — paquete de producción para Higgsfield

## Decisión de producción

No se generó ningún video en esta sesión. Este archivo contiene la dirección creativa, el prompt y el llenado de parámetros para que el video se produzca externamente en Higgsfield usando la imagen de referencia de Astra.

La idea es presentar a Astra como una asistente 2D anime premium: cálida, útil y tecnológica, sin convertirla en un robot genérico ni en una escena cyberpunk saturada. La animación debe comunicar presencia, confianza y capacidad de acción con movimientos pequeños y elegantes.

## Asset de referencia

Usar como imagen principal:

`/home/ubuntu/agentflow/assets/agentflow_companion.png`

Para una generación vertical 9:16, usar un recorte centrado de rostro y torso:

`/home/ubuntu/agentflow/refs/astra_9x16.png`

El avatar original es 2048×2048. El recorte vertical preparado es 1152×2048, por lo que sí coincide con 9:16.

## Clip A — saludo de Astra para móvil

### Objetivo

Un clip corto para onboarding, splash, redes sociales o introducción de la app. Astra reconoce al usuario, sonríe y saluda; debe sentirse viva, pero no hiperactiva.

### Parámetros para Higgsfield

- **Model:** `seedance_2_5` si está disponible en la cuenta; en su defecto, el modelo de video compatible con referencia de imagen.
- **Mode:** `omni_reference`.
- **Duration:** `5 s`.
- **Aspect ratio:** `9:16`.
- **Resolution:** `720p`.
- **Audio:** activado sólo si se desea generar voz/ambiente dentro del clip.
- **Reference role:** `image_references`.
- **Reference value:** cargar el asset vertical `astra_9x16.png` o usar el ID de media que entregue Higgsfield después de cargarlo.
- **Reference count:** 1.
- **Camera:** medium close-up, push-in muy lento.
- **Motion:** parpadeo, respiración sutil, movimiento leve de cabello y hoodie, una sola mano levantándose en saludo.

### Prompt visual

```text
Anime cel-shaded premium app-promo animation, preserve the character identity, face, short lavender hair, violet eyes, navy and plum hoodie, mint glowing circuit emblem, and cyber accessory from the reference image. Medium close-up, portrait composition. Astra looks directly at the camera, blinks naturally, gives a small warm smile, then raises one hand in a gentle greeting wave. Subtle breathing, slight hair movement, soft hoodie movement, no exaggerated body motion. Slow cinematic push-in with a minimal handheld drift. Deep navy digital environment, soft violet bokeh, faint translucent holographic UI panels in the background, lavender rim light and restrained mint accent glow. Calm, premium, warm, trustworthy, elegant 2D anime key visual. Keep the face and outfit consistent throughout. No text, no subtitles, no logos, no extra characters, no deformed hands, no fast cuts.
```

### Audio/narración opcional

Si Higgsfield genera audio, pedir sólo un ambiente muy discreto y una voz limpia. Si la voz se agregará después desde la app o en edición, dejar el clip sin diálogo para tener mejor control de mezcla.

```text
Very soft ambient synth pad, subtle digital shimmer, quiet room tone, no beat, no loud sound effects. Friendly young female assistant voice in Mexican Spanish, warm and calm: "Hola, soy Astra. Bienvenido a AgentFlow."
```

## Clip B — Astra operando AgentFlow

### Objetivo

Un hero clip horizontal para presentación, landing page o demo. Astra aparece en un workspace digital; sus paneles representan memoria, tareas y proveedores conectables.

### Parámetros para Higgsfield

- **Model:** `seedance_2_5`.
- **Mode:** `omni_reference`.
- **Duration:** `5 s`.
- **Aspect ratio:** `16:9`.
- **Resolution:** `720p`.
- **Audio:** opcional; preferir sin voz si se agregará narración durante la presentación.
- **Reference role:** `image_references`.
- **Reference value:** cargar el avatar original o una versión horizontal de la referencia.
- **Camera:** wide cinematic shot, orbit lento de izquierda a derecha y dolly-in ligero.
- **Motion:** Astra gira hacia la cámara, sonríe y mueve una mano; los paneles se reorganizan suavemente alrededor de ella.

### Prompt visual

```text
Premium 2D anime cinematic animation, preserve the exact character identity from the reference: young woman with short lavender hair, violet eyes, navy and plum hoodie, mint glowing circuit emblem, and cyber hair accessory. Wide shot in a dark digital workspace made of floating translucent task cards, memory panels, small mail icons, and thin mint light lines. Astra turns her head toward the camera with a confident, warm smile. She lifts one hand and the interface panels rearrange around her in a smooth controlled arc, suggesting orchestration and connected tools. Slow left-to-right camera orbit with a gentle dolly-in, shallow depth of field on the background lights. Deep navy background, lavender key light, restrained mint highlights, clean cel shading, elegant premium product-presentation mood. Keep Astra's face, hair, hoodie and proportions consistent. No text, no readable UI labels, no logos, no extra characters, no fast cuts, no aggressive cyberpunk neon, no glitch distortion.
```

### Audio opcional

```text
Minimal ambient digital atmosphere, soft UI confirmation chimes when the panels move, no music beat, no distracting effects. Optional warm female voice in Mexican Spanish: "Yo conecto tus ideas con las acciones que siguen."
```

## Clip C — cierre

Si se requiere un tercer clip, usar la misma referencia y no cambiar el diseño de Astra:

```text
The same Astra anime assistant from the reference stands in a calm deep-navy digital environment. She looks at the camera, smiles gently and gives a small goodbye wave. Violet bokeh and faint mint interface lights move slowly in the background. The camera holds almost still with a very subtle push-in. Warm, reassuring, premium, uncluttered, cel-shaded 2D anime. No text, no logos, no extra characters, no fast motion.
```

Parámetros: `seedance_2_5`, `omni_reference`, `5 s`, `16:9`, `720p`, audio opcional.

## Reglas de consistencia

1. Usar siempre la misma imagen de referencia y el mismo nombre de personaje: Astra.
2. No pedir cambios de ropa, color de cabello, ojos o accesorios entre clips.
3. No incluir texto legible dentro de los paneles; el texto se agrega en la presentación o en edición.
4. Mantener la paleta: fondo `#0B0F19`, superficie `#161B2B`, lavanda `#9B72CF`, menta `#4EE5B6`, texto `#F0EEF5`.
5. Preferir movimientos sutiles: parpadeo, sonrisa, respiración, saludo y reorganización suave de paneles.
6. Evitar manos extra, dedos deformes, cambios faciales, lip-sync innecesario y cortes rápidos.
7. Si se genera la voz dentro del video, grabar una versión alternativa sin voz para poder reutilizar la animación.

## Flujo recomendado

1. Cargar `/home/ubuntu/agentflow/refs/astra_9x16.png` para el Clip A.
2. Cargar una referencia horizontal para el Clip B o usar el avatar original con un modelo que acepte el recorte requerido.
3. Generar primero el Clip A y revisar identidad, manos y estabilidad facial.
4. Reutilizar exactamente la misma imagen y descripción de personaje en los clips siguientes.
5. Exportar en MP4 H.264, conservar también el archivo original con audio separado si Higgsfield lo permite.
6. Añadir narración y efectos en postproducción o desde el VoiceProvider de AgentFlow, no incrustarlos de manera irreversible si el video se usará en varios contextos.
