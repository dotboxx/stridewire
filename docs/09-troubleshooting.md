# 9. Troubleshooting

**English** · [Español](es/09-problemas.md)

The watch app's messages are in Spanish; the English meaning is in brackets.

## The watch
| You see | What's going on | What to do |
|---|---|---|
| *Esperando datos* [waiting for data] | The watch has never received a summary. | Open the Claude app or send one with `guardar_resumen`. Check that Garmin Connect is open on the phone with Bluetooth on. |
| *Registra algo hoy* [log something today] | The summary is from another day. | Log something today in Vida Fit. |
| *Token incorrecto* [wrong token] | The watch's `WATCH_TOKEN` doesn't match Vercel's. | Rebuild with `./watch/build.sh package` and upload a new version, or fix the token in the app's settings in Garmin Connect. |
| *Sin conexión al celular* [no phone connection] | Bluetooth or Garmin Connect is off. | Open Garmin Connect and sync. |
| *Error -402 / -403* when downloading | Response too large or out of memory. | Make sure the workout doesn't have dozens of steps. |
| *Error 404* when downloading | The workout no longer exists (the plan changed). | Leave and reopen the app to refresh the list. |
| *Este reloj no descarga entrenos* [this watch can't download workouts] | The model doesn't support workouts downloaded by apps. | The list is read-only on that watch. |
| The glance looks the same after updating | The new version is still in *Pending Scan* or wasn't installed. | Check the status in your developer dashboard, tap *Update* in Connect IQ and sync. If it still doesn't change, remove and re-add the glance. |

## Garmin's store
- **Pending Scan**: Garmin scans every file, betas included. Wait from minutes to hours.
- **It won't let me update**: the version number must be higher than the previous one.
- **"The launcher icon isn't compatible"**: just a warning; the compiler scales the icon.

## The connector
- **Claude/ChatGPT doesn't see new tools**: turn the connector off and on, or open a new chat.
- **401 when calling the connector**: the URL doesn't have the right `MCP_TOKEN`.
- **"Internal error" when saving**: the Blob store isn't connected. Check that `BLOB_READ_WRITE_TOKEN` exists under *Vercel → project → Settings → Environment Variables* and redeploy.

## The Claude app
- **"Reloj sin conectar"** [watch not connected] at the top: the connector name in `config.js` doesn't match the one on claude.ai, or it wasn't declared when publishing.
- **The coach shows "inputSchema nests deeper than 8"**: a tool schema is nested too deeply. Flatten it.
- **Running says "Sin conexión con Garmin"** [no Garmin connection]: the Garmin connector is missing or has a different name (see [04-claude.md](04-claude.md#the-running-tab-needs-garmin-data)).

## See what the bridge holds
```bash
set -a; . bridge/.secrets.env; set +a
curl -s "$BRIDGE_URL/api/reloj" -H "authorization: Bearer $WATCH_TOKEN" | python3 -m json.tool
```
And the logs under *Vercel → project → Logs*.
