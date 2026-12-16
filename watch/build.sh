#!/usr/bin/env bash
# Builds the watch app.
#   ./build.sh            -> .prg for the simulator (DEVICE, default fr170)
#   ./build.sh package    -> .iq to upload as a beta to the Connect IQ Store
#                            (PRODUCTS, default "fr170 fr170m"; see docs/03-garmin-watch.md)
# The bridge URL and watch token come from ../bridge/.secrets.env (created by scripts/setup.sh).
# They are baked in as default settings: never upload this .iq as a public app.
set -euo pipefail
cd "$(dirname "$0")"

if grep -q REPLACE_APP_ID manifest.xml; then
  echo "No app ID yet: run scripts/setup.sh first (or put a UUID without dashes in manifest.xml)." >&2
  exit 1
fi
SECRETS=../bridge/.secrets.env
[ -f "$SECRETS" ] || { echo "$SECRETS not found: run scripts/setup.sh first." >&2; exit 1; }
set -a; . "$SECRETS"; set +a
: "${BRIDGE_URL:?BRIDGE_URL missing in $SECRETS}" "${WATCH_TOKEN:?WATCH_TOKEN missing in $SECRETS}"

DEVICE="${DEVICE:-fr170}"
KEY="${CIQ_KEY:-$HOME/.ciq/developer_key.der}"
[ -f "$KEY" ] || { echo "Developer key not found at $KEY (scripts/setup.sh creates it)." >&2; exit 1; }
SDK="$(cat "$HOME/.Garmin/ConnectIQ/current-sdk.cfg" 2>/dev/null || true)"
[ -n "$SDK" ] || SDK="$(ls -d "$HOME"/.Garmin/ConnectIQ/Sdks/* 2>/dev/null | sort | tail -1)"
[ -x "$SDK/bin/monkeyc" ] || { echo "Connect IQ SDK not found. Install it with the SDK Manager (docs/03-garmin-watch.md)." >&2; exit 1; }

mkdir -p resources/settings
cat > resources/settings/properties.xml <<XML
<properties>
    <property id="url" type="string">${BRIDGE_URL}</property>
    <property id="token" type="string">${WATCH_TOKEN}</property>
</properties>
XML

if [ "${1:-}" = "package" ]; then PRODUCTS="${PRODUCTS:-fr170 fr170m}"; else PRODUCTS="$DEVICE"; fi
sed "s#<!--PRODUCTOS-->#$(for p in $PRODUCTS; do printf '<iq:product id=\"%s\"/>' "$p"; done)#" manifest.xml > .manifest.build.xml
sed 's#manifest.xml#.manifest.build.xml#' monkey.jungle > .build.jungle

mkdir -p bin
if [ "${1:-}" = "package" ]; then
  "$SDK/bin/monkeyc" -e -r -f .build.jungle -o bin/VidaFit.iq -y "$KEY" -w
  echo "Done: watch/bin/VidaFit.iq"
else
  "$SDK/bin/monkeyc" -d "$DEVICE" -f .build.jungle -o bin/VidaFit.prg -y "$KEY" -w
  echo "Done: watch/bin/VidaFit.prg ($DEVICE). Try it with: monkeydo bin/VidaFit.prg $DEVICE"
fi
