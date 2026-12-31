#!/bin/sh
cd "$(dirname "$0")"
if ! command -v node >/dev/null 2>&1; then
  echo "Node.js n'est pas installé. Installez la version LTS depuis https://nodejs.org puis relancez."
  exit 1
fi
echo "Le jeu démarre… ouvrez http://localhost:3000 (Ctrl+C pour arrêter)."
( sleep 2; (xdg-open http://localhost:3000 || open http://localhost:3000) >/dev/null 2>&1 ) &
node server/index.js
