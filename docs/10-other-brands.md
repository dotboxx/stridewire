# 10. Other watch brands

**English** · [Español](es/10-otras-marcas.md)

Today the project ships the app for **Garmin**, but only the watch app depends on the brand. The bridge, the MCP connector and the AI side work with any watch: another brand just needs its own app that reads `GET /api/reloj` (the summary) and, where possible, converts the workout steps into that brand's format.

```
                         ┌─ Connect IQ app ─────────────► Garmin           (included)
 AI ──► bridge (Vercel) ─┼─ watchOS app + WorkoutKit ───► Apple Watch      (to do)
                         ├─ Wear OS app ────────────────► Galaxy / Pixel   (to do)
                         ├─ Zepp OS app ────────────────► Amazfit          (to do)
                         └─ intervals.icu API ──────────► Coros, Suunto…   (workouts only)
```

> Researched in December 2026. Platforms change often: check the links before starting and open an issue if something has changed.

## Summary

| Brand | Macros on the watch | Native workouts from the AI | Developed on | Cost | Effort |
|---|:-:|:-:|---|---|---|
| **Garmin** | Yes (glance) | Yes: `.FIT` downloaded by the app | Linux, macOS, Windows | Free | Included |
| **Apple Watch** | Yes (complication) | Yes: WorkoutKit (Apple's Workout app) | macOS only (Xcode) | Free with limits, or USD 99/year | Medium |
| **Wear OS** (Galaxy Watch, Pixel Watch) | Yes (tile and complication) | Partial: the app runs them itself | Linux, macOS, Windows | Free (installing over ADB) | Medium-high |
| **Amazfit** (Zepp OS) | Yes (widget or app) | Partial: the app shows them; native only via intervals.icu | Linux, macOS, Windows | Free | Medium |
| **Suunto** | Partial: only during an activity | Yes: via intervals.icu | VS Code + simulator | Partner program | Medium |
| **Coros** | No: no third-party apps | Yes: via intervals.icu | — | Free | Low |
| **Polar** | No: no third-party apps | No: no official route | — | — | — |
| **Huawei** | To be confirmed | To be confirmed | DevEco Studio | Free | High |
| **Fitbit** (Sense, Versa) | No (closed) | No | — | — | — |

## Apple Watch

The best alternative to Garmin. With **WorkoutKit** an app creates interval workouts with goals and pace, heart-rate or power alerts, and schedules them in the watch's **Workout** app, where they appear with your app's name and icon ([documentation](https://developer.apple.com/documentation/workoutkit), [WWDC23](https://developer.apple.com/videos/play/wwdc2023/10016/)). It's the equivalent of the `.FIT` file on Garmin.

How it would work:
- **iPhone + watch app** in SwiftUI. The iPhone reads `GET /api/reloj` from the bridge and schedules the workouts with `WorkoutScheduler`.
- The bridge's steps map almost one-to-one: `calentamiento` → `warmup`, `repetir` → `IntervalBlock(iterations:)`, `ritmo` → speed alert, `zona`/`fc` → heart-rate alert.
- **Macros** in a watch-face complication with WidgetKit.

Limits:
- You need a **Mac with Xcode**.
- With a free account ("Personal Team"), the installed app **expires after 7 days** and must be reinstalled; with the paid account (USD 99/year) it lasts a year and can be shared through TestFlight ([Apple](https://developer.apple.com/support/compare-memberships/)).

## Wear OS (Samsung Galaxy Watch, Google Pixel Watch and others)

Written in Kotlin and installed over ADB at no cost.
- **Macros**: a *tile* (swipe from the watch face) or a complication ([Wear OS](https://developer.android.com/training/wearables)).
- **Workouts**: there's no way to push them into Samsung Health or Fitbit as native workouts. The app has to **run them itself** with Health Services (`ExerciseClient`): track the current step, compare pace and heart rate, and vibrate on transitions ([ExerciseClient](https://developer.android.com/health-and-fitness/health-services/active-data)). More work, but fully under your control.
- Network: the watch can use the phone's connection or its own Wi-Fi/LTE.

## Amazfit (Zepp OS)

JavaScript apps. The watch doesn't call the internet directly: a **Side Service** running in the Zepp phone app does the `fetch` to the bridge and passes the data to the watch over Bluetooth ([architecture](https://docs.zepp.com/docs/guides/architecture/arc/), [fetch](https://docs.zepp.com/docs/reference/side-service-api/fetch/)). Similar to how Garmin uses Garmin Connect.
- **Macros**: easy, in a widget or app.
- **Workouts**: I found no public API to create native workouts from an app. One guide says intervals.icu syncs to Amazfit; unconfirmed.

## Coros, Suunto and Polar: workouts via intervals.icu

These brands don't allow your own apps (Suunto only during an activity), but they **do receive workouts** from training platforms. The most accessible is [intervals.icu](https://intervals.icu): free, with a personal API (an API key under *Settings → Developer*).

The flow would be:
1. A new bridge tool, `enviar_a_intervals`, that converts the steps into intervals.icu's text format and creates the event with `POST /api/v1/athlete/{id}/events` ([forum: API](https://forum.intervals.icu/t/api-access-to-intervals-icu/609), [cookbook](https://forum.intervals.icu/t/intervals-icu-api-integration-cookbook/80090)).
2. In intervals.icu, turn on *Upload planned workouts* and connect your Coros, Suunto or Garmin account.
3. The workout reaches the watch as a native one.

Which brands receive workouts this way, according to third-party guides ([1](https://icusync.icu/support), [2](https://lecoach.app/intervals-icu), [3](https://docs.intervalcoach.app/articles/9507601-syncing-workouts-to-your-devices-and-apps)):
- **Garmin, Coros, Suunto, Wahoo**: yes, in almost every source.
- **Polar**: sources disagree; most say no. Polar's official API (AccessLink) only **reads** training targets, it doesn't create them ([Polar AccessLink](https://www.polar.com/accesslink-api/)).
- **Amazfit and Huawei**: mentioned by a single guide. Unconfirmed.

Notes:
- Coros has a **partner API** with workout push, but only for approved companies ([Coros](https://support.coros.com/hc/en-us/articles/53181766856724-Partner-API-Access)).
- **Suunto** opened its **SuuntoPlus** editor in 2026 (VS Code, JavaScript and HTML) to build apps that run during an activity, with a simulator and install over USB or Bluetooth; it requires joining their partner program ([SuuntoPlus Editor](https://apizone.suunto.com/suuntoplusEditor), [announcement](https://www.suunto.com/sports/News-Articles-container-page/open-suuntoplus-built-by-the-community.-powered-by-suunto)). It could show the step target or a message from the AI while you run.
- With intervals.icu **you don't need a watch app**, so it's the fastest way to add brands. The trade-off: no macros on the wrist.

## Huawei

Huawei watches (Watch GT, Watch Fit) run HarmonyOS with "lite" JavaScript apps built in DevEco Studio. There are `fetch` examples in the simulator, but I found no clear documentation that it works on current Watch GT models, and the `@system.fetch` module is marked as no longer maintained ([OpenHarmony](https://gitcode.com/openharmony/docs/blob/master/en/application-dev/reference/apis-network-kit/js-apis-system-fetch.md)). Without a watch to test on, I wouldn't recommend it as a first step.

## Fitbit

Google stopped accepting new apps and updates for Sense, Versa and Ionic on November 28, 2026 ([9to5Google](https://9to5google.com/2026/11/09/fitbit-sense-versa-clocks-apps/)). Google's path is now Wear OS (Pixel Watch).

## Where to start

1. **intervals.icu**: a single new bridge tool adds Coros and Suunto (and a second route for Garmin). The fastest option.
2. **Apple Watch**: the most complete experience after Garmin, if you have a Mac.
3. **Wear OS**: complete and free, but you have to implement workout execution.
4. **Amazfit**: easy macros, limited workouts.

To build one, [08-extending.md](08-extending.md#building-it-with-your-ai) explains how to work on the project with an AI. Pull requests are welcome.
