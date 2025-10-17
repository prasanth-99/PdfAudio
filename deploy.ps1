# PDF to Audio Converter - Internet Deployment Wrapper
Write-Host "🌍 Deploying to Internet with Ngrok..." -ForegroundColor Cyan
Write-Host ""

# Call the actual deployment script
& "scripts\deployment\deploy_ngrok.ps1" @args
