@echo off
echo 🔍 Testing deployment setup...
echo.
powershell -ExecutionPolicy Bypass -File "scripts\utils\test_deployment.ps1" %*
