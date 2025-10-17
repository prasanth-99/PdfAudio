# PDF to Audio Converter - Comprehensive Setup Script
param(
    [switch]$SkipVenv,
    [switch]$SkipNgrok,
    [switch]$Verbose
)

# Set error handling
$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   🎵 PDF to Audio Converter Setup" -ForegroundColor Yellow
Write-Host "   Automated Installation & Configuration" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Change to project root directory
$projectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location $projectRoot

# Function to write status messages
function Write-Status {
    param($Message, $Type = "Info")
    $color = switch ($Type) {
        "Success" { "Green" }
        "Warning" { "Yellow" }
        "Error" { "Red" }
        default { "Cyan" }
    }
    Write-Host "[$Type] $Message" -ForegroundColor $color
}

# Check Python installation
Write-Status "Checking Python installation..."
try {
    $pythonVersion = python --version 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Python not found"
    }
    Write-Status "Found Python: $pythonVersion" "Success"
} catch {
    Write-Status "Python is not installed or not in PATH" "Error"
    Write-Host "Please install Python 3.8+ from https://python.org" -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

# Check if we're in the right directory
if (-not (Test-Path "src\app.py")) {
    Write-Status "src\app.py not found. Please run this script from the project directory" "Error"
    Read-Host "Press Enter to exit"
    exit 1
}

# Create virtual environment
if (-not $SkipVenv) {
    Write-Status "Setting up Python virtual environment..."
    if (Test-Path ".venv") {
        Write-Status "Virtual environment already exists, skipping creation" "Warning"
    } else {
        try {
            python -m venv .venv
            Write-Status "Virtual environment created successfully" "Success"
        } catch {
            Write-Status "Failed to create virtual environment: $_" "Error"
            Read-Host "Press Enter to exit"
            exit 1
        }
    }

    # Activate virtual environment
    Write-Status "Activating virtual environment..."
    try {
        & .\.venv\Scripts\Activate.ps1
        Write-Status "Virtual environment activated" "Success"
    } catch {
        Write-Status "Failed to activate virtual environment: $_" "Error"
        Read-Host "Press Enter to exit"
        exit 1
    }
}

# Install Python dependencies
Write-Status "Installing Python dependencies..."
try {
    pip install --upgrade pip
    pip install -r requirements.txt
    Write-Status "Dependencies installed successfully" "Success"
} catch {
    Write-Status "Failed to install dependencies: $_" "Error"
    Read-Host "Press Enter to exit"
    exit 1
}

# Download and setup TTS model
Write-Status "Setting up TTS model (this may take a few minutes)..."
try {
    # Test TTS installation and download model
    $testOutput = "setup_test.wav"
    tts --text "PDF to Audio converter setup successful!" --out_path $testOutput --model_name "tts_models/en/ljspeech/tacotron2-DDC"
    
    if (Test-Path $testOutput) {
        Remove-Item $testOutput -Force
        Write-Status "TTS model installed successfully" "Success"
    } else {
        throw "TTS test file not created"
    }
} catch {
    Write-Status "TTS model setup failed: $_" "Warning"
    Write-Status "You may need to install it manually later" "Warning"
}

# Setup ngrok
if (-not $SkipNgrok) {
    Write-Status "Setting up ngrok for internet deployment..."
    
    if (Test-Path "tools\ngrok.exe") {
        Write-Status "ngrok.exe already exists" "Success"
    } else {
        Write-Status "Downloading ngrok..." 
        try {
            # Download ngrok for Windows
            $ngrokUrl = "https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-windows-amd64.zip"
            $zipFile = "ngrok.zip"
            
            Invoke-WebRequest -Uri $ngrokUrl -OutFile $zipFile
            Expand-Archive -Path $zipFile -DestinationPath "tools" -Force
            Remove-Item $zipFile -Force
            
            if (Test-Path "tools\ngrok.exe") {
                Write-Status "ngrok downloaded successfully" "Success"
            } else {
                throw "ngrok.exe not found after extraction"
            }
        } catch {
            Write-Status "Failed to download ngrok: $_" "Warning"
            Write-Status "You can download it manually from https://ngrok.com/download" "Warning"
        }
    }
}

# Create .env file if it doesn't exist
Write-Status "Setting up configuration files..."
if (-not (Test-Path ".env")) {
    $envTemplate = @"
# Ngrok Configuration
NGROK_AUTHTOKEN=your_ngrok_token_here

# Flask Configuration (Optional - for production)
FLASK_SECRET_KEY=your_secret_key_here
USERNAME_1=admin
PASSWORD_1=pdf2audio123
USERNAME_2=user
PASSWORD_2=convert2024
"@
    $envTemplate | Out-File -FilePath ".env" -Encoding utf8
    Write-Status ".env file created with template" "Success"
    Write-Status "Please add your ngrok authtoken to .env file" "Warning"
} else {
    Write-Status ".env file already exists" "Success"
}

# Verify installation
Write-Status "Verifying installation..."
$errors = @()

# Check core files
$requiredFiles = @("src\app.py", "src\text_processor.py", "src\config.py", "requirements.txt")
foreach ($file in $requiredFiles) {
    if (-not (Test-Path $file)) {
        $errors += "Missing file: $file"
    }
}

# Check templates
if (-not (Test-Path "templates/index.html")) {
    $errors += "Missing template: templates/index.html"
}
if (-not (Test-Path "templates/login.html")) {
    $errors += "Missing template: templates/login.html"
}

# Check static files
if (-not (Test-Path "static/app.js")) {
    $errors += "Missing static file: static/app.js"
}

if ($errors.Count -gt 0) {
    Write-Status "Setup verification failed:" "Error"
    foreach ($error in $errors) {
        Write-Host "  - $error" -ForegroundColor Red
    }
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Status "Installation verification passed!" "Success"

# Final instructions
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "   🎉 Setup Complete!" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

Write-Host "📋 What's installed:" -ForegroundColor Cyan
Write-Host "  ✅ Python virtual environment" -ForegroundColor White
Write-Host "  ✅ All Python dependencies" -ForegroundColor White
Write-Host "  ✅ Coqui TTS with voice model" -ForegroundColor White
if (Test-Path "ngrok.exe") {
    Write-Host "  ✅ ngrok for internet deployment" -ForegroundColor White
}
Write-Host "  ✅ Configuration files" -ForegroundColor White

Write-Host ""
Write-Host "🚀 Next Steps:" -ForegroundColor Cyan
Write-Host "  1. Add your ngrok authtoken to .env file (for internet deployment)" -ForegroundColor White
Write-Host "  2. Run: .\start.ps1 (for local development)" -ForegroundColor White
Write-Host "  3. Run: .\deploy_ngrok.ps1 (to share with friends worldwide)" -ForegroundColor White

Write-Host ""
Write-Host "📖 Documentation:" -ForegroundColor Cyan
Write-Host "  • README.md - Complete guide" -ForegroundColor White
Write-Host "  • docs\DEPLOY_GUIDE.md - Deployment instructions" -ForegroundColor White
Write-Host "  • docs\AUTH_SETUP.md - Authentication setup" -ForegroundColor White

Write-Host ""
Write-Host "🔧 Utilities:" -ForegroundColor Cyan
Write-Host "  • .\test_deployment.ps1 - Test your setup" -ForegroundColor White
Write-Host "  • .\find_url.ps1 - Find current deployment URL" -ForegroundColor White
Write-Host "  • python change_credentials.py - Change login passwords" -ForegroundColor White

Write-Host ""
Write-Host "Ready to convert PDFs to audio! 🎵" -ForegroundColor Green

if ($Verbose) {
    Write-Host ""
    Write-Host "Press Enter to exit..." -ForegroundColor Gray
    Read-Host
}
