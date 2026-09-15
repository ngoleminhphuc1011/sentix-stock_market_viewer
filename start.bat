@echo off
echo ===================================================
echo   Starting SENTIX Backend API Server (Port 8000)...
echo ===================================================
start /b node backend/server.js
timeout /t 2 >nul
echo ===================================================
echo   Launching SENTIX Flutter Web App...
echo ===================================================
flutter run -d chrome

