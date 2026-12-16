# 4. Conectar Claude

[English](../04-claude.md) · **Español**

Claude es la experiencia completa: la app **Vida Fit** dentro de Claude manda tu día al reloj sola, y en cualquier chat puedes pedir entrenos.

## 1. Agregar el conector
1. Abre `bridge/.connector.txt` (lo creó el script). Tiene el nombre y la URL: `https://<tu-puente>.vercel.app/mcp/<MCP_TOKEN>`.
2. En [claude.ai](https://claude.ai): **Configuración → Conectores → Agregar conector personalizado**.
3. Nombre: **Stridewire** (o el que pusiste en `claude-app/config.js` → `connectors.watch`). URL: la de tu archivo.
4. Guarda. No pide inicio de sesión: la seguridad está en el token de la URL, así que **no compartas esa URL**.

Pruébalo en un chat nuevo: *"Usa Stridewire y dime qué entrenos tengo en el reloj"*. Claude llamará `ver_entrenos`.

## 2. Pedir entrenos desde cualquier chat
> Mándame al reloj para mañana unas series: calentamiento 10 min suave, 6×400 m a 4:30/km con 90 s de trote, y 10 min de enfriamiento.

Claude llama `enviar_entreno` y el entreno aparece en el reloj, en **Entrenos**. Más ejemplos en [07-entrenos.md](07-entrenos.md).

## 3. Publicar la app Vida Fit (opcional, recomendado)

### Configurar
Edita [`claude-app/config.js`](../../claude-app/config.js): tus metas de comida, zona horaria, lo que los coaches deben saber de ti y el nombre exacto de tus conectores. Luego:

```bash
node claude-app/build.mjs     # genera claude-app/vida-fit.html
```

### Publicar en Claude
Los artifacts que usan datos guardados, conectores y el modelo necesitan que Claude **declare esas capacidades** al publicarlos. La forma más simple:

1. Abre un chat nuevo en Claude y adjunta `claude-app/vida-fit.html`.
2. Escribe:
   > Publica este archivo tal cual como un artifact llamado "Vida Fit". Declara estas capacidades: `db`, `sample` con imágenes, y `mcp` con los servidores "Stridewire" (herramienta `guardar_resumen`) y "Garmin" (herramientas `get_activities`, `get_activity_details`, `get_activity_route`, `get_daily_summary`, `get_sleep`, `get_hrv`, `get_heart_rate`, `get_user_metrics`). No cambies el código.
3. Abre el artifact. La primera vez te pedirá permiso para usar el conector y el modelo: acepta.

Si usas **Claude Code** con el servidor de artifacts, puedes pedirle lo mismo desde la terminal.

Arriba a la derecha verás el estado: *"Reloj 14:32"* significa que el último envío llegó.

### El panel de Running necesita datos de Garmin
La pestaña **Running** lee tus actividades, sueño y HRV a través de un **conector MCP de Garmin** (nombre en `config.js` → `connectors.garmin`). Garmin no ofrece uno oficial para personas; hay servidores MCP de la comunidad (busca "garmin mcp" en GitHub) que usan la API no oficial de Garmin Connect con tu usuario. Revisa bien cualquier servidor antes de darle tus credenciales.

- Si tu servidor usa **otros nombres de herramientas**, ajústalos en `fuente/running.html` (busca `garminTool(`).
- **Sin conector de Garmin**, Comida, el reloj y el plan semanal siguen funcionando; solo faltan las gráficas y las recomendaciones basadas en tus datos.

## Tu rutina de fuerza
En **Running → Entrenos**, la tarjeta **"Tu rutina de fuerza"** te deja poner tu split de gimnasio una sola vez: eliges un modelo (push/pull/pierna de 5 o 6 días, torso/pierna, full body) o cada día a mano. Desde ahí:
- Aparece sola en el plan de cada semana, aunque el coach todavía no haya armado las carreras.
- El coach la conoce y solo planea las carreras alrededor (sin series ni tirada larga el día después de pierna; carreras suaves los días de gimnasio).
- Las metas de comida cuentan esos días como días de fuerza.

## Lo que pasa por detrás
- Cada cambio en tu día (comida, peso, plan) espera 3 segundos y llama `guardar_resumen` con un resumen corto. Si no cambió nada, no envía.
- Cuando el coach de Running arma una semana, cada sesión de carrera trae `pasos_reloj` (pasos estructurados) para que el reloj los descargue exactos.
- Las metas de Comida suben en días de calidad o tirada larga y bajan en descansos, sin cambiar el total de la semana (`config.js` → `trainingBoost`).
