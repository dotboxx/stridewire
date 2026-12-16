#!/usr/bin/env bash
# Sets up everything of yours in one step:
#   1. Generates your secret tokens (bridge/.secrets.env, never committed)
#   2. Creates your Vercel project with a private Blob store and deploys it
#   3. Writes the connector URL for Claude/ChatGPT (bridge/.connector.txt)
#   4. Prepares the watch app: its own app ID and your developer key
#
# Usage:  ./scripts/setup.sh [vercel-project-name]
# Needs: Node 20+, openssl, python3 and a (free) Vercel account. See docs/02-vercel.md.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$(pwd)"
BRIDGE="$ROOT/bridge"
SECRETS="$BRIDGE/.secrets.env"

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
fail() { printf '\033[1;31mError:\033[0m %s\n' "$*" >&2; exit 1; }

for c in node npm openssl python3; do command -v "$c" >/dev/null || fail "'$c' is missing. Install it and run this script again."; done
VERCEL="vercel"; command -v vercel >/dev/null || VERCEL="npx --yes vercel@latest"

NAME="${1:-}"
if [ -z "$NAME" ]; then
  read -r -p "Vercel project name [stridewire-bridge]: " NAME
  NAME="${NAME:-stridewire-bridge}"
fi

step "1/4 Secret tokens"
umask 077
if [ ! -f "$SECRETS" ]; then
  {
    echo "MCP_TOKEN=$(openssl rand -hex 24)"
    echo "WATCH_TOKEN=$(openssl rand -hex 24)"
  } > "$SECRETS"
  echo "Created in bridge/.secrets.env"
else
  echo "bridge/.secrets.env already exists; reusing it."
fi
set -a; . "$SECRETS"; set +a

step "2/4 Vercel project"
cd "$BRIDGE"
npm install --silent
$VERCEL whoami >/dev/null 2>&1 || $VERCEL login
$VERCEL link --yes --project "$NAME"

if ! $VERCEL env ls production 2>/dev/null | grep -q BLOB_READ_WRITE_TOKEN; then
  echo "Creating a private Blob store…"
  $VERCEL blob create-store "$NAME" --access private --environment production --yes
fi
for VAR in MCP_TOKEN WATCH_TOKEN; do
  if ! $VERCEL env ls production 2>/dev/null | grep -q "^ *$VAR "; then
    printf '%s' "${!VAR}" | $VERCEL env add "$VAR" production --sensitive >/dev/null
    echo "$VAR saved in Vercel (encrypted)."
  fi
done

echo "Deploying…"
OUT="$($VERCEL deploy --prod --yes 2>&1)" || { echo "$OUT"; fail "deployment failed."; }
URL="$(echo "$OUT" | grep -oE 'Aliased +https://[^ ]+' | awk '{print $2}' | head -1)"
[ -n "$URL" ] || URL="https://$NAME.vercel.app"
grep -q '^BRIDGE_URL=' "$SECRETS" && sed -i.bak "s#^BRIDGE_URL=.*#BRIDGE_URL=$URL#" "$SECRETS" && rm -f "$SECRETS.bak" || echo "BRIDGE_URL=$URL" >> "$SECRETS"

step "3/4 Bridge check"
CODE="$(curl -s -o /dev/null -w '%{http_code}' "$URL/api/reloj" -H "authorization: Bearer $WATCH_TOKEN")"
[ "$CODE" = "200" ] && echo "The bridge answers at $URL" || echo "Warning: $URL/api/reloj returned $CODE. See docs/09-troubleshooting.md."
{
  echo "Connector name: Stridewire"
  echo "Connector URL:  $URL/mcp/$MCP_TOKEN"
} > "$BRIDGE/.connector.txt"
chmod 600 "$BRIDGE/.connector.txt"

step "4/4 Watch app"
cd "$ROOT/watch"
if grep -q REPLACE_APP_ID manifest.xml; then
  ID="$(python3 -c 'import uuid; print(uuid.uuid4().hex)')"
  sed -i.bak "s/REPLACE_APP_ID/$ID/" manifest.xml && rm -f manifest.xml.bak
  echo "App ID: $ID"
fi
KEY="${CIQ_KEY:-$HOME/.ciq/developer_key.der}"
if [ ! -f "$KEY" ]; then
  mkdir -p "$(dirname "$KEY")"; chmod 700 "$(dirname "$KEY")"
  openssl genrsa -out "${KEY%.der}.pem" 4096 2>/dev/null
  openssl pkcs8 -topk8 -inform PEM -outform DER -in "${KEY%.der}.pem" -out "$KEY" -nocrypt
  echo "Developer key created at $KEY (keep it: you need it to update the app)."
fi

cat <<END

Done. Next:
  1. Add the connector in Claude (or ChatGPT) with the details in bridge/.connector.txt
     → docs/04-claude.md  ·  docs/05-chatgpt.md
  2. Build the watch app:   ./watch/build.sh package
     → docs/03-garmin-watch.md
  3. Edit claude-app/config.js, run "node claude-app/build.mjs" and publish vida-fit.html in Claude
     → docs/04-claude.md
END
