# PDF to Audio Converter - Setup Wrapper
# This script calls the actual setup script in the scripts folder

Write-Host "🚀 Starting PDF to Audio Converter Setup..." -ForegroundColor Cyan
Write-Host ""

# Call the actual setup script
& "scripts\setup\setup.ps1" @args
