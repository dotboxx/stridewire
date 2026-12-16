# 9. Solución de problemas

[English](../09-troubleshooting.md) · **Español**

## El reloj
| Ves | Qué pasa | Qué hacer |
|---|---|---|
| *Esperando datos* | El reloj nunca recibió un resumen. | Abre la app de Claude o manda uno con `guardar_resumen`. Revisa que Garmin Connect esté abierto en el celular con Bluetooth. |
| *Registra algo hoy* | El resumen es de otro día. | Registra algo hoy en Vida Fit. |
| *Token incorrecto* | El `WATCH_TOKEN` del reloj no coincide con el de Vercel. | Recompila con `./watch/build.sh package` y sube una versión nueva, o corrige el token en los ajustes de la app en Garmin Connect. |
| *Sin conexión al celular* | Bluetooth o Garmin Connect cerrados. | Abre Garmin Connect y sincroniza. |
| *Error -402 / -403* al descargar | Respuesta muy grande o sin memoria. | Revisa que el entreno no tenga decenas de pasos. |
| *Error 404* al descargar | El entreno ya no existe (cambió el plan). | Sal y entra a la app para refrescar la lista. |
| El glance se ve igual después de actualizar | La versión nueva sigue en *Pending Scan* o no se instaló. | Revisa el estado en tu panel de desarrollador, pulsa *Actualizar* en Connect IQ y sincroniza. Si sigue igual, quita y vuelve a agregar el glance. |

## La tienda de Garmin
- **Pending Scan**: Garmin revisa todos los archivos, también las betas. Espera de minutos a horas.
- **No me deja actualizar**: el número de versión debe ser mayor que el anterior.
- **"The launcher icon isn't compatible"**: es un aviso; el compilador escala el ícono.

## El conector
- **Claude/ChatGPT no ve las herramientas nuevas**: desactiva y vuelve a activar el conector, o abre un chat nuevo.
- **401 al llamar al conector**: la URL no tiene el `MCP_TOKEN` correcto.
- **"Error interno" al guardar**: el almacén Blob no está conectado. Revisa que exista `BLOB_READ_WRITE_TOKEN` en *Vercel → proyecto → Settings → Environment Variables* y vuelve a desplegar.

## La app de Claude
- **"Reloj sin conectar"** arriba: el nombre del conector en `config.js` no coincide con el de claude.ai, o falta declararlo al publicar.
- **El coach muestra "inputSchema nests deeper than 8"**: algún esquema de herramienta quedó muy anidado. Aplánalo.
- **Running dice "Sin conexión con Garmin"**: falta el conector de Garmin o tiene otro nombre (ver [04-claude.md](04-claude.md#el-panel-de-running-necesita-datos-de-garmin)).

## Ver qué guarda el puente
```bash
set -a; . bridge/.secrets.env; set +a
curl -s "$BRIDGE_URL/api/reloj" -H "authorization: Bearer $WATCH_TOKEN" | python3 -m json.tool
```
Y los registros en *Vercel → proyecto → Logs*.
