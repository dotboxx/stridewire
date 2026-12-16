# 1. Cómo está armado

[English](../01-architecture.md) · **Español**

## Las tres piezas

### El puente (`bridge/`)
Un proyecto de Vercel con tres funciones y un almacén Blob privado:

| Ruta | Quién la llama | Qué hace |
|---|---|---|
| `POST /mcp/<MCP_TOKEN>` | Claude, ChatGPT, cualquier cliente MCP | Conector MCP (Streamable HTTP, sin sesión, respuestas JSON). Herramientas: `guardar_resumen`, `leer_resumen`, `enviar_entreno`, `ver_entrenos`. |
| `GET /api/reloj` | El reloj, cada 15 min y al abrir la app | Devuelve un JSON corto: metas, consumo, macros y la lista de entrenos descargables. |
| `GET /api/fit?id=…` | El reloj, al tocar un entreno | Genera al vuelo un archivo `.FIT` de entrenamiento con la librería oficial de Garmin (`@garmin/fitsdk`). |

Archivos clave:
- [`lib/store.js`](../../bridge/lib/store.js): leer y escribir JSON en Blob privado.
- [`lib/fit.js`](../../bridge/lib/fit.js): pasos de entreno → `.FIT`. También entiende pasos escritos en texto ("Principal: 5 km en Z2, FC 125-140", "4x800 m a 4:40/km con 2 min de trote").
- [`lib/entrenos.js`](../../bridge/lib/entrenos.js): qué entrenos ve el reloj (desde hoy; la fuerza y el descanso no).

### La app del reloj (`watch/`)
Un *widget* de Connect IQ en Monkey C:
- **Glance**: "701 kcal restantes" y una fila `P 70/160  C 30/200  G 20/60` con barritas.
- **Pantalla de macros**: anillo de calorías, lo que queda y tres columnas de macros.
- **Entrenos** (START o bajar): lista de la semana, "Descargar todos", y al tocar uno ya descargado abre el **entreno nativo** de Garmin.
- **Servicio en segundo plano**: pide el resumen cada 15 minutos (el mínimo que permite Garmin).

El reloj no tiene internet propio: `makeWebRequest` sale por **Garmin Connect en tu celular** vía Bluetooth.

### La app de Claude (`claude-app/`)
Vida Fit junta dos apps en una página:
- **Comida**: registro con fotos o texto, coach que propone porciones, metas que se ajustan por semana y por entreno.
- **Running**: datos de Garmin (con un conector de Garmin), coach que arma el plan semanal y lo deja listo para el reloj.

Cada vez que cambia tu día, la página llama `guardar_resumen` del conector. Técnicamente, cada app vive en su propio *shadow DOM* para que sus estilos no choquen; [`build.mjs`](../../claude-app/build.mjs) las une.

## El flujo de un entreno

1. Le pides a Claude un entreno (en Vida Fit o en cualquier chat).
2. Claude llama `enviar_entreno` (o guarda el plan semanal, que viaja en el resumen) con pasos como:
   ```json
   [{"tipo":"calentamiento","min":10,"zona":1},
    {"tipo":"repetir","veces":4,"pasos":[{"tipo":"carrera","m":800,"ritmo":["4:35","4:45"]},{"tipo":"recuperacion","min":2}]},
    {"tipo":"enfriamiento","min":10}]
   ```
3. El reloj ve el entreno en `/api/reloj`. Al tocarlo, pide `/api/fit` con `responseType: HTTP_RESPONSE_CONTENT_TYPE_FIT`; Garmin lo guarda como entreno nativo.
4. Al tocarlo otra vez, la app llama `System.exitTo(workout.toIntent())` y arranca el entreno de Garmin.

## Seguridad

- **Conector**: la URL lleva un token de 48 caracteres. Quien tenga la URL puede escribir en tu puente: trátala como una contraseña.
- **Reloj**: manda `Authorization: Bearer <WATCH_TOKEN>`. Ese token va **dentro del paquete `.iq`** como valor por defecto, para no escribirlo en el reloj. Por eso la app se sube como **beta** (solo la ves tú). Si la publicas para otros, quita los valores por defecto y pide el token en los ajustes.
- **Datos**: Blob privado; nada tiene URL pública. El resumen guarda solo números del día y títulos de entrenos.
- **Un solo usuario**: no hay cuentas. Para varios usuarios necesitarías un token por persona y guardar cada resumen en su propia ruta (ver [08-ampliar.md](08-ampliar.md)).
- Las comparaciones de tokens usan `timingSafeEqual`.
