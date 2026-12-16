# 7. Entrenos al reloj

[English](../07-workouts.md) · **Español**

## Formato de los pasos

Cada paso es un objeto:

| Campo | Valores |
|---|---|
| `tipo` | `calentamiento`, `carrera`, `recuperacion`, `descanso`, `enfriamiento`, `repetir` |
| Duración | `min`, `seg`, `km` o `m`. **Sin duración** = hasta que presiones LAP. |
| Objetivo | `zona` (1-5, las de tu reloj), `fc` `[min, max]` en ppm, o `ritmo` `["4:30","4:50"]` en min/km. Sin objetivo = libre. |
| Series | `tipo: "repetir"`, `veces` y `pasos` (los que se repiten). |

Ejemplo de fartlek:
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

Si un plan solo trae pasos en texto, el puente intenta entenderlos (`"Principal: 5 km en Z2"`, `"FC 125-140"`, `"6x400 m a 4:30/km con 90 s de trote"`). Lo estructurado siempre es más exacto.

## Pedírselo a la IA

Frases que funcionan bien:
- *"Mándame al reloj para el jueves 5×1 km a ritmo de 10K con 2 min de trote."*
- *"Arma mi semana: 3 carreras, una larga el domingo, y manda las de carrera al reloj."*
- *"Mi HRV salió baja hoy, cambia el entreno de hoy por algo suave y mándalo al reloj."*
- *"¿Qué entrenos tengo en el reloj?"*

## En el reloj
1. Abre Vida Fit → **START** (o baja) → **Entrenos**.
2. **Descargar todos** o toca uno. El estado pasa de *Toca para descargar* a *Descargando…* y a *Listo · toca para empezar*.
3. Tócalo otra vez: se abre el **entreno nativo** de Garmin. Presiona START para empezar a correr.

El entreno queda guardado en el reloj. Se llama como el día y el título (por ejemplo *"Jue 18 Series 5x1 km"*), y aparece en la lista de la app mientras sea de hoy en adelante.
