# 4. Connect Claude

**English** · [Español](es/04-claude.md)

Claude is the full experience: the **Vida Fit** app inside Claude sends your day to the watch automatically, and in any chat you can ask for workouts.

## 1. Add the connector
1. Open `bridge/.connector.txt` (created by the script). It holds the name and URL: `https://<your-bridge>.vercel.app/mcp/<MCP_TOKEN>`.
2. On [claude.ai](https://claude.ai): **Settings → Connectors → Add custom connector**.
3. Name: **Stridewire** (or whatever you set in `claude-app/config.js` → `connectors.watch`). URL: the one from your file.
4. Save. It doesn't ask you to sign in: the security is the token in the URL, so **don't share that URL**.

Try it in a new chat: *"Use Stridewire and tell me which workouts are on my watch"*. Claude will call `ver_entrenos`.

## 2. Ask for workouts from any chat
> Send to my watch for tomorrow: 10 min easy warm-up, 6×400 m at 4:30/km with 90 s jog recoveries, and a 10 min cool-down.

Claude calls `enviar_entreno` and the workout appears on the watch under **Entrenos**. More examples in [07-workouts.md](07-workouts.md).

## 3. Publish the Vida Fit app (optional, recommended)

### Configure
Edit [`claude-app/config.js`](../claude-app/config.js): your food targets, time zone, what the coaches should know about you, and the exact names of your connectors. Then:

```bash
node claude-app/build.mjs     # writes claude-app/vida-fit.html
```

### Publish in Claude
Artifacts that use stored data, connectors and the model need Claude to **declare those capabilities** when publishing them. The simplest way:

1. Open a new chat in Claude and attach `claude-app/vida-fit.html`.
2. Write:
   > Publish this file as is as an artifact called "Vida Fit". Declare these capabilities: `db`, `sample` with images, and `mcp` with the servers "Stridewire" (tool `guardar_resumen`) and "Garmin" (tools `get_activities`, `get_activity_details`, `get_activity_route`, `get_daily_summary`, `get_sleep`, `get_hrv`, `get_heart_rate`, `get_user_metrics`). Don't change the code.
3. Open the artifact. The first time it will ask for permission to use the connector and the model: accept.

If you use **Claude Code** with the artifacts server, you can ask the same from the terminal.

At the top right you'll see the sync status: *"Reloj 14:32"* means the last update reached the bridge.

### The Running tab needs Garmin data
The **Running** tab reads your activities, sleep and HRV through a **Garmin MCP connector** (name in `config.js` → `connectors.garmin`). Garmin doesn't offer an official one for individuals; there are community MCP servers (search "garmin mcp" on GitHub) that use Garmin Connect's unofficial API with your login. Review any server carefully before giving it your credentials.

- If your server uses **different tool names**, adjust them in `fuente/running.html` (search for `garminTool(`).
- **Without a Garmin connector**, Food, the watch and the weekly plan still work; you only lose the charts and the data-driven advice.

## Your strength routine
In **Running → Entrenos**, the **"Tu rutina de fuerza"** card lets you set your gym split once: pick a preset (push/pull/legs 5 or 6 days, upper/lower, full body) or choose each day. From then on:
- It appears automatically in every week's plan, even before the coach has planned the runs.
- The coach knows it and only plans runs around it (no intervals or long run the day after legs; easy runs on gym days).
- Food targets treat those days as strength days.

## What happens behind the scenes
- Each change to your day (food, weight, plan) waits 3 seconds and calls `guardar_resumen` with a short summary. If nothing changed, nothing is sent.
- When the Running coach builds a week, each run session carries `pasos_reloj` (structured steps) so the watch downloads them exactly.
- Food targets rise on interval or long-run days and drop on rest days, keeping the weekly total (`config.js` → `trainingBoost`).
