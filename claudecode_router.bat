@echo off
setlocal enabledelayedexpansion
title Claude Router Installer (Safe Mode)

echo ==================================================
echo   SAFE MODE INSTALLER STARTED
echo   (This window will NOT close automatically)
echo ==================================================
echo.

pause

echo Checking Node.js installation...
where node >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo ❌ Node.js is NOT installed.
    echo Install Node.js from https://nodejs.org/
    echo.
    pause
    exit /b
)

echo Node.js found!
echo.

echo ======================================
echo Installing Global NPM Packages
echo ======================================
echo.
echo (This is non-interactive and cannot freeze.)

call npm install -g @anthropic-ai/claude-code @musistudio/claude-code-router --no-audit --no-fund --no-progress

echo.
echo NPM installation finished!
echo.

echo Creating folders...
mkdir "%USERPROFILE%\.claude-code-router" 2>nul
mkdir "%USERPROFILE%\.claude" 2>nul

echo.
echo ======================================
echo ENTER YOUR GOOGLE API KEY
echo ======================================
echo.

set /p APIKEY=Enter API Key: 

if "%APIKEY%"=="" (
    echo.
    echo ❌ API KEY cannot be empty!
    pause
    exit /b
)

echo.
echo Saving API Key...

powershell -Command ^
 "[System.Environment]::SetEnvironmentVariable('GOOGLE_API_KEY','%APIKEY%','User')"

echo.
echo API Key saved!

echo.
echo ======================================
echo WRITING CONFIG.JSON
echo ======================================

powershell -Command ^
  "$api = '%APIKEY%';" ^
  " $config = @{
        LOG = $true
        LOG_LEVEL = 'info'
        HOST = '127.0.0.1'
        PORT = 3456
        API_TIMEOUT_MS = 600000
        Providers = @(
            @{
                name = 'gemini'
                api_base_url = 'https://generativelanguage.googleapis.com/v1beta/models/'
                api_key = $api
                models = @('gemini-2.5-flash', 'gemini-2.0-flash')
                transformer = @{ use = @('gemini') }
            }
        )
        Router = @{
            default = 'gemini,gemini-2.5-flash'
            background = 'gemini,gemini-2.5-flash'
            think = 'gemini,gemini-2.5-flash'
            longContext = 'gemini,gemini-2.5-flash'
            longContextThreshold = 60000
        }
    } | ConvertTo-Json -Depth 5;" ^
  "$path = \"$env:USERPROFILE\.claude-code-router\config.json\";" ^
  "Set-Content -Path $path -Value $config -Encoding UTF8"

echo.
echo Config file created at:
echo %USERPROFILE%\.claude-code-router\config.json
echo.

echo ======================================
echo INSTALLATION COMPLETE
echo Restart your terminal before running:
echo     claude-code
echo ======================================
echo.

pause
exit /b
