# 5. Connect ChatGPT

**English** · [Español](es/05-chatgpt.md)

The bridge is a standard MCP server, so ChatGPT can use it as a connector to **send workouts to the watch** and **read or save the day's summary**. The Vida Fit app doesn't run in ChatGPT (it uses Claude-specific features).

> ChatGPT's menus change often. If something doesn't match, search its help for "custom connectors" or "MCP".

## 1. Enable custom connectors
Custom MCP connectors are available on paid plans under **Settings → Connectors** (on some plans you first have to turn on **developer mode** under *Advanced settings*).

## 2. Create the connector
1. **Create** (or *Add custom connector*).
2. Name: **Stridewire**.
3. MCP server URL: the one in `bridge/.connector.txt` (`https://<your-bridge>.vercel.app/mcp/<MCP_TOKEN>`).
4. Authentication: **none** (the token is in the URL). Accept the unverified-connector warning: it's your own server.

## 3. Use it
In a new chat, enable the connector (the **+** button or the tools menu) and ask:

> Use Stridewire to send me a 40-minute easy run for today: 10 min in Z1, 25 min in Z2 and 5 min walking.

ChatGPT will call `enviar_entreno`. On the watch: Vida Fit → Entrenos → tap it to download.

## Calories on the watch from ChatGPT
There's no food app in ChatGPT, but you can ask it to save your day:

> Today I logged 1650 kcal: 120 g protein, 170 g carbs and 55 g fat. My targets are 2200 kcal, 140 P, 250 C, 65 F. Save it to Stridewire with guardar_resumen using this format: {"fecha":"YYYY-MM-DD","comida":{"meta":…,"consumido":…,"restantes":…,"proteina":{"g":…,"meta":…},"carbos":{…},"grasa":{…}}}

For something automatic in ChatGPT you'd need to build an app with its Apps SDK that calls the same bridge: see [08-extending.md](08-extending.md).

## Useful custom instructions
Paste this into a Project's or GPT's instructions so it always knows how to use the bridge:

```
I have a connector "Stridewire" that sends workouts to my Garmin watch.
When I ask for a running workout, use enviar_entreno with structured steps:
tipo (calentamiento|carrera|recuperacion|descanso|enfriamiento|repetir), duration with min/seg/km/m,
target with zona (1-5), fc [min,max] or ritmo ["m:ss","m:ss"]; repeats with tipo "repetir", veces and pasos.
My zones: Z1 <125, Z2 125-140, Z3 140-155, Z4 155-170 (adjust them).
Keep replies short and tell me which date it was saved for.
```
