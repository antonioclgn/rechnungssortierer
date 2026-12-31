#!/usr/bin/env bash
# Holt neuen Code von GitHub. Läuft auf dem Pi vor jedem Durchgang.
# .env, meine_situation.md und .venv stehen in .gitignore und bleiben unberührt.
set -euo pipefail
cd "$(dirname "$0")"

vorher="$(git rev-parse HEAD)"
git fetch --quiet origin main
git reset --hard --quiet origin/main
nachher="$(git rev-parse HEAD)"

if [ "$vorher" = "$nachher" ]; then
    exit 0
fi

# Startet der neue Stand nicht, lieber beim alten bleiben.
if .venv/bin/pip install --quiet -r requirements.txt && .venv/bin/python rechnungssortierer.py --help > /dev/null; then
    echo "Update $vorher -> $nachher"
else
    echo "Update $nachher ist fehlerhaft, bleibe bei $vorher" >&2
    git reset --hard --quiet "$vorher"
    .venv/bin/pip install --quiet -r requirements.txt
fi
