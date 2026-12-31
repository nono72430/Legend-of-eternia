@echo off
chcp 65001 >nul
cd /d "%~dp0"
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js n'est pas installe. Telechargez la version LTS sur https://nodejs.org puis relancez ce fichier.
  pause
  exit /b
)
echo Le jeu demarre... Il s'ouvre dans votre navigateur. Fermez cette fenetre pour arreter le jeu.
start "" http://localhost:3000
node server/index.js
pause
