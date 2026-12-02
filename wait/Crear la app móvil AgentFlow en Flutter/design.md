## Design Concept
Esta propuesta asume la postura de un pitch de producto y solución B2B/B2C, diseñado para convencer a stakeholders sobre la viabilidad y atractivo de una asistente virtual anime. Como ancla visual, tomamos la estética de interfaces tecnológicas de juegos móviles premium (como el UI de HoYoverse) combinada con la elegancia del "dark mode" de Apple para presentaciones corporativas; de los primeros tomamos el protagonismo del personaje y de Apple la limpieza de la composición. La historia de color rechaza el cliché del cyberpunk saturado y agresivo, optando por un futurismo oscuro, limpio y cálido: un fondo azul noche profundo ancla la presentación, mientras que los textos en blanco perlado aseguran legibilidad. El color primario es un violeta/lavanda tecnológico, complementado por un acento menta vibrante pero restringido a indicadores y métricas clave. Para la tipografía, se utiliza el set Modern sans (Inter), que proyecta la precisión, limpieza y modernidad propias de una interfaz de usuario premium.

## Visual Language
- **Imagery**: El avatar 2D de Astra es el elemento central. Todas las imágenes son escenas construidas a partir de su foto de referencia, mostrándola en distintos entornos digitales oscuros, interfaces holográficas limpias o interactuando con elementos de datos. Evitar representaciones genéricas de IA (cerebros brillantes, robots 3D); Astra debe mantener su estética anime en cada aparición, integrándose armónicamente con la paleta nocturna y lavanda.
- **Containers**: Diseño mixto con fuerte énfasis en tarjetas tipo UI. Las tarjetas, paneles y cuadros de imagen comparten un radio de esquina de 12 px (estándar de apps móviles modernas). Las tarjetas llevan un borde sólido de 1 px en color azul pizarra (`#2A3143`) sin sombras para mantener la limpieza del diseño plano, mientras que las imágenes enmarcadas no llevan trazo adicional.
- **Icons**: Sólidos, minimalistas y de corte tecnológico, utilizados en color primario o menta para señalizar funciones o pasos.
- **Dataviz**: Estilo dashboard oscuro; las líneas de gráficos y datos destacan en menta (positivo/activo) y lavanda, sobre fondos transparentes o de tarjeta.
- **Motif**: Un pequeño punto luminoso color menta (`#4EE5B6`), colocado en la esquina superior derecha de cada tarjeta o acompañando el inicio de los títulos de sección, simulando un indicador de "estado en línea" de la asistente.

## Layout Directives
- **Global**: Márgenes de 60 px. Alineación predominantemente a la izquierda para simular el flujo de lectura de una app. Notas al pie y números de página en la esquina inferior derecha.
- **Cover**: Título grande, subtítulo de una línea y metadatos; sin texto de cuerpo ni elementos adicionales que compitan con Astra.
- **Table of Contents**: Lista de secciones dispuesta en tarjetas interactivas, no en viñetas simples.
- **Section Dividers**: Número de sección grande, título y una línea descriptiva breve que introduzca el flujo.
- **Closing**: Hace eco de la portada, centrando a Astra con una llamada a la acción clara y los próximos pasos inmediatos.

| id | pattern | image layout | cutouts | density |
|---|---|---|---|---|
| cover | presentación del asistente | cover-side@right(Astra en un entorno digital oscuro con luces sutiles) | none | low |
| vision | pilares de valor | cards-3(Astra conversando, Astra analizando contexto, Astra ejecutando acción) | none | medium |
| experience | flujo de usuario de la app | grid-4@right(pantalla de bienvenida, interfaz de chat, panel de memoria, conexión) | none | medium |
| architecture | diagrama de capas tecnológicas | side@left(Astra interactuando con un núcleo de datos brillante) | none | medium |
| roadmap | evolución de capacidades | steps(Astra en fase inicial, Astra aprendiendo, Astra hablando, Astra operando) | none | medium |
| close | próximos pasos y cierre | full-bleed-scrim(Astra despidiéndose con una sonrisa en fondo tecnológico) | none | low |

## Design Tokens
| token | hex | usage |
|---|---|---|
| primary | #9B72CF | Titulares principales, iconos clave y acentos decorativos de marca |
| body-text | #F0EEF5 | Texto de cuerpo, títulos de tarjetas y contenido general |
| secondary-text | #9BA3B5 | Notas al pie, metadatos, subtítulos y números de página |
| page-background | #0B0F19 | Fondo principal de todas las diapositivas (azul noche profundo) |
| card-surface | #161B2B | Fondo de paneles, tarjetas UI y contenedores de datos |
| divider | #2A3143 | Bordes de tarjetas, líneas separadoras y ejes de gráficos |
| accent | #4EE5B6 | KPIs, números clave, punto de motivo e indicadores de éxito |

| role | family | size (px) | color | applies_to |
|---|---|---|---|---|
| display | Inter | 64-80 | body-text | Títulos de portada y cierres |
| heading | Inter | 36-44 | body-text | Títulos de las diapositivas de contenido |
| body | Inter | 22-26 | body-text | Párrafos, viñetas y descripciones de tarjetas |
| caption | Inter | 14-16 | secondary-text | Notas, fuentes y números de página |
| data | Inter | 32-48 | accent | KPIs, pasos del roadmap y números destacados |

## Guardrails
- **Prohibido el negro puro y el cian agresivo**: No utilizar `#000000` ni colores neón estridentes que abaraten el diseño; ceñirse estrictamente al azul noche y los tonos lavanda/menta.
- **Prohibida la IA genérica**: No utilizar fotografías de stock de servidores, circuitos genéricos ni robots 3D. Astra (el avatar 2D anime provisto) es el único rostro y protagonista del deck.
- **Prohibidos los degradados complejos**: Mantener las tarjetas y fondos planos o con un matiz apenas perceptible; la estética debe ser limpia y premium, no recargada.
- **Size floors**: body ≥22px, caption ≥14px, chart labels ≥16px.

## Color contrast
Checked by the slides add-on against the Colors table (WCAG contrast: text under 24 px — under 19 px at font-weight 700+ — needs 4.5:1; larger text and meaningful graphics need 3:1).
Text under 24 px uses only colors whose row says "any text" or the listed smaller-text variant (the -text rows added to the Colors table); card titles, subheads and labels under 24 px count as smaller text unless their font-weight is 700+. Keep the original accent hex for fills, lines, charts and large numerals. Text on a card, tag or icon tile filled with one of these colors uses the token its row gives "as a fill" — never another accent.

| token | hex | lowest contrast on the deck's backgrounds | text use |
|---|---|---|---|
| primary | #9B72CF | 4.65:1 on card-surface | any text; as a fill, text on it: page-background (5.19:1) |
| body-text | #F0EEF5 | 14.89:1 on card-surface | any text |
| secondary-text | #9BA3B5 | 6.77:1 on card-surface | any text |
| accent | #4EE5B6 | 10.77:1 on card-surface | any text; as a fill, text on it: page-background (12.04:1) |

## Image frames
Resolved by the slides add-on from the Slide map's image layout column — canvas 1280×720 px, x, y = top-left corner. Generate one image per frame with exactly the listed aspect_ratio and place each image in its own frame (cover-fit); never reuse one image for several frames. Text boxes are where the layout expects the page text; when a layout lists no title box, the page title goes at the top of its first text box, in the same column — page titles and source notes never run across an image frame. Overlay rows put text on the image: ask the image prompt to keep that text box calm and the subject elsewhere, then look at the generated image before writing the page and move the text block to where the image is actually quiet. On an overlay cover, keep that block vertically balanced wherever it goes — about equal room above and below it on its side (the full canvas height, or the calm band it moved into) and at least 60 px from the top and bottom edges. A scrim, fade or panel under that text takes its color from the area it covers — on a dark area the palette color closest to that area's hue (or the darkest text color) at about 0.7 opacity with white text, on a light area the page background color at about 0.8 with the darkest text color — never a color the image does not have.
Rows marked (n items) list one line per item count: pick the line for the number of items the page actually has, generate each image with that line's aspect_ratio and place it at that line's coordinates. If the page's count is not listed, use another image layout from the catalog that lists that count — never drop the images or leave a gap.
A text box given as w×h is the column beside the image. Fill it in four steps: (1) estimate the content's height at the Text role sizes; (2) keep each group together — a heading with its lines, a prompt with its questions, a note directly under the group it explains — with about one line of space between groups; (3) if lines fill less than about 60% of the box width or the stack is well short of the box, raise sizes toward the top of each role's range, or set each group in a card as wide as the box; if room is still left, add one item the outline already supports (an example, a definition, a check question) or a small explanatory cutout; (4) center the whole stack vertically in the box. Never spread groups to the top, middle and bottom of the box, and never pin a single note to its bottom.

| id | layout | image frame(s): x, y, w×h → aspect_ratio | text box(es): x, y, w×h or width (lines) |
|---|---|---|---|
| cover | cover-side@right | 800, 0, 480×720 → 2:3 | 60, 200, 660 wide — title (at most 2 lines, never one word on a line), one subtitle line, one meta line |
| vision (2 items) | cards-3 | 60, 195, 560×315 → 16:9; 660, 195, 560×315 → 16:9 | 60, 60, 900 wide (title); 60, 540, 560 wide (2 lines); 660, 540, 560 wide (2 lines) |
| vision (3 items) | cards-3 | 60, 217, 360×270 → 4:3; 460, 217, 360×270 → 4:3; 860, 217, 360×270 → 4:3 | 60, 60, 900 wide (title); 60, 517, 360 wide (2 lines); 460, 517, 360 wide (2 lines); 860, 517, 360 wide (2 lines) |
| vision (4 items) | cards-3 | 60, 222, 260×260 → 1:1; 360, 222, 260×260 → 1:1; 660, 222, 260×260 → 1:1; 960, 222, 260×260 → 1:1 | 60, 60, 900 wide (title); 60, 512, 260 wide (2 lines); 360, 512, 260 wide (2 lines); 660, 512, 260 wide (2 lines); 960, 512, 260 wide (2 lines) |
| vision (5 items) | cards-3 | 60, 219, 213×266 → 4:5; 297, 219, 213×266 → 4:5; 534, 219, 213×266 → 4:5; 770, 219, 213×266 → 4:5; 1007, 219, 213×266 → 4:5 | 60, 60, 900 wide (title); 60, 515, 213 wide (2 lines); 297, 515, 213 wide (2 lines); 534, 515, 213 wide (2 lines); 770, 515, 213 wide (2 lines); 1007, 515, 213 wide (2 lines) |
| experience (4 items) | grid-4@right | 493, 120, 347×260 → 4:3; 860, 120, 347×260 → 4:3; 493, 400, 347×260 → 4:3; 860, 400, 347×260 → 4:3 | 60, 120, 380×540 |
| experience (6 items) | grid-4@right | 480, 147, 233×233 → 1:1; 733, 147, 233×233 → 1:1; 987, 147, 233×233 → 1:1; 480, 400, 233×233 → 1:1; 733, 400, 233×233 → 1:1; 987, 400, 233×233 → 1:1 | 60, 147, 380×486 |
| architecture | side@left | 0, 0, 480×720 → 2:3 | 540, 120, 680×544 |
| roadmap (3 items) | steps | 60, 212, 360×203 → 16:9; 460, 212, 360×203 → 16:9; 860, 212, 360×203 → 16:9 | 60, 60, 700 wide (title); 60, 492, 360 wide (3 lines); 460, 492, 360 wide (3 lines); 860, 492, 360 wide (3 lines) |
| roadmap (4 items) | steps | 60, 216, 260×195 → 4:3; 360, 216, 260×195 → 4:3; 660, 216, 260×195 → 4:3; 960, 216, 260×195 → 4:3 | 60, 60, 700 wide (title); 60, 488, 260 wide (3 lines); 360, 488, 260 wide (3 lines); 660, 488, 260 wide (3 lines); 960, 488, 260 wide (3 lines) |
| roadmap (5 items) | steps | 60, 207, 213×213 → 1:1; 297, 207, 213×213 → 1:1; 534, 207, 213×213 → 1:1; 770, 207, 213×213 → 1:1; 1007, 207, 213×213 → 1:1 | 60, 60, 700 wide (title); 60, 497, 213 wide (3 lines); 297, 497, 213 wide (3 lines); 534, 497, 213 wide (3 lines); 770, 497, 213 wide (3 lines); 1007, 497, 213 wide (3 lines) |
| roadmap (6 items) | steps | 60, 205, 173×217 → 4:5; 257, 205, 173×217 → 4:5; 455, 205, 173×217 → 4:5; 652, 205, 173×217 → 4:5; 849, 205, 173×217 → 4:5; 1047, 205, 173×217 → 4:5 | 60, 60, 700 wide (title); 60, 499, 173 wide (3 lines); 257, 499, 173 wide (3 lines); 455, 499, 173 wide (3 lines); 652, 499, 173 wide (3 lines); 849, 499, 173 wide (3 lines); 1047, 499, 173 wide (3 lines) |
| close | full-bleed-scrim (overlay) | 0, 0, 1280×720 → 16:9 | 90, 330, 620 wide (3 lines) |
