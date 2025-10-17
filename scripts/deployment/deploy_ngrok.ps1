# PDF to Audio Converter - Ngrok Deployment Script
param(
    [switch]$SkipAuth
)

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   PDF to Audio Converter" -ForegroundColor Yellow
Write-Host "   Internet Deployment with Ngrok" -ForegroundColor Yellow  
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Change to project root directory
$projectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location $projectRoot

# Check if virtual environment exists
if (-not (Test-Path ".venv")) {
    Write-Host "[ERROR] Virtual environment not found. Please run setup.ps1 first." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Check if ngrok exists
if (-not (Test-Path "tools\ngrok.exe")) {
    Write-Host "[ERROR] ngrok.exe not found in tools folder." -ForegroundColor Red
    Write-Host "Please download ngrok from https://ngrok.com/download" -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

# Configure ngrok authtoken from .env file if available
if (Test-Path ".env") {
    Write-Host "[INFO] Configuring ngrok authtoken from .env file..." -ForegroundColor Green
    try {
        $envContent = Get-Content ".env" -ErrorAction Stop
        $tokenLine = $envContent | Where-Object { $_ -match "^NGROK_AUTHTOKEN=" }
        if ($tokenLine) {
            $token = ($tokenLine -split "=", 2)[1].Trim()
            if ($token -and $token -ne "") {
                Write-Host "[INFO] Setting ngrok authtoken..." -ForegroundColor Green
                $result = & .\tools\ngrok.exe config add-authtoken $token 2>&1
                if ($LASTEXITCODE -eq 0) {
                    Write-Host "[SUCCESS] Ngrok authtoken configured successfully!" -ForegroundColor Green
                } else {
                    Write-Host "[WARNING] Failed to set ngrok authtoken: $result" -ForegroundColor Yellow
                }
            } else {
                Write-Host "[WARNING] NGROK_AUTHTOKEN found but is empty in .env file" -ForegroundColor Yellow
            }
        } else {
            Write-Host "[WARNING] NGROK_AUTHTOKEN not found in .env file" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "[WARNING] Failed to read .env file: $_" -ForegroundColor Yellow
    }
} else {
    Write-Host "[WARNING] No .env file found. Ngrok may not be authenticated." -ForegroundColor Yellow
}

# Check if ngrok is authenticated (unless skipped)
if (-not $SkipAuth) {
    Write-Host "[INFO] Checking ngrok authentication..." -ForegroundColor Green
    $authCheck = & .\tools\ngrok.exe config check 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host ""
        Write-Host "[WARNING] Ngrok may not be authenticated." -ForegroundColor Yellow
        Write-Host "For better reliability:" -ForegroundColor Yellow
        Write-Host "1. Sign up at https://ngrok.com" -ForegroundColor White
        Write-Host "2. Get your authtoken" -ForegroundColor White
        Write-Host "3. Add it to .env file as NGROK_AUTHTOKEN=your_token" -ForegroundColor White
        Write-Host ""
        $continue = Read-Host "Continue anyway? (y/n)"
        if ($continue -ne 'y' -and $continue -ne 'Y') {
            exit 0
        }
    } else {
        Write-Host "[SUCCESS] Ngrok is properly authenticated!" -ForegroundColor Green
    }
}

Write-Host "[INFO] Starting Flask application..." -ForegroundColor Green

# Start Flask app in background
$flaskJob = Start-Job -ScriptBlock {
    param($projectPath)
    Set-Location $projectPath
    & .\.venv\Scripts\Activate.ps1
    python src\app.py
} -ArgumentList (Get-Location)

# Wait for Flask to start
Write-Host "[INFO] Waiting for Flask server to start..." -ForegroundColor Green
Start-Sleep -Seconds 5

# Test if Flask is running
try {
    $response = Invoke-WebRequest -Uri "http://localhost:5000/health" -TimeoutSec 5 -UseBasicParsing
    Write-Host "[SUCCESS] Flask server is running!" -ForegroundColor Green
} catch {
    Write-Host "[WARNING] Flask server may not be ready yet..." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   🌍 STARTING INTERNET TUNNEL" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Your app credentials:" -ForegroundColor Yellow
Write-Host "Username: admin | Password: pdf2audio123" -ForegroundColor White
Write-Host "Username: user  | Password: convert2024" -ForegroundColor White
Write-Host ""
Write-Host "Share the HTTPS URL below with your friend in India!" -ForegroundColor Green
Write-Host "Press Ctrl+C to stop the tunnel and server." -ForegroundColor Yellow
Write-Host ""

try {
    # Start ngrok tunnel
    & .\tools\ngrok.exe http 5000
} finally {
    Write-Host ""
    Write-Host "[INFO] Shutting down services..." -ForegroundColor Yellow
    
    # Stop Flask job
    if ($flaskJob) {
        Stop-Job $flaskJob -ErrorAction SilentlyContinue
        Remove-Job $flaskJob -ErrorAction SilentlyContinue
    }
    
    # Kill any remaining python processes
    Get-Process python -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    
    Write-Host "[SUCCESS] All services stopped." -ForegroundColor Green
}

Read-Host "Press Enter to exit"
