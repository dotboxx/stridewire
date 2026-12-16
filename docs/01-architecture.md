# 1. Architecture

**English** · [Español](es/01-arquitectura.md)

## The three pieces

### The bridge (`bridge/`)
A Vercel project with three functions and a private Blob store:

| Route | Called by | What it does |
|---|---|---|
| `POST /mcp/<MCP_TOKEN>` | Claude, ChatGPT, any MCP client | MCP connector (Streamable HTTP, stateless, JSON responses). Tools: `guardar_resumen`, `leer_resumen`, `enviar_entreno`, `ver_entrenos`. |
| `GET /api/reloj` | The watch, every 15 min and when the app opens | Returns a compact JSON: targets, intake, macros and the list of downloadable workouts. |
| `GET /api/fit?id=…` | The watch, when you tap a workout | Builds a workout `.FIT` file on the fly with Garmin's official library (`@garmin/fitsdk`). |

Key files:
- [`lib/store.js`](../bridge/lib/store.js): read and write JSON in private Blob storage.
- [`lib/fit.js`](../bridge/lib/fit.js): workout steps → `.FIT`. It also understands steps written as Spanish text ("Principal: 5 km en Z2, FC 125-140", "4x800 m a 4:40/km con 2 min de trote").
- [`lib/entrenos.js`](../bridge/lib/entrenos.js): which workouts the watch sees (from today on; strength and rest days are skipped).

Tool names, routes and some fields are in Spanish because the project started in Spanish. They are stable API names; you don't need to speak Spanish to use them.

### The watch app (`watch/`)
A Connect IQ *widget* written in Monkey C:
- **Glance**: "701 kcal restantes" and a row `P 70/160  C 30/200  G 20/60` with small bars.
- **Macros screen**: calorie ring, what's left and three macro columns.
- **Workouts** (START or down): this week's list, "Descargar todos" (download all), and tapping a downloaded workout opens it as a **native Garmin workout**.
- **Background service**: fetches the summary every 15 minutes (Garmin's minimum).

The watch has no internet of its own: `makeWebRequest` goes through **Garmin Connect on your phone** over Bluetooth.

### The Claude app (`claude-app/`)
Vida Fit puts two apps in one page:
- **Food**: logging by photo or text, a coach that suggests portions, and targets balanced by week and by training.
- **Running**: Garmin data (through a Garmin connector) and a coach that builds the weekly plan ready for the watch.

Whenever your day changes, the page calls the connector's `guardar_resumen`. Each app lives in its own *shadow DOM* so their styles don't clash; [`build.mjs`](../claude-app/build.mjs) puts them together.

## How a workout flows

1. You ask Claude for a workout (in Vida Fit or any chat).
2. Claude calls `enviar_entreno` (or saves the weekly plan, which travels in the summary) with steps such as:
   ```json
   [{"tipo":"calentamiento","min":10,"zona":1},
    {"tipo":"repetir","veces":4,"pasos":[{"tipo":"carrera","m":800,"ritmo":["4:35","4:45"]},{"tipo":"recuperacion","min":2}]},
    {"tipo":"enfriamiento","min":10}]
   ```
3. The watch sees the workout in `/api/reloj`. When tapped, it requests `/api/fit` with `responseType: HTTP_RESPONSE_CONTENT_TYPE_FIT`; Garmin stores it as a native workout.
4. Tapped again, the app calls `System.exitTo(workout.toIntent())` and Garmin's workout starts.

## Security

- **Connector**: the URL carries a 48-character token. Anyone with the URL can write to your bridge: treat it like a password.
- **Watch**: sends `Authorization: Bearer <WATCH_TOKEN>`. That token is baked **into the `.iq` package** as a default setting so you don't have to type it on the watch. That's why the app is uploaded as a **beta** (visible only to you). If you publish it for others, remove the defaults and ask for the token in the settings.
- **Data**: private Blob; nothing has a public URL. The summary only holds the day's numbers and workout titles.
- **Single user**: there are no accounts. For several users you'd need one token per person and each summary under its own path (see [08-extending.md](08-extending.md)).
- Token comparisons use `timingSafeEqual`.
