#!/bin/sh
set -e

echo "[INFO] Starte KX-Bridge Add-on..."

CONFIG_PATH="/data/options.json"
PRINTER_IP=$(jq --raw-output '.printer_ip // ""' "$CONFIG_PATH" 2>/dev/null || echo "")
[ -z "$PRINTER_IP" ] && PRINTER_IP="192.168.5.154"

REPO_API="https://gitea.it-drui.de/api/v1/repos/viewit/KX-Bridge-Release/releases/latest"
cd /app

# 1. Neuesten Release-Tag (z. B. v1.0.0-rc2) ermitteln und auschecken
LATEST_TAG=$(curl -fsSL "$REPO_API" | jq -r '.tag_name // empty' 2>/dev/null || true)
CURRENT_REF=$(git describe --tags --exact-match 2>/dev/null || git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")

if [ -n "$LATEST_TAG" ] && [ "$CURRENT_REF" != "$LATEST_TAG" ]; then
    echo "[INFO] Lade Release-Tag: $LATEST_TAG"
    git fetch --depth 1 origin "refs/tags/${LATEST_TAG}:refs/tags/${LATEST_TAG}"
    git checkout -f "tags/${LATEST_TAG}"
    pip install --no-cache-dir -r requirements.txt
elif [ -n "$LATEST_TAG" ]; then
    echo "[INFO] Aktueller Stand ist bereits Release $LATEST_TAG."
else
    echo "[WARN] Kein Release über Gitea-API ermittelt, nutze Stand: $CURRENT_REF"
fi

# 2. Arbeitsordner und Config-Pfade vorbereiten
mkdir -p /data/app /config /app/config
cd /data/app

if [ -d /app/certs ]; then
    cp -rn /app/certs/* /data/app/ 2>/dev/null || true
fi

# 3. Credentials abrufen, falls noch keine gültige config.ini mit Drucker-IP vorliegt
if [ ! -s /data/app/config.ini ] || ! grep -q "$PRINTER_IP" /data/app/config.ini; then
    echo "[INFO] Rufe Anmeldedaten von Drucker $PRINTER_IP ab..."
    python3 /app/fetch_credentials.py --ip "$PRINTER_IP" --write-config || true
    for src in /config/config.ini /app/config.ini /app/config/config.ini /data/app/config.ini; do
        if [ -s "$src" ] && grep -q "$PRINTER_IP" "$src"; then
            cp "$src" /data/app/config.ini
            break
        fi
    done
fi

# 4. config.ini in alle erwarteten Zielpfade kopieren
if [ -s /data/app/config.ini ]; then
    cp /data/app/config.ini /config/config.ini
    cp /data/app/config.ini /app/config.ini
    cp /data/app/config.ini /app/config/config.ini
    echo "[INFO] config.ini gespiegelt ($(wc -c < /data/app/config.ini) Bytes)."
fi

BRIDGE_HOST_IP=$(jq --raw-output '.bridge_host_ip // ""' "$CONFIG_PATH" 2>/dev/null || echo "")
if [ -n "$BRIDGE_HOST_IP" ]; then
    export BRIDGE_HOST_IP
    echo "[INFO] Bridge-Host-Adresse: $BRIDGE_HOST_IP"
fi

# 5. Startschleife
while true; do
    echo "[INFO] Starte KX-Bridge aus /data/app (Release: ${LATEST_TAG:-$CURRENT_REF})..."
    python3 /app/kobrax_moonraker_bridge.py
    echo "[INFO] KX-Bridge beendet. Neustart in 2 Sekunden..."
    sleep 2
done
