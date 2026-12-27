#!/bin/sh
set -e

echo "[INFO] Starte KX-Bridge Add-on..."

CONFIG_PATH="/data/options.json"
PRINTER_IP=$(jq --raw-output '.printer_ip // ""' "$CONFIG_PATH")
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
    echo "[WARN] Konnte kein Release über die Gitea-API ermitteln. Verwende vorhandenen Stand ($CURRENT_REF)."
fi

# 2. Persistenten Datenordner /data/app vorbereiten
mkdir -p /data/app /config
cd /data/app

# Falls Zertifikate im Container-Image existieren, kopieren
if [ -d /app/certs ]; then
    cp -rn /app/certs/* /data/app/ 2>/dev/null || true
fi

# 3. Vorhandene config.ini aus /config oder /app übernehmen, sonst neu abrufen
if [ ! -s /data/app/config.ini ]; then
    if [ -s /config/config.ini ]; then
        cp /config/config.ini /data/app/config.ini
    elif [ -s /app/config.ini ]; then
        cp /app/config.ini /data/app/config.ini
    elif [ -n "$PRINTER_IP" ]; then
        echo "[INFO] Rufe Anmeldedaten von Drucker $PRINTER_IP ab..."
        python3 /app/fetch_credentials.py --ip "$PRINTER_IP" --write-config || true
        if [ -s /config/config.ini ]; then
            cp /config/config.ini /data/app/config.ini
        elif [ -s /data/app/config.ini ]; then
            :
        elif [ -s /app/config.ini ]; then
            cp /app/config.ini /data/app/config.ini
        fi
    fi
fi

# Falls eine vorhandene config.ini keinen Host enthält, neu abrufen
if [ -s /data/app/config.ini ] && ! grep -q "192\.168\." /data/app/config.ini && [ -n "$PRINTER_IP" ]; then
    echo "[WARN] Keine Drucker-IP in config.ini gefunden – rufe Credentials für $PRINTER_IP erneut ab..."
    python3 /app/fetch_credentials.py --ip "$PRINTER_IP" --write-config || true
    if [ -s /config/config.ini ]; then
        cp /config/config.ini /data/app/config.ini
    fi
fi

# config.ini in die bekannten Zielordner spiegeln (ohne Symlink-Konflikte)
if [ -s /data/app/config.ini ]; then
    cp /data/app/config.ini /app/config.ini
    cp /data/app/config.ini /config/config.ini
    echo "[INFO] config.ini synchronisiert ($(wc -c < /data/app/config.ini) Bytes)."
else
    echo "[WARN] Keine gültige config.ini vorhanden."
fi

# IP des Docker-Hosts ermitteln, damit OrcaSlicer die richtige Adresse anzeigt
export BRIDGE_HOST_IP=$(ip route show default | awk '/default/ {print $3}' 2>/dev/null || true)

# 4. Endlosschleife im Arbeitsverzeichnis /data/app
while true; do
    echo "[INFO] Starte KX-Bridge aus /data/app (Release: ${LATEST_TAG:-$CURRENT_REF})..."
    python3 /app/kobrax_moonraker_bridge.py

    echo "[INFO] KX-Bridge wurde beendet/neugestartet. Warte 2 Sekunden vor Neustart..."
    sleep 2
done
