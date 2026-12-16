# Stridewire

[English](README.md) · **Español**

Conecta Claude y otros asistentes de IA con un reloj Garmin.

Este repositorio es una implementación completa y funcionando de un **puente** entre un asistente de IA y un reloj inteligente. Con él:

- **El reloj muestra lo que registras en Claude**: calorías restantes, proteína, carbohidratos y grasa, en un glance y en una pantalla propia.
- **La IA crea entrenos y el reloj los ejecuta como entrenos nativos de Garmin**, con alertas de ritmo o zona de frecuencia cardiaca, aviso al cambiar de paso y series. El reloj descarga un archivo `.FIT` oficial generado por tu propio servidor, sin cables ni servicios de pago.
- **Funciona desde cualquier chat**: "mándame al reloj unas series de 6×400 para mañana" y el entreno aparece en el reloj.
- **Las apps comparten datos**: el plan de running sube la meta de comida los días de series o tirada larga y la baja en los descansos, sin cambiar el total semanal.
- **La rutina de gimnasio se pone una sola vez**: eliges tu split de fuerza (push/pull/pierna, torso/pierna…) y aparece en el plan de cada semana; el coach de running arma las carreras alrededor.

El proyecto está pensado como base. La pieza central es el puente: una vez que la IA puede escribir en el reloj y el reloj puede pedirle datos a la IA, se pueden construir muchas más funciones. Ver [docs/08-ampliar.md](docs/es/08-ampliar.md).

## Arquitectura

```
 ┌──────────────────────┐   conector MCP    ┌───────────────────────┐   HTTPS (vía el celular)  ┌──────────────────┐
 │ Claude               │ ────────────────▶ │ Puente en Vercel      │ ◀──────────────────────── │ Reloj Garmin     │
 │  · app Vida Fit      │  guardar_resumen  │  · /mcp   (conector)  │   /api/reloj  (resumen)   │  · glance        │
 │    (comida+running)  │  enviar_entreno   │  · /api/reloj         │   /api/fit    (entrenos)  │  · pantalla      │
 │  · cualquier chat    │                   │  · /api/fit  → .FIT   │                           │  · entrenos      │
 │ ChatGPT / otros MCP  │ ────────────────▶ │  · Blob privado       │                           │    nativos       │
 └──────────────────────┘                   └───────────────────────┘                           └──────────────────┘
```

Los artifacts de Claude no pueden llamar a servidores externos, pero sí pueden usar los **conectores** de la cuenta. Por eso el puente es un conector MCP propio: Claude le envía datos, el puente los guarda en un almacenamiento privado y el reloj los consulta. Todo corre en la cuenta de Vercel de cada usuario, protegido con tokens que solo esa persona tiene. Detalle completo en [docs/01-arquitectura.md](docs/es/01-arquitectura.md).

## Contenido

| Carpeta | Descripción |
|---|---|
| [`bridge/`](bridge/) | Servidor en Vercel: conector MCP, API para el reloj y generador de archivos `.FIT`. Node, sin frameworks. |
| [`watch/`](watch/) | App Connect IQ (Monkey C): glance, pantalla de macros y menú de entrenos. |
| [`claude-app/`](claude-app/) | Vida Fit: app para Claude con registro de comida, panel de running con coach y envío al reloj. Se configura en `config.js`. |
| [`scripts/setup.sh`](scripts/setup.sh) | Genera los tokens, crea el proyecto en Vercel con su almacenamiento privado y deja todo listo. |
| [`docs/es/`](docs/es/) | Guías paso a paso. |

## Instalación

Requisitos: una computadora con Linux, macOS o Windows (WSL), un reloj Garmin compatible con Connect IQ, el celular con Garmin Connect, una cuenta gratuita de Vercel y una cuenta de desarrollador de Garmin (gratuita).

1. [Instalar el puente](docs/es/02-vercel.md): `./scripts/setup.sh`.
2. [Instalar la app en el reloj](docs/es/03-reloj-garmin.md): SDK de Garmin, compilación y carga como beta privada.
3. Conectar la IA:
   - [Claude](docs/es/04-claude.md): experiencia completa (app Vida Fit y entrenos por chat).
   - [ChatGPT](docs/es/05-chatgpt.md): entrenos y resúmenes por chat.
   - [Otros clientes MCP](docs/es/06-otros-clientes-mcp.md): Claude Code, Cursor, scripts propios.
4. [Entrenos en el reloj](docs/es/07-entrenos.md): formato, ejemplos y uso.

Problemas frecuentes: [docs/09-problemas.md](docs/es/09-problemas.md).

## Compatibilidad por asistente

| | Claude | ChatGPT | Otros clientes MCP |
|---|:-:|:-:|:-:|
| Enviar entrenos al reloj por chat | Sí | Sí | Sí |
| Consultar los entrenos del reloj | Sí | Sí | Sí |
| App Vida Fit (comida, running, coach) | Sí | No | No |
| Calorías y macros en el reloj | Automático | Manual | Manual |

La app Vida Fit usa funciones propias de los artifacts de Claude (base de datos, conectores y el modelo dentro de la página). El puente y la app del reloj funcionan con cualquier asistente compatible con MCP.

## Relojes Garmin

Desarrollado y probado en un **Forerunner 170**. La app compila sin errores para estos modelos (verificado con el SDK 9.3, sin prueba en el dispositivo):

- **Forerunner**: 55, 70, 165, 245, 255, 265, 570, 745, 945, 955, 965, 970
- **Fenix y similares**: Fenix 6, 7 y 8, Epix 2, Enduro 3
- **Venu**: Venu, Venu 2, 3 y 4, Venu Sq y Sq 2
- **Vivoactive**: 4, 5 y 6
- **Instinct**: 2, 3 e Instinct E

Requiere Connect IQ 3.2 o superior, por lo que no funciona en modelos anteriores como el Forerunner 935. El diseño usa medidas relativas a la pantalla, pero los Instinct (pantalla pequeña y monocromática) y los Venu Sq (pantalla rectangular) probablemente necesiten ajustes visuales. En relojes que no admiten descargas de entrenos, la app lo indica y muestra la lista solo como consulta. Para compilar para otro modelo, ver [docs/03-reloj-garmin.md](docs/es/03-reloj-garmin.md#otros-relojes).

## Otras marcas

Solo la app del reloj depende de la marca; el puente, el conector y las IAs son los mismos. El estado de cada plataforma, investigado en diciembre de 2026:

| Marca | Macros en el reloj | Entrenos nativos desde la IA | Vía |
|---|---|---|---|
| Garmin | Sí | Sí | App Connect IQ incluida |
| Apple Watch | Sí | Sí | App watchOS con WorkoutKit (requiere Mac) |
| Wear OS (Galaxy, Pixel) | Sí | Parcial | App Wear OS que ejecuta el entreno |
| Amazfit (Zepp OS) | Sí | Parcial | App Zepp OS con servicio en el celular |
| Coros, Suunto | No | Sí | API de intervals.icu, sin app en el reloj |
| Polar | No | No | Sin vía oficial para crear entrenos |
| Fitbit (Sense, Versa) | No | No | Plataforma cerrada a apps nuevas |

Detalles, enlaces y cómo implementar cada una en [docs/10-otras-marcas.md](docs/es/10-otras-marcas.md).

## Seguridad y privacidad

- Todo corre en la cuenta de Vercel y en el reloj de cada usuario. No hay servidores de terceros.
- El conector se protege con un token largo en su URL y el reloj con otro token. Ambos se generan localmente y están excluidos del repositorio (`.gitignore`).
- Los datos se guardan en un almacén Blob **privado**, sin URL pública.
- El diseño es para **un solo usuario**. Antes de adaptarlo para varios, leer [docs/01-arquitectura.md#seguridad](docs/es/01-arquitectura.md#seguridad).

## Aviso

Proyecto independiente, **sin relación con Garmin, Anthropic ni OpenAI**. Garmin, Connect IQ y Forerunner son marcas de Garmin Ltd.; Claude es de Anthropic; ChatGPT es de OpenAI. Las demás marcas mencionadas pertenecen a sus respectivos dueños.

La información que muestran las apps y lo que sugieren los asistentes de IA **no constituye consejo médico ni nutricional**. Consulta a un profesional.

## Licencia

[MIT](LICENSE).
