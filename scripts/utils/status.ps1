# PDF to Audio Converter - Project Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   🎵 PDF to Audio Converter" -ForegroundColor Yellow
Write-Host "   Project Status & Quick Actions" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Change to project root directory
$projectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location $projectRoot

# Project info
Write-Host "📋 Project Overview:" -ForegroundColor Cyan
Write-Host "  • Convert PDFs to high-quality audio using AI TTS" -ForegroundColor White
Write-Host "  • Advanced OCR for scanned documents and images" -ForegroundColor White
Write-Host "  • Modern web interface with authentication" -ForegroundColor White
Write-Host "  • Local and internet deployment options" -ForegroundColor White
Write-Host ""

# Quick status check
Write-Host "🔍 Quick Status Check:" -ForegroundColor Cyan

$checks = @(
    @{ Name = "Python Environment"; Path = ".venv"; Type = "Dir" }
    @{ Name = "Main Application"; Path = "src\app.py"; Type = "File" }
    @{ Name = "Configuration"; Path = ".env"; Type = "File" }
    @{ Name = "Ngrok (for internet)"; Path = "tools\ngrok.exe"; Type = "File" }
    @{ Name = "Templates"; Path = "templates"; Type = "Dir" }
    @{ Name = "Static Files"; Path = "static"; Type = "Dir" }
)

foreach ($check in $checks) {
    $exists = Test-Path $check.Path
    $icon = if ($exists) { "✅" } else { "❌" }
    $status = if ($exists) { "Ready" } else { "Missing" }
    Write-Host "  $icon $($check.Name): $status" -ForegroundColor $(if ($exists) { "White" } else { "Red" })
}

Write-Host ""

# Quick actions
Write-Host "🚀 Quick Actions:" -ForegroundColor Cyan
Write-Host "  [1] Setup Everything      : .\setup.ps1" -ForegroundColor White
Write-Host "  [2] Start Local Server    : .\start.ps1" -ForegroundColor White  
Write-Host "  [3] Deploy to Internet    : .\deploy.ps1" -ForegroundColor White
Write-Host "  [4] Test Installation     : .\scripts\utils\test_deployment.ps1" -ForegroundColor White
Write-Host "  [5] Find Current URL      : .\scripts\utils\find_url.ps1" -ForegroundColor White
Write-Host "  [6] Change Passwords      : python scripts\utils\change_credentials.py" -ForegroundColor White
Write-Host ""

# Documentation
Write-Host "📖 Documentation:" -ForegroundColor Cyan
Write-Host "  • README.md              : Complete project guide" -ForegroundColor White
Write-Host "  • docs\DEPLOY_GUIDE.md   : Deployment instructions" -ForegroundColor White
Write-Host "  • docs\AUTH_SETUP.md     : Authentication setup" -ForegroundColor White
Write-Host ""

# Current credentials
Write-Host "🔐 Default Login Credentials:" -ForegroundColor Cyan
Write-Host "  • Username: admin | Password: pdf2audio123" -ForegroundColor White
Write-Host "  • Username: user  | Password: convert2024" -ForegroundColor White
Write-Host ""

Write-Host "Need help? Check README.md or run .\setup.ps1 to get started! 🎉" -ForegroundColor Green

Read-Host "Press Enter to exit"
