# Quick script to find your current ngrok deployment URL
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   Finding Your Deployment URL" -ForegroundColor Yellow  
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Change to project root directory
$projectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location $projectRoot

# Check if ngrok is running
$ngrokProcess = Get-Process ngrok -ErrorAction SilentlyContinue
if ($ngrokProcess) {
    Write-Host "✅ Ngrok is running!" -ForegroundColor Green
    Write-Host ""
    
    # Try to get the tunnel info from ngrok API
    try {
        Write-Host "🔍 Fetching your public URL..." -ForegroundColor Yellow
        $tunnels = Invoke-RestMethod -Uri "http://localhost:4040/api/tunnels" -TimeoutSec 5
        
        if ($tunnels.tunnels.Count -gt 0) {
            foreach ($tunnel in $tunnels.tunnels) {
                if ($tunnel.public_url -match "^https://") {
                    Write-Host ""
                    Write-Host "🌍 YOUR DEPLOYMENT URL:" -ForegroundColor Green -BackgroundColor Black
                    Write-Host "   $($tunnel.public_url)" -ForegroundColor White -BackgroundColor DarkGreen
                    Write-Host ""
                    Write-Host "📋 Send this to your friend in India:" -ForegroundColor Yellow
                    Write-Host "   URL: $($tunnel.public_url)" -ForegroundColor White
                    Write-Host "   Login: admin / pdf2audio123" -ForegroundColor White
                    Write-Host ""
                    
                    # Copy to clipboard if available
                    try {
                        $tunnel.public_url | Set-Clipboard
                        Write-Host "✅ URL copied to clipboard!" -ForegroundColor Green
                    } catch {
                        Write-Host "ℹ️  Manually copy the URL above" -ForegroundColor Cyan
                    }
                    break
                }
            }
        } else {
            Write-Host "❌ No tunnels found" -ForegroundColor Red
        }
    } catch {
        Write-Host "❌ Could not fetch tunnel info from ngrok API" -ForegroundColor Red
        Write-Host "ℹ️  Check the ngrok terminal window for the URL" -ForegroundColor Cyan
        Write-Host "ℹ️  Or open: http://localhost:4040 in your browser" -ForegroundColor Cyan
    }
} else {
    Write-Host "❌ Ngrok is not running" -ForegroundColor Red
    Write-Host ""
    Write-Host "To start deployment:" -ForegroundColor Yellow
    Write-Host "  • Double-click: deploy.bat" -ForegroundColor White
    Write-Host "  • Or run: .\deploy.ps1" -ForegroundColor White
}

Write-Host ""
Write-Host "💡 Alternative ways to find your URL:" -ForegroundColor Cyan
Write-Host "  • Open http://localhost:4040 in your browser" -ForegroundColor White
Write-Host "  • Look at the ngrok terminal window" -ForegroundColor White
Write-Host "  • Run this script again after starting ngrok" -ForegroundColor White

Write-Host ""
Read-Host "Press Enter to exit"
