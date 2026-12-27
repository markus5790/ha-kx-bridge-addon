# KX-Bridge Home Assistant Add-on

Home Assistant OS Add-on für die KX-Bridge (Anycubic Kobra X) auf Basis von `https://gitea.it-drui.de/viewit/KX-Bridge-Release`.

- Baut aus dem Gitea-Repository und checkt beim Start den neuesten Release-Tag (z. B. `v1.0.0-rc2`) aus.
- Nutzt `host_network: true` und persistente Daten unter `/data/app`.
- Standard-Drucker-IP: `192.168.5.154` (über `printer_ip` anpassbar).
