#!/usr/bin/env bash
# Compila la app del reloj.
#   ./build.sh                 -> .prg para el simulador (DEVICE, por defecto fr170)
#   ./build.sh paquete         -> .iq para subir como beta a la Connect IQ Store
#                                 (PRODUCTS, por defecto "fr170 fr170m"; ver docs/03-reloj-garmin.md)
# La URL del puente y el token del reloj salen de ../puente/.secretos.env (lo crea scripts/instalar.sh).
# Se guardan como valores por defecto dentro del paquete: no subas el .iq a una tienda pública.
set -euo pipefail
cd "$(dirname "$0")"

if grep -q REEMPLAZAR_APP_ID manifest.xml; then
  echo "Falta el ID de la app: corre primero scripts/instalar.sh (o pon un UUID sin guiones en manifest.xml)." >&2
  exit 1
fi
SECRETOS=../puente/.secretos.env
[ -f "$SECRETOS" ] || { echo "No existe $SECRETOS: corre primero scripts/instalar.sh" >&2; exit 1; }
set -a; . "$SECRETOS"; set +a
: "${URL_PUENTE:?Falta URL_PUENTE en $SECRETOS}" "${WATCH_TOKEN:?Falta WATCH_TOKEN en $SECRETOS}"

DEVICE="${DEVICE:-fr170}"
KEY="${CIQ_KEY:-$HOME/.ciq/developer_key.der}"
[ -f "$KEY" ] || { echo "No encuentro la clave de desarrollador en $KEY (la crea scripts/instalar.sh)." >&2; exit 1; }
SDK="$(cat "$HOME/.Garmin/ConnectIQ/current-sdk.cfg" 2>/dev/null || true)"
[ -n "$SDK" ] || SDK="$(ls -d "$HOME"/.Garmin/ConnectIQ/Sdks/* 2>/dev/null | sort | tail -1)"
[ -x "$SDK/bin/monkeyc" ] || { echo "No encuentro el SDK de Connect IQ. Instálalo con el SDK Manager (docs/03-reloj-garmin.md)." >&2; exit 1; }

mkdir -p resources/settings
cat > resources/settings/properties.xml <<XML
<properties>
    <property id="url" type="string">${URL_PUENTE}</property>
    <property id="token" type="string">${WATCH_TOKEN}</property>
</properties>
XML

if [ "${1:-}" = "paquete" ]; then PRODUCTS="${PRODUCTS:-fr170 fr170m}"; else PRODUCTS="$DEVICE"; fi
sed "s#<!--PRODUCTOS-->#$(for p in $PRODUCTS; do printf '<iq:product id=\"%s\"/>' "$p"; done)#" manifest.xml > .manifest.build.xml
sed 's#manifest.xml#.manifest.build.xml#' monkey.jungle > .build.jungle

mkdir -p bin
if [ "${1:-}" = "paquete" ]; then
  "$SDK/bin/monkeyc" -e -r -f .build.jungle -o bin/VidaFit.iq -y "$KEY" -w
  echo "Listo: reloj/bin/VidaFit.iq"
else
  "$SDK/bin/monkeyc" -d "$DEVICE" -f .build.jungle -o bin/VidaFit.prg -y "$KEY" -w
  echo "Listo: reloj/bin/VidaFit.prg ($DEVICE). Pruébalo con: monkeydo bin/VidaFit.prg $DEVICE"
fi
