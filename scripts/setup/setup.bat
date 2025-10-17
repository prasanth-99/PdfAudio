@echo off
REM Windows batch script to set up the entire PDF Text-to-Voice environment

echo Setting up PDF Text-to-Voice environment...

REM Check if Python is installed
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Python is not installed or not in PATH
    echo Please install Python 3.8+ from https://python.org
    pause
    exit /b 1
)

echo Python found, checking version...
python -c "import sys; exit(0 if sys.version_info >= (3,8) else 1)"
if %errorlevel% neq 0 (
    echo ERROR: Python 3.8+ is required
    pause
    exit /b 1
)

echo Creating virtual environment...
if exist .venv (
    echo Virtual environment already exists, removing old one...
    rmdir /s /q .venv
)
python -m venv .venv

echo Activating virtual environment...
call .venv\Scripts\activate.bat

echo Upgrading pip...
python -m pip install --upgrade pip

echo Installing dependencies from requirements.txt...
pip install -r requirements.txt

echo Testing TTS installation...
tts --text "Setup complete!" --model_name "tts_models/en/ljspeech/glow-tts" --out_path setup_test.wav

echo.
echo ========================================
echo Setup completed successfully!
echo ========================================
echo.
echo To activate the environment in the future, run:
echo   .venv\Scripts\activate.bat
echo.
echo To test TTS, run:
echo   tts --text "Hello World" --model_name "tts_models/en/ljspeech/glow-tts" --out_path test.wav
echo.
pause