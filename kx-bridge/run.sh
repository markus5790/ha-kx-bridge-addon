#!/bin/sh
set -e

CONFIG_PATH="/data/options.json"
BRANCH=$(jq --raw-output '.branch // "master"' "$CONFIG_PATH")
[ -z "$BRANCH" ] && BRANCH="master"

PRINTER_IP=$(jq --raw-output '.printer_ip // ""' "$CONFIG_PATH")
[ -z "$PRINTER_IP" ] && PRINTER_IP="192.168.5.154"

cd /app

# Branch sicher aus Gitea laden (funktioniert auch bei --depth 1 Shallow-Clones)
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")
if [ -n "$BRANCH" ] && [ "$CURRENT_BRANCH" != "$BRANCH" ]; then
    if git ls-remote --exit-code --heads origin "$BRANCH" >/dev/null 2>&1; then
        echo "Wechsle auf Branch: $BRANCH"
        git fetch --depth 1 origin "refs/heads/${BRANCH}:refs/remotes/origin/${BRANCH}"
        git checkout -f -B "$BRANCH" "origin/${BRANCH}"
        pip install --no-cache-dir --root-user-action=ignore --disable-pip-version-check -r requirements.txt
    else
        echo "WARNUNG: Branch '$BRANCH' existiert im Gitea-Repo nicht. Verwende vorhandenen Stand ($CURRENT_BRANCH)."
    fi
fi

# Persistente config.ini abrufen und sichern, falls leer oder nicht vorhanden
if [ ! -s /data/config.ini ]; then
    if [ -n "$PRINTER_IP" ]; then
        echo "Rufe Anmeldedaten von Drucker $PRINTER_IP ab..."
        python fetch_credentials.py --ip "$PRINTER_IP" --write-config
        if [ -f /config/config.ini ] && [ ! -L /config/config.ini ]; then
            cp /config/config.ini /data/config.ini
        elif [ -f config.ini ] && [ ! -L config.ini ]; then
            cp config.ini /data/config.ini
        fi
    else
        echo "WARNUNG: Keine config.ini gefunden und keine printer_ip in den Add-on Optionen gesetzt!"
        touch /data/config.ini
    fi
fi

# Beide möglichen Pfade auf die persistente Datei verlinken
mkdir -p /config
rm -f /app/config.ini /config/config.ini
ln -s /data/config.ini /app/config.ini
ln -s /data/config.ini /config/config.ini

echo "Verwende config.ini unter /data/config.ini (Größe: $(wc -c < /data/config.ini) Bytes)"
echo "Starte KX-Bridge auf Port 7125..."
exec python kobrax_moonraker_bridge.py
