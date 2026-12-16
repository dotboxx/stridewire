# 2. Instalar el puente en Vercel

[English](../02-vercel.md) · **Español**

Tiempo: unos 5 minutos. Costo: **gratis** (plan Hobby de Vercel).

## Antes de empezar

- [Node.js 20 o superior](https://nodejs.org)
- `openssl` y `python3` (vienen en Linux y macOS; en Windows usa WSL)
- Una cuenta en [vercel.com](https://vercel.com) (puedes entrar con GitHub)

## Opción A: con el script (recomendado)

```bash
git clone https://github.com/dotboxx/stridewire.git
cd stridewire
./scripts/setup.sh mi-stridewire
```

El script:
1. Genera `MCP_TOKEN` y `WATCH_TOKEN` en `bridge/.secrets.env` (permisos 600, ignorado por git).
2. Te pide iniciar sesión en Vercel si hace falta (se abre el navegador).
3. Crea el proyecto, un **almacén Blob privado** conectado a él y sube los tokens como variables cifradas.
4. Despliega y prueba que responda.
5. Escribe la URL del conector en `bridge/.connector.txt`.
6. Prepara la app del reloj: un ID propio en `watch/manifest.xml` y tu clave de desarrollador en `~/.ciq/developer_key.der`.

> **Guarda bien `~/.ciq/developer_key.der`.** Garmin firma tus actualizaciones con esa clave; si la pierdes, tendrás que crear la app de nuevo.

## Opción B: a mano

```bash
cd bridge
npm install
npx vercel login
npx vercel link --yes --project mi-stridewire

# almacén privado (crea BLOB_READ_WRITE_TOKEN en el proyecto)
npx vercel blob create-store mi-stridewire --access private --environment production --yes

# tokens
openssl rand -hex 24   # cópialo como MCP_TOKEN
openssl rand -hex 24   # cópialo como WATCH_TOKEN
npx vercel env add MCP_TOKEN production --sensitive
npx vercel env add WATCH_TOKEN production --sensitive

npx vercel deploy --prod
```

Luego crea `bridge/.secrets.env`:
```
MCP_TOKEN=...
WATCH_TOKEN=...
BRIDGE_URL=https://mi-stridewire.vercel.app
```

## Comprobar

```bash
set -a; . bridge/.secrets.env; set +a
curl -s "$BRIDGE_URL/api/reloj" -H "authorization: Bearer $WATCH_TOKEN"
# {"ok":false,"ents":[]}   ← correcto: todavía no hay datos
curl -s -o /dev/null -w '%{http_code}\n' "$BRIDGE_URL/api/reloj"
# 401                      ← correcto: sin token no entra nadie
```

Las pruebas locales (no tocan tu Vercel):
```bash
cd bridge && npm test
```

## Notas

- **¿Por qué Blob y no una base de datos?** Es lo único que el plan gratis de Vercel trae sin registrarse en otro servicio, y para un resumen diario sobra. Si prefieres Redis (Upstash) o Postgres, solo cambia [`lib/store.js`](../../bridge/lib/store.js).
- **¿Otra plataforma?** El código usa funciones `GET`/`POST` estándar (Web `Request`/`Response`). Se adapta fácil a Cloudflare Workers, Deno Deploy o Netlify cambiando el almacenamiento.
