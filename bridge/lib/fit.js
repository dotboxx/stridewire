// Convierte un entreno de Vida Fit en un archivo .FIT de entrenamiento (formato oficial de Garmin).
//
// Pasos estructurados (lo que manda Claude):
//   { tipo: "calentamiento"|"carrera"|"recuperacion"|"descanso"|"enfriamiento"|"repetir",
//     min?, km?, m?, seg?          duración; sin duración = hasta presionar LAP
//     zona?: 1-5 | fc?: [min, max] | ritmo?: ["4:30", "4:50"]   objetivo
//     veces?, pasos?: [...]        solo para "repetir" }
// Si un día solo trae pasos en texto ("Principal: 3,5 km en Z2, FC 125-140") se interpretan con leerTexto().
import { Encoder, Profile } from "@garmin/fitsdk";

const INTENSIDAD = { calentamiento: "warmup", enfriamiento: "cooldown", recuperacion: "recovery", descanso: "rest", carrera: "active" };

export function pasosDe(dia) {
  const g = dia && dia.garmin;
  if (g && Array.isArray(g.pasos) && g.pasos.length) return g.pasos;
  return leerTexto(Array.isArray(dia?.pasos) ? dia.pasos : []);
}

// ---------- Lectura de pasos en texto ----------
const num = s => parseFloat(String(s).replace(",", "."));
const segs = s => { const [m, x] = s.split(":"); return +m * 60 + +x; };
const mmss = n => Math.floor(n / 60) + ":" + String(Math.round(n % 60)).padStart(2, "0");

function tipoDe(t) {
  if (/calent/.test(t)) return "calentamiento";
  if (/enfri|vuelta a la calma/.test(t)) return "enfriamiento";
  if (/recup/.test(t)) return "recuperacion";
  if (/descans/.test(t)) return "descanso";
  return "carrera";
}

function duracion(t) {
  const m = t.match(/(\d+(?:[.,]\d+)?)\s*(km|min|seg|s|m)\b/);
  if (!m) return {};
  const v = num(m[1]);
  return { km: { km: v }, min: { min: v }, seg: { seg: v }, s: { seg: v }, m: { m: v } }[m[2]];
}

function objetivo(t) {
  let m = t.match(/fc\D{0,12}?(\d{2,3})\s*(?:-|–|a)\s*(\d{2,3})/);
  if (m) return { fc: [+m[1], +m[2]] };
  m = t.match(/(\d{1,2}:\d{2})\s*(?:(?:-|–|a)\s*(\d{1,2}:\d{2}))?\s*(?:min)?\s*\/\s*km/);
  if (m) {
    if (m[2]) return { ritmo: [m[1], m[2]] };
    const s = segs(m[1]);
    return { ritmo: [mmss(s - 10), mmss(s + 10)] };
  }
  m = t.match(/\bz([1-5])\b/);
  if (m) return { zona: +m[1] };
  m = t.match(/fc\D{0,20}?(?:por debajo de|menos de|bajo)\s*(\d{2,3})/);
  if (m) return { fc: [Math.max(60, +m[1] - 30), +m[1]] };
  return {};
}

export function leerTexto(lineas) {
  const out = [];
  for (const linea of lineas) {
    const t = String(linea).toLowerCase();
    const [etq, ...resto] = t.split(":");
    const cuerpo = resto.length ? resto.join(":") : t;
    const tipo = tipoDe(resto.length ? etq : t);
    // Series: "4x800 m a 4:40/km con 2 min de trote"
    const s = cuerpo.match(/(\d+)\s*[x×]\s*(\d+(?:[.,]\d+)?)\s*(km|min|seg|s|m)\b/);
    if (s) {
      const [antes, despues] = cuerpo.split(/\bcon\b|\brecup|\bpausa/);
      const trabajo = { tipo: "carrera", ...duracion(s[2] + " " + s[3]), ...objetivo(antes) };
      const pasos = [trabajo];
      if (despues) pasos.push({ tipo: "recuperacion", ...duracion(despues), ...objetivo(despues) });
      out.push({ tipo: "repetir", veces: +s[1], pasos });
    } else {
      out.push({ tipo, ...duracion(cuerpo), ...objetivo(cuerpo) });
    }
  }
  return out;
}

// ---------- Escritura del .FIT ----------
function paso(p, i) {
  const m = { mesgNum: Profile.MesgNum.WORKOUT_STEP, messageIndex: i, intensity: INTENSIDAD[p.tipo] || "active" };
  if (p.min) Object.assign(m, { durationType: "time", durationValue: Math.round(p.min * 60000) });
  else if (p.seg) Object.assign(m, { durationType: "time", durationValue: Math.round(p.seg * 1000) });
  else if (p.km) Object.assign(m, { durationType: "distance", durationValue: Math.round(p.km * 100000) });
  else if (p.m) Object.assign(m, { durationType: "distance", durationValue: Math.round(p.m * 100) });
  else Object.assign(m, { durationType: "open", durationValue: 0 });

  if (p.zona >= 1 && p.zona <= 5) Object.assign(m, { targetType: "heartRate", targetValue: p.zona });
  else if (Array.isArray(p.fc) && p.fc.length === 2) Object.assign(m, { targetType: "heartRate", targetValue: 0, customTargetValueLow: p.fc[0] + 100, customTargetValueHigh: p.fc[1] + 100 });
  else if (Array.isArray(p.ritmo) && p.ritmo.length === 2) {
    const a = segs(p.ritmo[0]), b = segs(p.ritmo[1]);
    // velocidad en mm/s; el ritmo más lento es la velocidad baja
    Object.assign(m, { targetType: "speed", targetValue: 0, customTargetValueLow: Math.round(1e6 / Math.max(a, b)), customTargetValueHigh: Math.round(1e6 / Math.min(a, b)) });
  } else Object.assign(m, { targetType: "open", targetValue: 0 });
  return m;
}

export function crearFit(nombre, pasos) {
  const mensajes = [];
  const agregar = lista => {
    for (const p of lista) {
      if (p.tipo === "repetir" && Array.isArray(p.pasos) && p.pasos.length) {
        const desde = mensajes.length;
        agregar(p.pasos);
        mensajes.push({ mesgNum: Profile.MesgNum.WORKOUT_STEP, messageIndex: mensajes.length,
          durationType: "repeatUntilStepsCmplt", durationValue: desde, targetType: "open", targetValue: Math.max(1, Math.min(50, p.veces | 0)) });
      } else {
        mensajes.push(paso(p, mensajes.length));
      }
    }
  };
  agregar(pasos);
  if (!mensajes.length) mensajes.push(paso({ tipo: "carrera" }, 0));

  const e = new Encoder();
  e.writeMesg({ mesgNum: Profile.MesgNum.FILE_ID, type: "workout", manufacturer: "development", product: 0, timeCreated: new Date(), serialNumber: 1 });
  e.writeMesg({ mesgNum: Profile.MesgNum.WORKOUT, sport: "running", subSport: "generic", numValidSteps: mensajes.length, wktName: String(nombre).slice(0, 24) });
  for (const m of mensajes) e.writeMesg(m);
  return e.close();
}
