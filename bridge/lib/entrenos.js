// Lista de entrenos que el reloj puede descargar: la semana del plan de Running
// (llega dentro del resumen de Vida Fit) más los que Claude manda sueltos.
import { pasosDe } from "./fit.js";

const DIAS = ["Dom", "Lun", "Mar", "Mié", "Jue", "Vie", "Sáb"];
const SIN_RELOJ = new Set(["fuerza", "descanso"]);

export function nombreFit(d) {
  const f = new Date(d.fecha + "T12:00:00Z");
  return (DIAS[f.getUTCDay()] + " " + f.getUTCDate() + " " + (d.titulo || "Entreno")).slice(0, 24);
}

export function lista(resumen, extras) {
  const hoy = resumen && resumen.fecha || new Date(Date.now() - 12 * 3600e3).toISOString().slice(0, 10);
  const out = [];
  (resumen && Array.isArray(resumen.semana) ? resumen.semana : []).forEach((d, i) => {
    if (d && d.fecha >= hoy && !SIN_RELOJ.has(d.tipo)) out.push({ ...d, id: d.fecha + "-" + i });
  });
  (extras || []).forEach(d => { if (d && d.fecha >= hoy) out.push(d); });
  out.sort((a, b) => a.fecha.localeCompare(b.fecha));
  return out.slice(0, 10);
}

export const buscar = (resumen, extras, id) => lista(resumen, extras).find(d => d.id === id) || null;
export const tienePasos = d => pasosDe(d).length > 0;
