import { test } from "node:test";
import assert from "node:assert/strict";

process.env.MCP_TOKEN = "m".repeat(32);
process.env.WATCH_TOKEN = "w".repeat(32);
globalThis.__vidaFitMemoria = new Map();

const mcp = await import("../api/mcp.js");
const reloj = await import("../api/reloj.js");
const call = (body, token = process.env.MCP_TOKEN) =>
  mcp.POST(new Request("https://x/api/mcp?token=" + token, { method: "POST", body: JSON.stringify(body) }));

test("rechaza un token incorrecto", async () => {
  assert.equal((await call({ jsonrpc: "2.0", id: 1, method: "ping" }, "malo")).status, 401);
});

test("initialize, notificación y lista de herramientas", async () => {
  const init = await (await call({ jsonrpc: "2.0", id: 1, method: "initialize", params: { protocolVersion: "2025-06-18" } })).json();
  assert.equal(init.result.serverInfo.name, "vida-fit-reloj");
  assert.equal((await call({ jsonrpc: "2.0", method: "notifications/initialized" })).status, 202);
  const list = await (await call({ jsonrpc: "2.0", id: 2, method: "tools/list" })).json();
  assert.deepEqual(list.result.tools.map(t => t.name), ["guardar_resumen", "enviar_entreno", "ver_entrenos", "leer_resumen"]);
});

test("guarda el resumen y el reloj lo lee", async () => {
  const resumen = { fecha: "2026-12-15", comida: { meta: 2200, consumido: 1500, restantes: 700, proteina: { g: 110, meta: 150 }, carbos: { g: 150, meta: 245 }, grasa: { g: 40, meta: 60 } }, peso: { kg: 73.8 }, entreno: [{ tipo: "rodaje", titulo: "Rodaje suave", km: 6, pasos: ["10 min calentar"] }] };
  const r = await (await call({ jsonrpc: "2.0", id: 3, method: "tools/call", params: { name: "guardar_resumen", arguments: { resumen } } })).json();
  assert.ok(!r.result.isError);
  assert.equal((await reloj.GET(new Request("https://x/api/reloj"))).status, 401);
  const w = await (await reloj.GET(new Request("https://x/api/reloj", { headers: { authorization: "Bearer " + process.env.WATCH_TOKEN } }))).json();
  assert.equal(w.rest, 700);
  assert.deepEqual(w.p, [110, 150]);
  assert.equal(w.e[0].t, "Rodaje suave");
});

const fit = await import("../api/fit.js");
const { Decoder, Stream } = await import("@garmin/fitsdk");
const watch = { authorization: "Bearer " + "w".repeat(32) };
const hoy = new Date().toISOString().slice(0, 10);

test("la semana del plan y los entrenos sueltos se descargan como .FIT válidos", async () => {
  const resumen = { fecha: hoy, comida: {}, semana: [
    { fecha: hoy, tipo: "rodaje", titulo: "Rodaje suave", km: 5, pasos: ["Calentamiento: 10 min en Z1", "Principal: 5 km en Z2, FC 125-140", "Enfriamiento: 5 min caminando"] },
    { fecha: hoy, tipo: "fuerza", titulo: "Fuerza", pasos: [] }
  ] };
  await call({ jsonrpc: "2.0", id: 4, method: "tools/call", params: { name: "guardar_resumen", arguments: { resumen } } });
  const env = await (await call({ jsonrpc: "2.0", id: 5, method: "tools/call", params: { name: "enviar_entreno", arguments: {
    fecha: hoy, titulo: "Series 4x800", pasos: [{ tipo: "calentamiento", min: 10, zona: 1 }, { tipo: "repetir", veces: 4, pasos: [{ tipo: "carrera", m: 800, ritmo: ["4:35", "4:45"] }, { tipo: "recuperacion", min: 2 }] }, { tipo: "enfriamiento", min: 10 }] } } })).json();
  assert.ok(!env.result.isError);

  const w = await (await reloj.GET(new Request("https://x/api/reloj", { headers: watch }))).json();
  assert.equal(w.ents.length, 2, "la fuerza no se manda al reloj");
  assert.ok(w.ents.every(e => e.ok));

  assert.equal((await fit.GET(new Request("https://x/api/fit?id=" + w.ents[0].id))).status, 401);
  for (const e of w.ents) {
    const res = await fit.GET(new Request("https://x/api/fit?id=" + e.id, { headers: watch }));
    assert.equal(res.headers.get("content-type"), "application/fit");
    const d = new Decoder(Stream.fromByteArray(new Uint8Array(await res.arrayBuffer())));
    assert.ok(d.isFIT() && d.checkIntegrity());
    const { messages, errors } = d.read();
    assert.equal(errors.length, 0);
    assert.equal(messages.workoutMesgs[0].sport, "running");
    assert.ok(messages.workoutStepMesgs.length >= 3);
  }
  assert.equal((await fit.GET(new Request("https://x/api/fit?id=nada", { headers: watch }))).status, 404);
});
