#!/bin/sh
set -e

CONFIG_PATH="/data/options.json"
BRANCH=$(jq --raw-output '.branch // "master"' "$CONFIG_PATH")
PRINTER_IP=$(jq --raw-output '.printer_ip // ""' "$CONFIG_PATH")

cd /app

# Falls ein anderer Branch gewählt wurde, kurz umschalten
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")
if [ -n "$BRANCH" ] && [ "$CURRENT_BRANCH" != "$BRANCH" ]; then
    if git ls-remote --exit-code --heads origin "$BRANCH" >/dev/null 2>&1; then
        echo "Wechsle auf Branch: $BRANCH"
        git fetch --depth 1 origin "refs/heads/${BRANCH}:refs/remotes/origin/${BRANCH}"
        git checkout -f -B "$BRANCH" "origin/${BRANCH}"
        pip install --no-cache-dir -r requirements.txt
    else
        echo "WARNUNG: Branch '$BRANCH' existiert im Gitea-Repo nicht. Verwende vorhandenen Stand ($CURRENT_BRANCH)."
    fi
fi

# Persistente config.ini verknüpfen, damit Updates sie nicht überschreiben
if [ ! -f /data/config.ini ]; then
    if [ -n "$PRINTER_IP" ]; then
        echo "Rufe Anmeldedaten von Drucker $PRINTER_IP ab..."
        python fetch_credentials.py --ip "$PRINTER_IP" --write-config
        mv config.ini /data/config.ini
    else
        echo "WARNUNG: Keine config.ini gefunden und keine printer_ip in den Add-on Optionen gesetzt!"
        touch /data/config.ini
    fi
fi

ln -sf /data/config.ini /app/config.ini

echo "Starte KX-Bridge auf Port 7125..."
exec python kobrax_moonraker_bridge.py
