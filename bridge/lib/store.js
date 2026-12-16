// Guarda el resumen del día en Vercel Blob, en un almacén privado (sin URL pública).
// Variable: BLOB_READ_WRITE_TOKEN (la pone Vercel al conectar el almacén al proyecto).
import { timingSafeEqual } from "node:crypto";
import { put, get, BlobNotFoundError } from "@vercel/blob";

const PATH = "vida-fit/resumen.json";
// Solo en las pruebas: un Map en memoria en lugar de Blob.
const mem = () => globalThis.__vidaFitMemoria;

export async function guardar(resumen) {
  const doc = { ...resumen, actualizado: Date.now() };
  await escribir(PATH, doc);
  return doc;
}

export const leer = () => leerJson(PATH);

// Entrenos sueltos que Claude manda desde cualquier chat
const EXTRAS = "vida-fit/entrenos.json";
export const leerExtras = async () => (await leerJson(EXTRAS)) || [];
export const guardarExtras = lista => escribir(EXTRAS, lista);

async function escribir(path, doc) {
  if (mem()) { mem().set(path, JSON.stringify(doc)); return; }
  await put(path, JSON.stringify(doc), {
    access: "private",
    allowOverwrite: true,
    addRandomSuffix: false,
    contentType: "application/json",
    cacheControlMaxAge: 60
  });
}

async function leerJson(path) {
  if (mem()) { const v = mem().get(path); return v ? JSON.parse(v) : null; }
  let r;
  try { r = await get(path, { access: "private", useCache: false }); }
  catch (e) { if (e instanceof BlobNotFoundError) return null; throw e; }
  if (!r || r.statusCode !== 200 || !r.stream) return null;
  return JSON.parse(await new Response(r.stream).text());
}

export function okToken(given, expected) {
  if (!given || !expected) return false;
  const a = Buffer.from(String(given)), b = Buffer.from(String(expected));
  return a.length === b.length && timingSafeEqual(a, b);
}
