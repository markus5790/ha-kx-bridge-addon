#!/bin/sh

echo "[INFO] Starte KX-Bridge Add-on..."

# Persistenten Datenordner sicherstellen
mkdir -p /data/app
cd /data/app

# Falls Zertifikate im Container-Image existieren, kopieren
if [ -d /app/certs ]; then
    cp -rn /app/certs/* /data/app/ 2>/dev/null || true
fi

# IP des Docker-Hosts ermitteln, damit OrcaSlicer die richtige Adresse anzeigt
export BRIDGE_HOST_IP=$(ip route show default | awk '/default/ {print $3}' 2>/dev/null)

# Endlosschleife: Falls die Bridge wegen Konfigurationsänderungen oder Neustart-Befehl beendet wird,
# startet sie innerhalb des Containers direkt neu, ohne dass das Add-on abstürzt.
while true; do
    if command -v kx-bridge >/dev/null 2>&1; then
        echo "[INFO] Starte 'kx-bridge'..."
        kx-bridge
    elif [ -f /app/kobrax_moonraker_bridge.py ]; then
        echo "[INFO] Starte 'kobrax_moonraker_bridge.py'..."
        python3 /app/kobrax_moonraker_bridge.py
    elif [ -f /app/kx-bridge ]; then
        echo "[INFO] Starte /app/kx-bridge..."
        /app/kx-bridge
    elif [ -f /app/main.py ]; then
        echo "[INFO] Starte main.py..."
        python3 /app/main.py
    else
        echo "[INFO] Starte Python-Modul..."
        python3 -m kobrax_moonraker_bridge
    fi

    echo "[INFO] KX-Bridge wurde beendet/neugestartet. Warte 2 Sekunden vor Neustart..."
    sleep 2
done
