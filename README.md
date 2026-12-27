# KX-Bridge Home Assistant Add-on

Dieses Repository enthält das Home Assistant OS (HAOS) Add-on für die [KX-Bridge (Anycubic Kobra X)](https://gitea.it-drui.de/viewit/KX-Bridge-Release) inklusive automatischem Update-Check via GitHub Actions.

## Einrichtung

1. Ersetze in `repository.yaml` die Platzhalter (`DEIN-GITHUB-NAME`, `Dein Name`, `deine@email.de`) mit deinen Daten.
2. Lade alle Dateien (inklusive des Ordners `.github/workflows/`) in dein neues GitHub-Repository hoch.
3. Stelle sicher, dass unter **Settings → Actions → General → Workflow permissions** die Option **Read and write permissions** aktiviert ist, damit die Update-Action die `config.yaml` automatisch anpassen darf.
4. Füge dein GitHub-Repository in Home Assistant unter **Einstellungen → Add-ons → Add-on Store → ⋮ → Repositories** hinzu.
5. Installiere das Add-on **KX-Bridge**, trage in der Konfiguration deine `printer_ip` ein und starte es.
