# Reloj IA

**Conecta Claude (y otras IAs) con tu reloj Garmin.** Tu IA escribe en tu muñeca y tu reloj ejecuta lo que ella planea.

Este repositorio es un ejemplo completo y funcionando de algo que casi nadie ha armado todavía: un **puente** entre un asistente de IA y un reloj Garmin. Con él:

- 🍽️ **Tu reloj muestra lo que registras en Claude**: calorías que te quedan, proteína, carbos y grasa, en un glance y en una pantalla propia.
- 🏃 **Claude te arma entrenos y tu reloj los ejecuta como entrenos nativos de Garmin**: con alertas de ritmo o zona de FC, vibración al cambiar de paso y series. Sin cable y sin pagar servicios: el reloj descarga un archivo `.FIT` oficial que genera tu propio servidor.
- 💬 **Desde cualquier chat**: "mándame al reloj unas series 6×400 para mañana" y aparecen en tu reloj.
- 🔁 **Las apps se hablan entre sí**: el plan de running sube tu meta de comida los días de series o tirada larga y la baja en los descansos, sin cambiar el total de la semana.

> Esto es una base, no un producto cerrado. La parte interesante es el **puente**: una vez que tu IA puede escribir en tu reloj y tu reloj puede pedirle cosas, las posibilidades se multiplican. Mira [docs/08-ampliar.md](docs/08-ampliar.md).

---

## Cómo funciona

```
 ┌──────────────────────┐   conector MCP    ┌───────────────────────┐   HTTPS (vía tu celular)  ┌──────────────────┐
 │ Claude               │ ────────────────▶ │ Tu puente en Vercel   │ ◀──────────────────────── │ Tu reloj Garmin  │
 │  · app Vida Fit      │  guardar_resumen  │  · /mcp   (conector)  │   /api/reloj  (resumen)   │  · glance        │
 │    (comida+running)  │  enviar_entreno   │  · /api/reloj         │   /api/fit    (entrenos)  │  · pantalla      │
 │  · cualquier chat    │                   │  · /api/fit  → .FIT   │                           │  · entrenos      │
 │ ChatGPT / otros MCP  │ ────────────────▶ │  · Blob privado       │                           │    nativos       │
 └──────────────────────┘                   └───────────────────────┘                           └──────────────────┘
```

Las páginas de Claude (artifacts) no pueden llamar a servidores externos, pero sí pueden usar **conectores** de tu cuenta. Así que el puente es un conector MCP propio: Claude le manda datos, el puente los guarda en un almacenamiento privado y el reloj los lee. Todo vive en **tu** cuenta de Vercel, protegido con tokens que solo tú tienes. Detalle completo en [docs/01-arquitectura.md](docs/01-arquitectura.md).

## Qué hay aquí

| Carpeta | Qué es |
|---|---|
| [`puente/`](puente/) | Servidor en Vercel: conector MCP, API para el reloj y generador de archivos `.FIT`. Node, sin frameworks. |
| [`reloj/`](reloj/) | App Connect IQ (Monkey C) para el reloj: glance, pantalla de macros y menú de entrenos. |
| [`app-claude/`](app-claude/) | Vida Fit: app para Claude con registro de comida, panel de running con coach y envío al reloj. Se configura en `config.js`. |
| [`scripts/instalar.sh`](scripts/instalar.sh) | Crea tus tokens, tu proyecto en Vercel, tu almacén privado y deja todo listo. |
| [`docs/`](docs/) | Guías paso a paso. |

## Empezar

Necesitas: una computadora (Linux, macOS o Windows con WSL), un reloj Garmin compatible con Connect IQ, el celular con Garmin Connect, una cuenta gratis de Vercel y una de desarrollador de Garmin (gratis).

1. **[Instalar el puente](docs/02-vercel.md)**: `./scripts/instalar.sh` (5 minutos).
2. **[Instalar la app en tu reloj](docs/03-reloj-garmin.md)**: SDK de Garmin, compilar y subir como beta privada.
3. **Conectar tu IA**:
   - **[Claude](docs/04-claude.md)**: experiencia completa (app Vida Fit + entrenos por chat).
   - **[ChatGPT](docs/05-chatgpt.md)**: entrenos y resúmenes por chat.
   - **[Otros clientes MCP](docs/06-otros-clientes-mcp.md)**: Claude Code, Cursor, scripts propios…
4. **[Entrenos al reloj](docs/07-entrenos.md)**: cómo pedirlos y cómo se ven.

¿Algo no funciona? [docs/09-problemas.md](docs/09-problemas.md).

## Qué funciona con cada IA

| | Claude | ChatGPT | Otros clientes MCP |
|---|:-:|:-:|:-:|
| Mandar entrenos al reloj por chat | ✅ | ✅ | ✅ |
| Ver qué entrenos hay en el reloj | ✅ | ✅ | ✅ |
| App Vida Fit (comida, running, coach) | ✅ | ❌ | ❌ |
| Calorías y macros en el reloj | ✅ automático | ⚠️ manual | ⚠️ manual |

La app Vida Fit usa funciones propias de los artifacts de Claude (base de datos, conectores y el modelo dentro de la página). El puente y el reloj funcionan con cualquier IA que hable MCP.

## Relojes probados

Desarrollado y probado en un **Forerunner 170**. Debería funcionar en cualquier Garmin con Connect IQ 3.2 o superior que tenga glances y soporte descargas `.FIT` (la mayoría de Forerunner, Venu, Fenix y Epix recientes). Cambia los modelos en [docs/03-reloj-garmin.md](docs/03-reloj-garmin.md#otros-relojes). Si lo pruebas en otro, ¡cuéntalo en un issue!

## Seguridad y privacidad

- Todo corre en **tu** Vercel y **tu** reloj. No hay servidores de terceros.
- El conector se protege con un token largo en su URL; el reloj, con otro token. Ambos se generan en tu máquina y **nunca** se suben a GitHub (`.gitignore`).
- Los datos se guardan en un almacén Blob **privado** (sin URL pública).
- Es un diseño para **una persona**. Lee [docs/01-arquitectura.md#seguridad](docs/01-arquitectura.md#seguridad) antes de adaptarlo para varios usuarios.

## Aviso

Proyecto personal y comunitario, **sin relación con Garmin, Anthropic ni OpenAI**. Garmin, Connect IQ y Forerunner son marcas de Garmin Ltd.; Claude es de Anthropic; ChatGPT es de OpenAI.
Lo que muestran las apps y lo que sugieren las IAs **no es consejo médico ni nutricional**. Escucha a tu cuerpo y consulta a un profesional.

## Licencia

[MIT](LICENSE). Úsalo, cámbialo y compártelo.
