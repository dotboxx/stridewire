# 6. Other MCP clients

**English** · [Español](es/06-otros-clientes-mcp.md)

Any program that speaks MCP over HTTP can use your bridge with the URL in `bridge/.connector.txt`.

## Claude Code
```bash
claude mcp add --transport http stridewire "https://<your-bridge>.vercel.app/mcp/<MCP_TOKEN>"
```
Then in Claude Code: *"send me a 20-minute tempo run for Saturday"*.

Handy for automation: with Claude's scheduled tasks you can have it check your sleep and HRV **every morning** (with a Garmin connector) and adjust the day's workout on your watch.

## Cursor, Windsurf, VS Code and others
Add a remote HTTP server to their MCP configuration:
```json
{
  "mcpServers": {
    "stridewire": { "url": "https://<your-bridge>.vercel.app/mcp/<MCP_TOKEN>" }
  }
}
```

## From your own code (no AI)
The connector is JSON-RPC over HTTP. A workout with `curl`:

```bash
set -a; . bridge/.secrets.env; set +a
curl -s -X POST "$BRIDGE_URL/mcp/$MCP_TOKEN" -H 'content-type: application/json' -d '{
  "jsonrpc":"2.0","id":1,"method":"tools/call",
  "params":{"name":"enviar_entreno","arguments":{
    "fecha":"2026-12-20","titulo":"Tempo 20 min","km":7,
    "pasos":[{"tipo":"calentamiento","min":10,"zona":1},
             {"tipo":"carrera","min":20,"ritmo":["4:55","5:05"]},
             {"tipo":"enfriamiento","min":10,"zona":1}]}}}'
```

This lets you connect the watch to anything: a script that reads your TrainingPeaks plan, a spreadsheet or a Telegram bot.

## Connector tools

| Tool | Purpose |
|---|---|
| `enviar_entreno` | `{fecha, titulo, km?, pasos}` → shows up on the watch to download. Keeps the latest 10 from today on. |
| `ver_entrenos` | Lists what the watch can download from today on. |
| `guardar_resumen` | `{resumen}` → what the watch shows (format in [`api/reloj.js`](../bridge/api/reloj.js)). |
| `leer_resumen` | Returns the last saved summary. |
