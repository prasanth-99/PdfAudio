@echo off
echo 🌍 Deploying to Internet with Ngrok...
echo.
powershell -ExecutionPolicy Bypass -File "scripts\deployment\deploy_ngrok.ps1" %*
