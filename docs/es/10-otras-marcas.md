# 10. Otras marcas de reloj

[English](../10-other-brands.md) · **Español**

Hoy el proyecto trae la app para **Garmin**, pero solo la app del reloj depende de la marca. El puente, el conector MCP y las IAs funcionan con cualquier reloj: para otra marca basta escribir otra app que lea `GET /api/reloj` (el resumen) y, si se puede, convierta los pasos de los entrenos al formato de esa marca.

```
                         ┌─ app Connect IQ ─────────────► Garmin           (incluida)
 IA ──► puente (Vercel) ─┼─ app watchOS + WorkoutKit ───► Apple Watch      (por hacer)
                         ├─ app Wear OS ────────────────► Galaxy / Pixel   (por hacer)
                         ├─ app Zepp OS ────────────────► Amazfit          (por hacer)
                         └─ API de intervals.icu ───────► Coros, Suunto…   (solo entrenos)
```

> Investigado en diciembre de 2026. Las plataformas cambian seguido: revisa los enlaces antes de empezar y, si algo cambió, abre un issue.

## Resumen

| Marca | Macros en la esfera | Entrenos nativos desde la IA | Se desarrolla en | Costo | Dificultad |
|---|:-:|:-:|---|---|---|
| **Garmin** | Sí (glance) | Sí: `.FIT` descargado por la app | Linux, macOS, Windows | Gratis | Incluido |
| **Apple Watch** | Sí (complicación) | Sí: WorkoutKit (app Entreno de Apple) | Solo macOS (Xcode) | Gratis con límites, o 99 USD/año | Media |
| **Wear OS** (Galaxy Watch, Pixel Watch) | Sí (tile y complicación) | Parcial: la app los ejecuta ella misma | Linux, macOS, Windows | Gratis (instalando por ADB) | Media-alta |
| **Amazfit** (Zepp OS) | Sí (widget o app) | Parcial: la app los muestra; nativos solo vía intervals.icu | Linux, macOS, Windows | Gratis | Media |
| **Suunto** | Parcial: solo durante la actividad | Sí: vía intervals.icu | VS Code + simulador | Programa de socios | Media |
| **Coros** | No: sin apps de terceros | Sí: vía intervals.icu | — | Gratis | Baja |
| **Polar** | No: sin apps de terceros | No: sin vía oficial | — | — | — |
| **Huawei** | Por confirmar | Por confirmar | DevEco Studio | Gratis | Alta |
| **Fitbit** (Sense, Versa) | No (cerrado) | No | — | — | — |

## Apple Watch

La mejor alternativa a Garmin. Con **WorkoutKit** una app crea entrenos por intervalos con objetivos y alertas de ritmo, FC o potencia, y los programa en la app **Entreno** del reloj, donde aparecen con el nombre y el ícono de tu app ([documentación](https://developer.apple.com/documentation/workoutkit), [WWDC23](https://developer.apple.com/videos/play/wwdc2023/10016/)). Es lo mismo que hace el `.FIT` en Garmin.

Cómo sería:
- **App de iPhone + reloj** en SwiftUI. El iPhone lee `GET /api/reloj` del puente y programa los entrenos con `WorkoutScheduler`.
- Los pasos del puente se traducen casi uno a uno: `calentamiento` → `warmup`, `repetir` → `IntervalBlock(iterations:)`, `ritmo` → alerta de velocidad, `zona`/`fc` → alerta de frecuencia cardiaca.
- **Macros** en una complicación de la esfera con WidgetKit.

Límites:
- Necesitas una **Mac con Xcode**.
- Con cuenta gratis ("Personal Team"), la app instalada **caduca a los 7 días** y hay que reinstalarla; con la cuenta de pago (99 USD/año) dura un año y se puede compartir por TestFlight ([Apple](https://developer.apple.com/support/compare-memberships/)).

## Wear OS (Samsung Galaxy Watch, Google Pixel Watch y otros)

Se programa en Kotlin y se instala por ADB sin pagar nada.
- **Macros**: un *tile* (deslizando desde la esfera) o una complicación ([Wear OS](https://developer.android.com/training/wearables)).
- **Entrenos**: no hay forma de meterlos en Samsung Health o Fitbit como entrenos nativos. La app tiene que **ejecutarlos ella misma** con Health Services (`ExerciseClient`): lleva el paso actual, compara ritmo y FC, y vibra al cambiar ([ExerciseClient](https://developer.android.com/health-and-fitness/health-services/active-data)). Es más trabajo, pero queda bajo tu control.
- Red: el reloj puede usar internet del celular o su propio Wi-Fi/LTE.

## Amazfit (Zepp OS)

Apps en JavaScript. El reloj no llama a internet directo: un **Side Service** que corre en la app Zepp del celular hace el `fetch` al puente y le pasa los datos al reloj por Bluetooth ([arquitectura](https://docs.zepp.com/docs/guides/architecture/arc/), [fetch](https://docs.zepp.com/docs/reference/side-service-api/fetch/)). Es parecido a cómo Garmin usa Garmin Connect.
- **Macros**: fácil, en un widget o app.
- **Entrenos**: no encontré una API pública para crear entrenos nativos desde una app. Una guía dice que intervals.icu sincroniza con Amazfit; está por confirmar.

## Coros, Suunto y Polar: entrenos vía intervals.icu

Estas marcas no dejan instalar apps propias (Suunto, solo durante una actividad), pero **sí reciben entrenos** de plataformas de entrenamiento. La más accesible es [intervals.icu](https://intervals.icu): gratis y con API personal (una API key en *Settings → Developer*).

El flujo sería:
1. Una herramienta nueva del puente, `enviar_a_intervals`, que convierte los pasos al formato de texto de intervals.icu y crea el evento con `POST /api/v1/athlete/{id}/events` ([foro: API](https://forum.intervals.icu/t/api-access-to-intervals-icu/609), [recetario](https://forum.intervals.icu/t/intervals-icu-api-integration-cookbook/80090)).
2. En intervals.icu activas *Upload planned workouts* y conectas tu cuenta de Coros, Suunto o Garmin.
3. El entreno llega al reloj como nativo.

Qué marcas reciben entrenos así, según guías de terceros ([1](https://icusync.icu/support), [2](https://lecoach.app/intervals-icu), [3](https://docs.intervalcoach.app/articles/9507601-syncing-workouts-to-your-devices-and-apps)):
- **Garmin, Coros, Suunto, Wahoo**: sí, en casi todas las fuentes.
- **Polar**: las fuentes no coinciden; la mayoría dice que no. La API oficial de Polar (AccessLink) solo **lee** objetivos de entrenamiento, no los crea ([Polar AccessLink](https://www.polar.com/accesslink-api/)).
- **Amazfit y Huawei**: lo menciona una sola guía. Sin confirmar.

Notas:
- Coros tiene una **API de socios** con envío de entrenos, pero solo para empresas aprobadas ([Coros](https://support.coros.com/hc/en-us/articles/53181766856724-Partner-API-Access)).
- **Suunto** abrió en 2026 su editor **SuuntoPlus** (VS Code, JavaScript y HTML) para crear apps que corren durante la actividad, con simulador e instalación por USB o Bluetooth; se necesita entrar a su programa de socios ([SuuntoPlus Editor](https://apizone.suunto.com/suuntoplusEditor), [anuncio](https://www.suunto.com/sports/News-Articles-container-page/open-suuntoplus-built-by-the-community.-powered-by-suunto)). Ahí se podría mostrar el objetivo del paso o un mensaje de la IA mientras corres.
- Con intervals.icu **no necesitas app en el reloj**, así que es la forma más rápida de sumar marcas. A cambio, no hay macros en la muñeca.

## Huawei

Los relojes Huawei (Watch GT, Watch Fit) usan HarmonyOS con apps "lite" en JavaScript, desarrolladas en DevEco Studio. Hay ejemplos de `fetch` en simulador, pero no encontré documentación clara de que funcione en los Watch GT actuales, y el módulo `@system.fetch` está marcado como sin mantenimiento ([OpenHarmony](https://gitcode.com/openharmony/docs/blob/master/en/application-dev/reference/apis-network-kit/js-apis-system-fetch.md)). Sin un reloj para probar, no lo recomendaría como primer paso.

## Fitbit

Google dejó de aceptar apps nuevas y actualizaciones para Sense, Versa e Ionic el 28 de noviembre de 2026 ([9to5Google](https://9to5google.com/2026/11/09/fitbit-sense-versa-clocks-apps/)). El camino de Google ahora es Wear OS (Pixel Watch).

## Por dónde empezar

1. **intervals.icu**: una sola herramienta nueva en el puente y suma Coros y Suunto (y una segunda vía para Garmin). Es lo más rápido.
2. **Apple Watch**: la experiencia más completa después de Garmin, si tienes Mac.
3. **Wear OS**: completa y gratis, pero hay que programar la ejecución del entreno.
4. **Amazfit**: macros fáciles, entrenos limitados.

Para implementar alguna, [08-ampliar.md](08-ampliar.md#construirlo-con-tu-ia) explica cómo trabajar el proyecto con una IA. Los pull requests son bienvenidos.
