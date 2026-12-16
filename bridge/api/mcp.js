// Conector MCP (Streamable HTTP, respuestas JSON, sin sesión) para claude.ai.
// La app Vida Fit llama a guardar_resumen cada vez que cambia tu día.
// URL del conector: https://<proyecto>.vercel.app/mcp/<MCP_TOKEN>
import { guardar, leer, leerExtras, guardarExtras, okToken } from "../lib/store.js";
import { lista, nombreFit, tienePasos } from "../lib/entrenos.js";

const PROTOCOL = "2025-06-18";
const PASO = {
  type: "object",
  properties: {
    tipo: { type: "string", enum: ["calentamiento", "carrera", "recuperacion", "descanso", "enfriamiento", "repetir"] },
    min: { type: "number", description: "Duración en minutos" },
    seg: { type: "number", description: "Duración en segundos" },
    km: { type: "number", description: "Distancia en km" },
    m: { type: "number", description: "Distancia en metros" },
    zona: { type: "integer", minimum: 1, maximum: 5, description: "Zona de FC del reloj" },
    fc: { type: "array", items: { type: "integer" }, minItems: 2, maxItems: 2, description: "FC mínima y máxima en ppm" },
    ritmo: { type: "array", items: { type: "string" }, minItems: 2, maxItems: 2, description: "Ritmo en min/km, p. ej. [\"4:30\", \"4:50\"]" },
    veces: { type: "integer", description: "Solo en 'repetir': cuántas veces" },
    pasos: { type: "array", items: { type: "object" }, description: "Solo en 'repetir': los pasos que se repiten (mismo formato)" }
  },
  required: ["tipo"]
};
const TOOLS = [
  {
    name: "guardar_resumen",
    description: "Guarda el resumen del día de Vida Fit (calorías, macros, peso y entreno de hoy) para que lo lea el reloj Garmin.",
    inputSchema: {
      type: "object",
      properties: { resumen: { type: "object", description: "Resumen del día que arma la app Vida Fit." } },
      required: ["resumen"]
    }
  },
  {
    name: "enviar_entreno",
    description: "Manda un entreno de carrera al reloj Garmin del usuario. En el reloj, Vida Fit lo descarga como entrenamiento nativo de Garmin (con alertas de ritmo o FC y aviso al cambiar de paso). Un paso sin duración dura hasta presionar LAP. Usa 'repetir' para series. Ejemplo de series: [{tipo:'calentamiento',min:10,zona:1},{tipo:'repetir',veces:4,pasos:[{tipo:'carrera',m:800,ritmo:['4:35','4:45']},{tipo:'recuperacion',min:2,zona:1}]},{tipo:'enfriamiento',min:10}].",
    inputSchema: {
      type: "object",
      properties: {
        fecha: { type: "string", description: "Día del entreno, AAAA-MM-DD" },
        titulo: { type: "string", description: "Nombre corto, p. ej. 'Series 4x800'" },
        km: { type: "number", description: "Distancia total aproximada" },
        pasos: { type: "array", items: PASO }
      },
      required: ["fecha", "titulo", "pasos"]
    }
  },
  {
    name: "ver_entrenos",
    description: "Lista los entrenos que el reloj puede descargar desde hoy: los del plan semanal de Vida Fit y los mandados con enviar_entreno.",
    inputSchema: { type: "object", properties: {} }
  },
  {
    name: "leer_resumen",
    description: "Devuelve el último resumen del día guardado para el reloj.",
    inputSchema: { type: "object", properties: {} }
  }
];

const json = (body, status = 200) => new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json" } });
const result = (id, r) => ({ jsonrpc: "2.0", id, result: r });
const error = (id, code, message) => ({ jsonrpc: "2.0", id, error: { code, message } });
const text = t => ({ content: [{ type: "text", text: t }] });

async function handle(msg) {
  const { id, method, params } = msg;
  switch (method) {
    case "initialize":
      return result(id, {
        protocolVersion: params && params.protocolVersion ? params.protocolVersion : PROTOCOL,
        capabilities: { tools: {} },
        serverInfo: { name: "vida-fit-reloj", version: "1.0.0" }
      });
    case "ping":
      return result(id, {});
    case "tools/list":
      return result(id, { tools: TOOLS });
    case "tools/call": {
      const name = params && params.name, args = (params && params.arguments) || {};
      if (name === "guardar_resumen") {
        const r = args.resumen;
        if (!r || typeof r !== "object" || Array.isArray(r)) return result(id, { ...text("Falta el resumen."), isError: true });
        const s = JSON.stringify(r);
        if (s.length > 40000) return result(id, { ...text("El resumen es demasiado grande."), isError: true });
        const saved = await guardar(r);
        return result(id, { ...text("Guardado para el reloj: " + saved.fecha), structuredContent: { ok: true, actualizado: saved.actualizado } });
      }
      if (name === "enviar_entreno") {
        const { fecha, titulo, km, pasos } = args;
        if (!/^\d{4}-\d{2}-\d{2}$/.test(fecha || "")) return result(id, { ...text("La fecha debe ser AAAA-MM-DD."), isError: true });
        if (!Array.isArray(pasos) || !pasos.length) return result(id, { ...text("Faltan los pasos."), isError: true });
        if (JSON.stringify(pasos).length > 6000) return result(id, { ...text("El entreno es demasiado largo."), isError: true });
        const hoy = new Date(Date.now() - 12 * 3600e3).toISOString().slice(0, 10);
        const t = String(titulo || "Entreno").slice(0, 40);
        const previos = (await leerExtras()).filter(d => d.fecha >= hoy && !(d.fecha === fecha && d.titulo === t));
        const nuevo = { id: "x" + Date.now().toString(36), fecha, titulo: t, km: Number(km) || 0, tipo: "calidad", garmin: { pasos } };
        await guardarExtras([...previos, nuevo].slice(-10));
        return result(id, { ...text("Listo. En el reloj aparecerá como \"" + nombreFit(nuevo) + "\": abre Vida Fit, baja a Entrenos y tócalo para descargarlo."), structuredContent: { ok: true, id: nuevo.id } });
      }
      if (name === "ver_entrenos") {
        const l = lista(await leer(), await leerExtras()).map(d => ({ id: d.id, fecha: d.fecha, nombre: nombreFit(d), listo_para_reloj: tienePasos(d) }));
        return result(id, { ...text(l.length ? JSON.stringify(l) : "No hay entrenos desde hoy."), structuredContent: { entrenos: l } });
      }
      if (name === "leer_resumen") {
        const r = await leer();
        return result(id, { ...text(r ? JSON.stringify(r) : "Todavía no hay resumen guardado."), structuredContent: r ? { resumen: r } : { resumen: null } });
      }
      return error(id, -32602, "Herramienta desconocida: " + name);
    }
    default:
      return id === undefined ? null : error(id, -32601, "Método no soportado: " + method);
  }
}

export async function POST(request) {
  const token = new URL(request.url).searchParams.get("token");
  if (!okToken(token, process.env.MCP_TOKEN)) return json({ error: "no autorizado" }, 401);
  let body;
  try { body = await request.json(); } catch (e) { return json(error(null, -32700, "JSON inválido"), 400); }
  const batch = Array.isArray(body);
  const out = [];
  for (const m of batch ? body : [body]) {
    try { const r = await handle(m); if (r) out.push(r); }
    catch (e) { out.push(error(m && m.id, -32603, "Error interno")); }
  }
  if (!out.length) return new Response(null, { status: 202 });
  return json(batch ? out : out[0]);
}

// Sin flujo de eventos del servidor: el cliente debe usar POST.
export function GET() { return new Response(null, { status: 405, headers: { allow: "POST" } }); }
export function DELETE() { return new Response(null, { status: 405, headers: { allow: "POST" } }); }
