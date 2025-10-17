@echo off
echo Starting PDF to Audio Converter...

REM Check if virtual environment exists
if not exist ".venv" (
    echo Virtual environment not found. Please run setup.bat first.
    pause
    exit /b 1
)

REM Activate virtual environment
echo Activating virtual environment...
call .venv\Scripts\activate.bat

REM Install additional web dependencies
echo Installing web application dependencies...
pip install Flask Flask-CORS PyMuPDF pdfplumber opencv-python pytesseract Pillow pdf2image pandas

REM Start the application
echo Starting web application...
echo.
echo ========================================
echo   LOCAL ACCESS: http://localhost:5000
echo ========================================
echo   For INTERNET ACCESS (friend in India):
echo   Run: deploy_ngrok.bat
echo ========================================
echo.
echo Press Ctrl+C to stop the server
echo.

python app.py

pause
