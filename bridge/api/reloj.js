// Lo que pide el reloj (Connect IQ, Communications.makeWebRequest) a través de Garmin Connect en el celular.
// GET /api/reloj  con  Authorization: Bearer <WATCH_TOKEN>
// Devuelve un JSON corto con nombres cortos para gastar poca memoria en el reloj.
import { leer, leerExtras, okToken } from "../lib/store.js";
import { lista, nombreFit, tienePasos } from "../lib/entrenos.js";

const json = (body, status = 200) => new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json", "cache-control": "no-store" } });
const clip = (s, n) => String(s || "").slice(0, n);

export async function GET(request) {
  const auth = request.headers.get("authorization") || "";
  if (!okToken(auth.replace(/^Bearer\s+/i, ""), process.env.WATCH_TOKEN)) return json({ error: "no autorizado" }, 401);
  const r = await leer();
  const extras = await leerExtras();
  if (!r) return json({ ok: false, ents: ents(null, extras) });
  const c = r.comida || {};
  return json({
    ok: true,
    f: r.fecha,                       // día del resumen (AAAA-MM-DD)
    u: Math.round((r.actualizado || 0) / 1000), // última actualización, segundos Unix
    meta: c.meta | 0, com: c.consumido | 0, rest: c.restantes | 0,
    p: [c.proteina?.g | 0, c.proteina?.meta | 0],
    c: [c.carbos?.g | 0, c.carbos?.meta | 0],
    g: [c.grasa?.g | 0, c.grasa?.meta | 0],
    peso: r.peso ? r.peso.kg : null,
    e: (r.entreno || []).slice(0, 2).map(e => ({ t: clip(e.titulo, 28), k: e.km || 0, tipo: clip(e.tipo, 12), pasos: (e.pasos || []).slice(0, 6).map(p => clip(p, 90)) })),
    ents: ents(r, extras)
  });
}

// Entrenos descargables: id, fecha, nombre en el reloj, km y si trae pasos
const ents = (r, extras) => lista(r, extras).map(d => ({ id: d.id, f: d.fecha, t: nombreFit(d), k: d.km || 0, ok: tienePasos(d) }));
