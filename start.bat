@echo off
echo ===================================================
echo   Starting SENTIX Backend API Server (Port 8000)...
echo ===================================================
start "SENTIX Backend" cmd /k "node backend/server.js"
timeout /t 2 >nul

REM Attempt USB port forwarding if an Android phone is plugged in
set ADB_CMD=adb
where adb >nul 2>nul
if %errorlevel% neq 0 (
    if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" (
        set "ADB_CMD=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
    )
)
"%ADB_CMD%" reverse tcp:8000 tcp:8000 >nul 2>nul

echo ===================================================
echo   SENTIX Network Status:
echo   PC Localhost : http://localhost:8000
echo   Wi-Fi LAN IP : http://10.222.68.233:8000
echo ===================================================
echo   Launching SENTIX Flutter Web App...
echo ===================================================
flutter run -d chrome
