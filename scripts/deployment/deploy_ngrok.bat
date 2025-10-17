@echo off
title PDF to Audio - Internet Deployment
color 0A
echo.
echo ========================================
echo   PDF to Audio Converter
echo   Internet Deployment with Ngrok
echo ========================================
echo.

REM Check if virtual environment exists
if not exist ".venv" (
    echo [ERROR] Virtual environment not found. Please run setup.bat first.
    pause
    exit /b 1
)

REM Check if ngrok exists
if not exist "ngrok.exe" (
    echo [ERROR] ngrok.exe not found in project folder.
    echo Please download ngrok from https://ngrok.com/download
    pause
    exit /b 1
)

REM Configure ngrok authtoken from .env file if available
if exist ".env" (
    echo [INFO] Configuring ngrok authtoken from .env file...
    for /f "tokens=2 delims==" %%a in ('findstr "NGROK_AUTHTOKEN=" .env') do (
        if not "%%a"=="" (
            echo [INFO] Setting ngrok authtoken...
            ngrok.exe config add-authtoken %%a >nul 2>&1
            if errorlevel 1 (
                echo [WARNING] Failed to set ngrok authtoken
            ) else (
                echo [SUCCESS] Ngrok authtoken configured successfully
            )
        )
    )
) else (
    echo [WARNING] No .env file found. Ngrok may not be authenticated.
)

echo [INFO] Starting Flask application...
echo.

REM Start Flask app in background
start /B cmd /c "cd /d %~dp0 && .\.venv\Scripts\activate.bat && python app.py"

REM Wait for Flask to start
echo [INFO] Waiting for Flask server to start...
timeout /t 8 /nobreak >nul

echo [INFO] Starting ngrok tunnel...
echo.
echo ========================================
echo   🌍 Your app will be accessible worldwide!
echo   Share the HTTPS URL with your friend in India
echo ========================================
echo.

REM Start ngrok
ngrok.exe http 5000

echo.
echo [INFO] Ngrok tunnel closed.
echo [INFO] Shutting down Flask application...

REM Kill any remaining python processes (Flask app)
taskkill /f /im python.exe >nul 2>&1

echo [INFO] All services stopped.
pause
