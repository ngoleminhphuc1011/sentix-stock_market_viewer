@echo off
echo ===================================================
echo   Starting SENTIX Backend API Server (Port 8000)...
echo ===================================================
start "SENTIX Backend" cmd /k "node backend/server.js"
timeout /t 2 >nul

echo ===================================================
echo   Configuring Phone Connection (Port 8000)...
echo ===================================================

set ADB_CMD=adb
where adb >nul 2>nul
if %errorlevel% neq 0 (
    if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" (
        set "ADB_CMD=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
    )
)

"%ADB_CMD%" reverse tcp:8000 tcp:8000 >nul 2>nul
if %errorlevel% equ 0 (
    echo [OK] USB ADB Reverse Active: Phone 127.0.0.1:8000 -^> PC:8000
) else (
    echo [INFO] USB not detected. For Wi-Fi, PC LAN IP is: 10.222.68.233:8000
)

echo ===================================================
echo   Launching SENTIX Flutter App on Phone...
echo ===================================================
flutter run
