// Builds vida-fit.html from the two apps (fuente/*.html) and your config.js.
// Cada app vive en su propio shadow root: mismo código, mismos datos, sin choques de CSS ni de JS.
// Uso: node vida-fit/build.mjs
import { readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const orig = join(here, "fuente");
const CONFIG = (await import("./config.js")).default;

function split(html) {
  const styles = [...html.matchAll(/<style[^>]*>([\s\S]*?)<\/style>/g)].map(m => m[1]);
  const scripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]);
  if (scripts.length !== 1) throw new Error("se esperaba un solo <script>");
  let body = html.slice(html.indexOf("<body>") + 6, html.indexOf("<script>"));
  body = body
    .replace(/<style[^>]*>[\s\S]*?<\/style>/g, "")
    .replace(/<title>[\s\S]*?<\/title>/g, "")
    .replace(/<meta[^>]*>/g, "")
    .replace(/<link[^>]*>/g, "");
  return { css: styles.join("\n"), js: scripts[0], body: body.trim() };
}

// Selectores de documento -> selectores del contenedor
function scopeCss(css) {
  return css
    .replace(/:root:not\(\[data-theme="light"\]\)/g, ':host(:not([data-theme="light"]))')
    .replace(/:root(\[[^\]]+\])/g, ":host($1)")
    .replace(/:root/g, ":host")
    .replace(/(^|[{},;\s>])html(?=\s*[{,.:\[])/g, "$1:host")
    .replace(/(^|[{},;\s>])body(?=\s*[{,.:\[])/g, "$1.vf-body");
}

// Dentro del contenedor la cabecera pegajosa va debajo de la barra de Vida Fit
const EXTRA_CSS = `
:host{display:block}
.vf-body{min-height:100vh}
header{top:var(--vf-bar)!important;padding-top:0!important}
`;

function wrapJs(name, js, exportsCode) {
  if (/^\s*(import|export)\s/m.test(js)) throw new Error(name + ": usa módulos");
  const hook = `\n;try{\n${exportsCode}\n}catch(e){console.error("[vida-fit] ${name}",e)}\n`;
  // Si el código entero va dentro de un bloque { }, el enganche tiene que quedar dentro de ese bloque.
  const t = js.trim();
  const body = t.startsWith("{") && t.endsWith("}") ? t.slice(0, -1) + hook + "}" : js + hook;
  return `;(function(document){\n${body}\n})(VF.doc("${name}"));`;
}

const macros = split(readFileSync(join(orig, "macros.html"), "utf8"));
const running = split(readFileSync(join(orig, "running.html"), "utf8"));

// Lo que la barra necesita leer de cada app para armar el resumen del reloj.
// Se envuelve render para avisar cuando cambian los datos.
const MACROS_EXPORTS = `
VF.api.macros={
  today:()=>today, ready:()=>loaded,
  totals, dayTargets, dayItems, meals:MEALS,
  weights:()=>weights,
  rerender:()=>{ if(loaded) render(); }
};
{const _r=render; render=function(){ const out=_r.apply(this,arguments); VF.changed(); return out; };}
`;
const RUNNING_EXPORTS = `
VF.api.running={ today:()=>today, plans:()=>allPlans(), monday, kinds:KINDS };
{const _r=renderTab; let _sig=""; renderTab=function(){
  const out=_r.apply(this,arguments);
  // Si cambió el plan, Comida recalcula las metas por entreno
  const sig=JSON.stringify(Object.keys(plans||{}).sort().map(k=>[k,plans[k]&&plans[k].createdAt]))+"|"+gym.join(",");
  if(sig!==_sig){ _sig=sig; if(VF.api.macros&&VF.api.macros.rerender) VF.api.macros.rerender(); }
  VF.changed(); return out; };}
`;

const tpl = (id, a) => `<template id="${id}"><style>${scopeCss(a.css)}${EXTRA_CSS}</style><div class="vf-body">${a.body}</div></template>`;

const shell = readFileSync(join(orig, "shell.html"), "utf8");
const out = shell
  .replace("<!--CONFIG-->", () => "<script>window.VF_CONFIG=" + JSON.stringify(CONFIG).replace(/</g, "\\u003c") + ";</script>")
  .replace("<!--TEMPLATES-->", () => tpl("tpl-macros", macros) + "\n" + tpl("tpl-running", running))
  .replace("<!--APPS-->", () =>
    "<script>" + wrapJs("macros", macros.js, MACROS_EXPORTS).replace(/<\/script/gi, "<\\/script") + "</script>\n" +
    "<script>" + wrapJs("running", running.js, RUNNING_EXPORTS).replace(/<\/script/gi, "<\\/script") + "</script>\n" +
    "<script>VF.start()</script>");

writeFileSync(join(here, "vida-fit.html"), out);
console.log("vida-fit.html", (out.length / 1024).toFixed(0) + " KB");
