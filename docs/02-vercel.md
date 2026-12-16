# 2. Instalar el puente en Vercel

Tiempo: unos 5 minutos. Costo: **gratis** (plan Hobby de Vercel).

## Antes de empezar

- [Node.js 20 o superior](https://nodejs.org)
- `openssl` y `python3` (vienen en Linux y macOS; en Windows usa WSL)
- Una cuenta en [vercel.com](https://vercel.com) (puedes entrar con GitHub)

## Opción A: con el script (recomendado)

```bash
git clone https://github.com/<tu-usuario>/reloj-ia.git
cd reloj-ia
./scripts/instalar.sh mi-puente-reloj
```

El script:
1. Genera `MCP_TOKEN` y `WATCH_TOKEN` en `puente/.secretos.env` (permisos 600, ignorado por git).
2. Te pide iniciar sesión en Vercel si hace falta (se abre el navegador).
3. Crea el proyecto, un **almacén Blob privado** conectado a él y sube los tokens como variables cifradas.
4. Despliega y prueba que responda.
5. Escribe la URL del conector en `puente/.conector.txt`.
6. Prepara la app del reloj: un ID propio en `reloj/manifest.xml` y tu clave de desarrollador en `~/.ciq/developer_key.der`.

> **Guarda bien `~/.ciq/developer_key.der`.** Garmin firma tus actualizaciones con esa clave; si la pierdes, tendrás que crear la app de nuevo.

## Opción B: a mano

```bash
cd puente
npm install
npx vercel login
npx vercel link --yes --project mi-puente-reloj

# almacén privado (crea BLOB_READ_WRITE_TOKEN en el proyecto)
npx vercel blob create-store mi-puente-reloj --access private --environment production --yes

# tokens
openssl rand -hex 24   # cópialo como MCP_TOKEN
openssl rand -hex 24   # cópialo como WATCH_TOKEN
npx vercel env add MCP_TOKEN production --sensitive
npx vercel env add WATCH_TOKEN production --sensitive

npx vercel deploy --prod
```

Luego crea `puente/.secretos.env`:
```
MCP_TOKEN=...
WATCH_TOKEN=...
URL_PUENTE=https://mi-puente-reloj.vercel.app
```

## Comprobar

```bash
set -a; . puente/.secretos.env; set +a
curl -s "$URL_PUENTE/api/reloj" -H "authorization: Bearer $WATCH_TOKEN"
# {"ok":false,"ents":[]}   ← correcto: todavía no hay datos
curl -s -o /dev/null -w '%{http_code}\n' "$URL_PUENTE/api/reloj"
# 401                      ← correcto: sin token no entra nadie
```

Las pruebas locales (no tocan tu Vercel):
```bash
cd puente && npm test
```

## Notas

- **¿Por qué Blob y no una base de datos?** Es lo único que el plan gratis de Vercel trae sin registrarse en otro servicio, y para un resumen diario sobra. Si prefieres Redis (Upstash) o Postgres, solo cambia [`lib/store.js`](../puente/lib/store.js).
- **¿Otra plataforma?** El código usa funciones `GET`/`POST` estándar (Web `Request`/`Response`). Se adapta fácil a Cloudflare Workers, Deno Deploy o Netlify cambiando el almacenamiento.
