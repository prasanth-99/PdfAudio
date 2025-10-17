# PDF to Audio Converter - Git Commit Helper
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   📝 Git Commit Helper" -ForegroundColor Yellow
Write-Host "   Prepare and commit your changes" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if we're in a git repository
if (-not (Test-Path ".git")) {
    Write-Host "❌ Not a git repository. Initialize git first:" -ForegroundColor Red
    Write-Host "   git init" -ForegroundColor White
    Write-Host "   git remote add origin <your-repo-url>" -ForegroundColor White
    Read-Host "Press Enter to exit"
    exit 1
}

# Show current status
Write-Host "📋 Current Git Status:" -ForegroundColor Cyan
git status --short

Write-Host ""
Write-Host "🔍 Project Structure Summary:" -ForegroundColor Cyan

# Count files in different categories
$coreFiles = @("app.py", "text_processor.py", "config.py", "requirements.txt")
$frontendFiles = Get-ChildItem "templates", "static" -Recurse -File -ErrorAction SilentlyContinue
$deploymentFiles = @("setup.ps1", "setup.bat", "start.ps1", "start.bat", "deploy_ngrok.ps1", "deploy_ngrok.bat")
$utilityFiles = @("change_credentials.py", "test_deployment.ps1", "find_url.ps1", "status.ps1")
$docFiles = Get-ChildItem "docs", "README.md" -File -ErrorAction SilentlyContinue

Write-Host "  • Core Application: $($coreFiles.Count) files" -ForegroundColor White
Write-Host "  • Frontend: $($frontendFiles.Count) files" -ForegroundColor White
Write-Host "  • Deployment Scripts: $($deploymentFiles.Count) files" -ForegroundColor White
Write-Host "  • Utilities: $($utilityFiles.Count) files" -ForegroundColor White
Write-Host "  • Documentation: $($docFiles.Count) files" -ForegroundColor White

Write-Host ""
Write-Host "📦 Ready to commit the following features:" -ForegroundColor Cyan
Write-Host "  ✅ PDF to Audio conversion with Coqui TTS" -ForegroundColor Green
Write-Host "  ✅ Advanced PDF text extraction (OCR support)" -ForegroundColor Green
Write-Host "  ✅ Modern web interface with authentication" -ForegroundColor Green
Write-Host "  ✅ Local and internet deployment options" -ForegroundColor Green
Write-Host "  ✅ Comprehensive setup and deployment scripts" -ForegroundColor Green
Write-Host "  ✅ Complete documentation and guides" -ForegroundColor Green
Write-Host "  ✅ Organized project structure" -ForegroundColor Green

Write-Host ""
$proceed = Read-Host "Proceed with git commit? (y/n)"

if ($proceed -eq 'y' -or $proceed -eq 'Y') {
    Write-Host ""
    Write-Host "🚀 Preparing commit..." -ForegroundColor Yellow
    
    # Add all files
    git add .
    
    # Show what will be committed
    Write-Host ""
    Write-Host "📝 Files to be committed:" -ForegroundColor Cyan
    git diff --cached --name-status
    
    Write-Host ""
    $commitMessage = Read-Host "Enter commit message (or press Enter for default)"
    
    if ([string]::IsNullOrWhiteSpace($commitMessage)) {
        $commitMessage = "🎵 Complete PDF to Audio Converter

✨ Features:
- PDF text extraction with OCR support
- High-quality TTS using Coqui TTS
- Modern web interface with authentication
- Local and internet deployment options
- Comprehensive setup and deployment scripts
- Complete documentation

🚀 Ready for production deployment!

🔧 Quick start:
- Run .\setup.ps1 to install everything
- Run .\start.ps1 for local development
- Run .\deploy_ngrok.ps1 for internet access"
    }
    
    # Commit
    git commit -m $commitMessage
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "✅ Commit successful!" -ForegroundColor Green
        Write-Host ""
        Write-Host "🎯 Next steps:" -ForegroundColor Cyan
        Write-Host "  • git push origin main (to push to remote)" -ForegroundColor White
        Write-Host "  • Share your repository with others" -ForegroundColor White
        Write-Host "  • Run .\setup.ps1 on new machines" -ForegroundColor White
        Write-Host ""
        Write-Host "🎉 Your PDF to Audio Converter is ready to share! 🎵" -ForegroundColor Green
    } else {
        Write-Host "❌ Commit failed. Check the error messages above." -ForegroundColor Red
    }
} else {
    Write-Host "Commit cancelled." -ForegroundColor Yellow
}

Write-Host ""
Read-Host "Press Enter to exit"
