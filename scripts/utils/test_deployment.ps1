# Quick Test Script for PDF to Audio Deployment
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   PDF to Audio - Deployment Test" -ForegroundColor Yellow  
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Change to project root directory
$projectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location $projectRoot

# Test 1: Check if .env exists and has authtoken
if (Test-Path ".env") {
    Write-Host "✅ .env file found" -ForegroundColor Green
    $envContent = Get-Content ".env"
    $tokenLine = $envContent | Where-Object { $_ -match "^NGROK_AUTHTOKEN=" }
    if ($tokenLine) {
        $token = ($tokenLine -split "=", 2)[1].Trim()
        if ($token -and $token -ne "") {
            Write-Host "✅ NGROK_AUTHTOKEN is configured" -ForegroundColor Green
        } else {
            Write-Host "❌ NGROK_AUTHTOKEN is empty" -ForegroundColor Red
        }
    } else {
        Write-Host "❌ NGROK_AUTHTOKEN not found in .env" -ForegroundColor Red
    }
} else {
    Write-Host "❌ .env file not found" -ForegroundColor Red
}

# Test 2: Check if virtual environment exists
if (Test-Path ".venv") {
    Write-Host "✅ Virtual environment found" -ForegroundColor Green
} else {
    Write-Host "❌ Virtual environment not found" -ForegroundColor Red
}

# Test 3: Check if ngrok exists
if (Test-Path "tools\ngrok.exe") {
    Write-Host "✅ ngrok.exe found" -ForegroundColor Green
} else {
    Write-Host "❌ ngrok.exe not found" -ForegroundColor Red
}

# Test 4: Check if main app files exist
$requiredFiles = @("src\app.py", "src\text_processor.py", "templates\index.html", "templates\login.html")
foreach ($file in $requiredFiles) {
    if (Test-Path $file) {
        Write-Host "✅ $file found" -ForegroundColor Green
    } else {
        Write-Host "❌ $file not found" -ForegroundColor Red
    }
}

# Test 5: Check if Flask is currently running on port 5000
Write-Host ""
Write-Host "🔍 Checking if Flask is running on port 5000..." -ForegroundColor Cyan
try {
    $response = Invoke-WebRequest -Uri "http://localhost:5000" -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
    Write-Host "✅ Flask is running on port 5000!" -ForegroundColor Green
} catch {
    Write-Host "❌ Flask is NOT running on port 5000" -ForegroundColor Red
    Write-Host "   This is why you're getting ERR_NGROK_8012" -ForegroundColor Yellow
    
    # Check if anything else is using port 5000
    try {
        $portCheck = netstat -an | findstr ":5000"
        if ($portCheck) {
            Write-Host "ℹ️  Port 5000 usage:" -ForegroundColor Cyan
            Write-Host "   $portCheck" -ForegroundColor White
        } else {
            Write-Host "ℹ️  Nothing is running on port 5000" -ForegroundColor Cyan
        }
    } catch {
        Write-Host "ℹ️  Could not check port usage" -ForegroundColor Cyan
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "If all checks passed, run:" -ForegroundColor Yellow
Write-Host "  .\deploy.ps1" -ForegroundColor White
Write-Host "Or double-click:" -ForegroundColor Yellow  
Write-Host "  .\deploy.bat" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Cyan

Read-Host "Press Enter to exit"
