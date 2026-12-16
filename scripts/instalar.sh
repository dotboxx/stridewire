#!/usr/bin/env bash
# Instala todo lo tuyo en un solo paso:
#   1. Genera tus tokens secretos (puente/.secretos.env, nunca se sube a GitHub)
#   2. Crea tu proyecto en Vercel con un almacén Blob privado y lo despliega
#   3. Deja lista la URL del conector para Claude/ChatGPT (puente/.conector.txt)
#   4. Prepara la app del reloj: ID propio y clave de desarrollador
#
# Uso:  ./scripts/instalar.sh [nombre-del-proyecto-en-vercel]
# Requisitos: Node 20+, openssl, python3 y una cuenta de Vercel (gratis). Ver docs/02-vercel.md.
set -euo pipefail
cd "$(dirname "$0")/.."
RAIZ="$(pwd)"
PUENTE="$RAIZ/puente"
SECRETOS="$PUENTE/.secretos.env"

paso() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
falla() { printf '\033[1;31mError:\033[0m %s\n' "$*" >&2; exit 1; }

for c in node npm openssl python3; do command -v "$c" >/dev/null || falla "falta '$c'. Instálalo y vuelve a correr el script."; done
VERCEL="vercel"; command -v vercel >/dev/null || VERCEL="npx --yes vercel@latest"

NOMBRE="${1:-}"
if [ -z "$NOMBRE" ]; then
  read -r -p "Nombre del proyecto en Vercel [reloj-ia-puente]: " NOMBRE
  NOMBRE="${NOMBRE:-reloj-ia-puente}"
fi

paso "1/4 Tokens secretos"
umask 077
if [ ! -f "$SECRETOS" ]; then
  {
    echo "MCP_TOKEN=$(openssl rand -hex 24)"
    echo "WATCH_TOKEN=$(openssl rand -hex 24)"
  } > "$SECRETOS"
  echo "Creados en puente/.secretos.env"
else
  echo "Ya existían en puente/.secretos.env; los reutilizo."
fi
set -a; . "$SECRETOS"; set +a

paso "2/4 Proyecto en Vercel"
cd "$PUENTE"
npm install --silent
$VERCEL whoami >/dev/null 2>&1 || $VERCEL login
$VERCEL link --yes --project "$NOMBRE"

if ! $VERCEL env ls production 2>/dev/null | grep -q BLOB_READ_WRITE_TOKEN; then
  echo "Creando almacén Blob privado…"
  $VERCEL blob create-store "$NOMBRE" --access private --environment production --yes
fi
for VAR in MCP_TOKEN WATCH_TOKEN; do
  if ! $VERCEL env ls production 2>/dev/null | grep -q "^ *$VAR "; then
    printf '%s' "${!VAR}" | $VERCEL env add "$VAR" production --sensitive >/dev/null
    echo "Variable $VAR guardada en Vercel (cifrada)."
  fi
done

echo "Desplegando…"
SALIDA="$($VERCEL deploy --prod --yes 2>&1)" || { echo "$SALIDA"; falla "el despliegue falló."; }
URL="$(echo "$SALIDA" | grep -oE 'Aliased +https://[^ ]+' | awk '{print $2}' | head -1)"
[ -n "$URL" ] || URL="https://$NOMBRE.vercel.app"
grep -q '^URL_PUENTE=' "$SECRETOS" && sed -i.bak "s#^URL_PUENTE=.*#URL_PUENTE=$URL#" "$SECRETOS" && rm -f "$SECRETOS.bak" || echo "URL_PUENTE=$URL" >> "$SECRETOS"

paso "3/4 Prueba del puente"
CODIGO="$(curl -s -o /dev/null -w '%{http_code}' "$URL/api/reloj" -H "authorization: Bearer $WATCH_TOKEN")"
[ "$CODIGO" = "200" ] && echo "El puente responde en $URL" || echo "Aviso: $URL/api/reloj respondió $CODIGO. Revisa docs/09-problemas.md."
{
  echo "Nombre del conector: Puente Reloj"
  echo "URL del conector:    $URL/mcp/$MCP_TOKEN"
} > "$PUENTE/.conector.txt"
chmod 600 "$PUENTE/.conector.txt"

paso "4/4 App del reloj"
cd "$RAIZ/reloj"
if grep -q REEMPLAZAR_APP_ID manifest.xml; then
  ID="$(python3 -c 'import uuid; print(uuid.uuid4().hex)')"
  sed -i.bak "s/REEMPLAZAR_APP_ID/$ID/" manifest.xml && rm -f manifest.xml.bak
  echo "ID de la app: $ID"
fi
KEY="${CIQ_KEY:-$HOME/.ciq/developer_key.der}"
if [ ! -f "$KEY" ]; then
  mkdir -p "$(dirname "$KEY")"; chmod 700 "$(dirname "$KEY")"
  openssl genrsa -out "${KEY%.der}.pem" 4096 2>/dev/null
  openssl pkcs8 -topk8 -inform PEM -outform DER -in "${KEY%.der}.pem" -out "$KEY" -nocrypt
  echo "Clave de desarrollador creada en $KEY (guárdala: la necesitas para actualizar la app)."
fi

cat <<FIN

Listo. Lo que sigue:
  1. Agrega el conector en Claude (o ChatGPT) con los datos de puente/.conector.txt
     → docs/04-claude.md  ·  docs/05-chatgpt.md
  2. Compila la app del reloj:   ./reloj/build.sh paquete
     → docs/03-reloj-garmin.md
  3. Edita app-claude/config.js, corre "node app-claude/build.mjs" y publica vida-fit.html en Claude
     → docs/04-claude.md
FIN
