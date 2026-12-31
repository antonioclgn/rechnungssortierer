#!/usr/bin/env bash
# Einmal auf dem Pi ausführen, als normaler Benutzer: bash einrichten.sh
# Vorher .env und meine_situation.md ausfüllen.
set -euo pipefail
cd "$(dirname "$0")"

sudo apt-get install -y python3-venv
python3 -m venv .venv
.venv/bin/pip install --quiet -r requirements.txt

echo "Erster Durchgang, zum Testen der Zugangsdaten ..."
.venv/bin/python rechnungssortierer.py

for art in service timer; do
    sed -e "s|<benutzer>|$USER|g" -e "s|<ordner>|$PWD|g" "systemd/rechnungssortierer.$art" \
        | sudo tee "/etc/systemd/system/rechnungssortierer.$art" > /dev/null
done
sudo systemctl daemon-reload
sudo systemctl enable --now rechnungssortierer.timer

echo "Fertig. Ab jetzt schaut der Pi alle 10 Minuten nach neuen Rechnungen."
