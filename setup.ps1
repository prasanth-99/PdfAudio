# PowerShell setup script for PDF Text-to-Voice environment

Write-Host "Setting up PDF Text-to-Voice environment..." -ForegroundColor Green

# Check if Python is installed
try {
    $pythonVersion = python --version 2>&1
    Write-Host "Found: $pythonVersion" -ForegroundColor Yellow
} catch {
    Write-Host "ERROR: Python is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install Python 3.8+ from https://python.org" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Check Python version
$versionCheck = python -c "import sys; exit(0 if sys.version_info >= (3,8) else 1)"
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Python 3.8+ is required" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "Creating virtual environment..." -ForegroundColor Green

# Remove existing venv if it exists
if (Test-Path ".venv") {
    Write-Host "Virtual environment already exists, removing old one..." -ForegroundColor Yellow
    Remove-Item -Recurse -Force .venv
}

python -m venv .venv

Write-Host "Activating virtual environment..." -ForegroundColor Green
& ".\.venv\Scripts\Activate.ps1"

Write-Host "Upgrading pip..." -ForegroundColor Green
python -m pip install --upgrade pip

Write-Host "Installing dependencies from requirements.txt..." -ForegroundColor Green
pip install -r requirements.txt

Write-Host "Testing TTS installation..." -ForegroundColor Green
tts --text "Setup complete!" --model_name "tts_models/en/ljspeech/glow-tts" --out_path setup_test.wav

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "Setup completed successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "To activate the environment in the future, run:" -ForegroundColor Yellow
Write-Host "  & `".\.venv\Scripts\Activate.ps1`"" -ForegroundColor Cyan
Write-Host ""
Write-Host "To test TTS, run:" -ForegroundColor Yellow
Write-Host "  tts --text `"Hello World`" --model_name `"tts_models/en/ljspeech/glow-tts`" --out_path test.wav" -ForegroundColor Cyan
Write-Host ""
Read-Host "Press Enter to continue"