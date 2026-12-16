// El reloj descarga aquí un entreno como archivo .FIT y lo guarda como entreno nativo de Garmin.
// GET /api/fit?id=<id>  con  Authorization: Bearer <WATCH_TOKEN>
import { leer, leerExtras, okToken } from "../lib/store.js";
import { buscar, nombreFit } from "../lib/entrenos.js";
import { crearFit, pasosDe } from "../lib/fit.js";

export async function GET(request) {
  const auth = request.headers.get("authorization") || "";
  if (!okToken(auth.replace(/^Bearer\s+/i, ""), process.env.WATCH_TOKEN)) return new Response("no autorizado", { status: 401 });
  const id = new URL(request.url).searchParams.get("id") || "";
  const d = buscar(await leer(), await leerExtras(), id);
  if (!d) return new Response("no existe", { status: 404 });
  const bytes = crearFit(nombreFit(d), pasosDe(d));
  return new Response(bytes, { headers: { "content-type": "application/fit", "content-disposition": 'attachment; filename="entreno.fit"', "cache-control": "no-store" } });
}
