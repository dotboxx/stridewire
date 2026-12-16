# 7. Workouts on the watch

**English** · [Español](es/07-entrenos.md)

## Step format

Each step is an object:

| Field | Values |
|---|---|
| `tipo` (type) | `calentamiento` (warm-up), `carrera` (run), `recuperacion` (recovery), `descanso` (rest), `enfriamiento` (cool-down), `repetir` (repeat) |
| Duration | `min`, `seg` (seconds), `km` or `m`. **No duration** = until you press LAP. |
| Target | `zona` (zone 1-5, as set on your watch), `fc` (heart rate) `[min, max]` in bpm, or `ritmo` (pace) `["4:30","4:50"]` in min/km. No target = open. |
| Repeats | `tipo: "repetir"`, `veces` (times) and `pasos` (the steps to repeat). |

Fartlek example:
```json
[
  {"tipo":"calentamiento","min":12,"zona":2},
  {"tipo":"repetir","veces":8,"pasos":[
    {"tipo":"carrera","seg":60,"ritmo":["4:20","4:35"]},
    {"tipo":"recuperacion","seg":90,"zona":1}
  ]},
  {"tipo":"enfriamiento","min":8}
]
```

If a plan only has steps as Spanish text, the bridge tries to parse them (`"Principal: 5 km en Z2"`, `"FC 125-140"`, `"6x400 m a 4:30/km con 90 s de trote"`). Structured steps are always more accurate.

## Asking the AI

Prompts that work well:
- *"Send to my watch for Thursday 5×1 km at 10K pace with 2 min jog recoveries."*
- *"Plan my week: 3 runs, a long one on Sunday, and send the runs to my watch."*
- *"My HRV is low today, swap today's workout for something easy and send it to my watch."*
- *"Which workouts are on my watch?"*

## On the watch
1. Open Vida Fit → **START** (or down) → **Entrenos**.
2. **Descargar todos** (download all) or tap one. The status goes from *Toca para descargar* (tap to download) to *Descargando…* (downloading) to *Listo · toca para empezar* (ready, tap to start).
3. Tap it again: Garmin's **native workout** opens. Press START to begin running.

The workout stays saved on the watch. It's named after the day and title (for example *"Jue 18 Series 5x1 km"*), and it stays in the app's list while it's dated today or later.
