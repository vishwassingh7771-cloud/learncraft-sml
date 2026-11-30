@echo off
setlocal
title LearnCraft AI - Final Project Demo
set "HEALTH=http://localhost:5000/api/health"

echo LearnCraft AI demo
echo.
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js was not found, so the page will open in offline mode.
  echo Install it from https://nodejs.org to get AI-written lessons.
  goto open
)

curl -s -f -m 2 -o nul %HEALTH%
if not errorlevel 1 (
  echo The backend is already running.
  goto open
)

if not exist "%~dp0backend\node_modules" (
  echo Installing backend packages, first run only...
  pushd "%~dp0backend"
  call npm install
  popd
)

echo Starting the backend. Keep its window open during the demo.
start "LearnCraft AI Backend" /d "%~dp0backend" cmd /k node server.js

echo Waiting for the backend, this can take up to a minute...
set /a TRIES=0
:wait
curl -s -f -m 2 -o nul %HEALTH%
if not errorlevel 1 goto ready
set /a TRIES+=1
if %TRIES% geq 60 (
  echo The backend is slow to start. Opening the page anyway;
  echo it will connect by itself once the backend is up.
  goto open
)
ping -n 2 127.0.0.1 >nul
goto wait

:ready
echo The backend is ready.

:open
echo Opening the app...
start "" "%~dp0index.html"
echo.
echo Press any key to close this window. The backend window stays open.
pause >nul
