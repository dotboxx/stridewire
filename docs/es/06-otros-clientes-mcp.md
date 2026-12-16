# 6. Otros clientes MCP

[English](../06-other-mcp-clients.md) · **Español**

Cualquier programa que hable MCP por HTTP puede usar tu puente con la URL de `bridge/.connector.txt`.

## Claude Code
```bash
claude mcp add --transport http stridewire "https://<tu-puente>.vercel.app/mcp/<MCP_TOKEN>"
```
Luego en Claude Code: *"mándame al reloj un tempo de 20 minutos para el sábado"*.

Útil para automatizar: con las tareas programadas de Claude puedes pedir que **cada mañana** revise tu sueño y tu HRV (con un conector de Garmin) y ajuste el entreno del día en tu reloj.

## Cursor, Windsurf, VS Code y otros
En su configuración de servidores MCP agrega un servidor remoto por HTTP:
```json
{
  "mcpServers": {
    "stridewire": { "url": "https://<tu-puente>.vercel.app/mcp/<MCP_TOKEN>" }
  }
}
```

## Desde tu propio código (sin IA)
El conector es JSON-RPC sobre HTTP. Un entreno con `curl`:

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

Así puedes conectar el reloj con lo que quieras: un script que lea tu plan de TrainingPeaks, una hoja de cálculo o un bot de Telegram.

## Herramientas del conector

| Herramienta | Para qué |
|---|---|
| `enviar_entreno` | `{fecha, titulo, km?, pasos}` → aparece en el reloj para descargar. Guarda los últimos 10 desde hoy. |
| `ver_entrenos` | Lista lo que el reloj puede descargar desde hoy. |
| `guardar_resumen` | `{resumen}` → lo que muestra el reloj (ver formato en [`api/reloj.js`](../../bridge/api/reloj.js)). |
| `leer_resumen` | Devuelve el último resumen guardado. |
