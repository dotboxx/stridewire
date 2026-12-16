# 2. Deploy the bridge on Vercel

**English** · [Español](es/02-vercel.md)

Time: about 5 minutes. Cost: **free** (Vercel Hobby plan).

## Before you start

- [Node.js 20 or later](https://nodejs.org)
- `openssl` and `python3` (included on Linux and macOS; on Windows use WSL)
- An account at [vercel.com](https://vercel.com) (you can sign in with GitHub)

## Option A: with the script (recommended)

```bash
git clone https://github.com/dotboxx/stridewire.git
cd stridewire
./scripts/setup.sh my-stridewire
```

The script:
1. Generates `MCP_TOKEN` and `WATCH_TOKEN` in `bridge/.secrets.env` (mode 600, ignored by git).
2. Asks you to log in to Vercel if needed (a browser opens).
3. Creates the project, a **private Blob store** connected to it, and uploads the tokens as encrypted variables.
4. Deploys and checks that it answers.
5. Writes the connector URL to `bridge/.connector.txt`.
6. Prepares the watch app: its own ID in `watch/manifest.xml` and your developer key at `~/.ciq/developer_key.der`.

> **Keep `~/.ciq/developer_key.der` safe.** Garmin signs your updates with it; if you lose it you'll have to create the app again.

## Option B: by hand

```bash
cd bridge
npm install
npx vercel login
npx vercel link --yes --project my-stridewire

# private store (adds BLOB_READ_WRITE_TOKEN to the project)
npx vercel blob create-store my-stridewire --access private --environment production --yes

# tokens
openssl rand -hex 24   # copy it as MCP_TOKEN
openssl rand -hex 24   # copy it as WATCH_TOKEN
npx vercel env add MCP_TOKEN production --sensitive
npx vercel env add WATCH_TOKEN production --sensitive

npx vercel deploy --prod
```

Then create `bridge/.secrets.env`:
```
MCP_TOKEN=...
WATCH_TOKEN=...
BRIDGE_URL=https://my-stridewire.vercel.app
```

## Check

```bash
set -a; . bridge/.secrets.env; set +a
curl -s "$BRIDGE_URL/api/reloj" -H "authorization: Bearer $WATCH_TOKEN"
# {"ok":false,"ents":[]}   ← correct: no data yet
curl -s -o /dev/null -w '%{http_code}\n' "$BRIDGE_URL/api/reloj"
# 401                      ← correct: no token, no access
```

Local tests (they don't touch your Vercel account):
```bash
cd bridge && npm test
```

## Notes

- **Why Blob and not a database?** It's the only storage the free Vercel plan includes without signing up for another service, and it's plenty for a daily summary. If you prefer Redis (Upstash) or Postgres, only [`lib/store.js`](../bridge/lib/store.js) changes.
- **Another platform?** The code uses standard `GET`/`POST` handlers (Web `Request`/`Response`). It ports easily to Cloudflare Workers, Deno Deploy or Netlify by swapping the storage.
