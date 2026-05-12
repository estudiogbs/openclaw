@echo off
setlocal

cd /d "%~dp0"

echo ========================================
echo   OpenClaw - Personal AI Assistant
echo ========================================
echo.

rem Check Node.js version requirement
node -v >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Node.js not found. Please install Node.js >= 22.12.0
    echo https://nodejs.org/en/download
    echo.
    pause
    exit /b 1
)

rem Check if Node version is >= 22.12.0
for /f "tokens=*" %%i in ('node -v') do set NODE_VERSION=%%i
echo [INFO] Current Node.js: %NODE_VERSION%

node -e "process.exit(Number(process.version.split('.')[0].slice(1)) >= 22 ? 0 : 1)" >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo ========================================
    echo   ATENCAO: Node.js incompativel
    echo ========================================
    echo.
    echo   Versao atual: %NODE_VERSION%
    echo   Necessario: Node.js ^>= 22.12.0
    echo.
    echo   Abra um terminal e execute:
    echo.
    echo     "C:\Users\usuario\AppData\Local\nvm\nvm.exe" install 22
    echo     "C:\Users\usuario\AppData\Local\nvm\nvm.exe" use 22
    echo.
    echo   Depois execute este script novamente.
    echo.
    echo ========================================
    echo.
    pause
    exit /b 1
)

echo [OK] Node.js version is compatible.
echo.

rem Check if pnpm is available
where pnpm >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] pnpm not found. Please install pnpm first.
    echo https://pnpm.io/installation
    echo.
    pause
    exit /b 1
)

rem Check if node_modules exists
if not exist "node_modules" (
    echo [INFO] Dependencies not installed. Running pnpm install...
    echo.
    call pnpm install
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to install dependencies.
        echo.
        pause
        exit /b 1
    )
    echo.
)

rem Build the project if dist is missing or stale
if not exist "dist" (
    echo [INFO] Building project...
    echo.
    call pnpm ui:build
    call pnpm build
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to build project.
        echo.
        pause
        exit /b 1
    )
    echo.
)

echo ========================================
echo   Starting OpenClaw Gateway...
echo   Press Ctrl+C to stop
echo ========================================
echo.

rem Set Ollama environment variable for local LLM
set OLLAMA_API_KEY=ollama-local
echo [INFO] Ollama provider enabled (OLLAMA_API_KEY=ollama-local)
echo.

rem Check if config exists
if not exist "%USERPROFILE%\.openclaw\openclaw.json" (
    echo [WARN] No configuration found.
    echo.
    echo   Choose an option:
    echo.
    echo     1 - Run setup wizard (recommended)
    echo     2 - Start without config (basic mode)
    echo     3 - Exit
    echo.
    choice /C 123 /N /M "Option: "
    if errorlevel 3 exit /b 0
    if errorlevel 2 (
        echo [INFO] Starting in basic mode...
        echo.
        start "" cmd /c "timeout /t 3 >nul && start http://127.0.0.1:18789/"
        call pnpm openclaw gateway --port 18789 --verbose --allow-unconfigured
        goto :end
    )
    if errorlevel 1 (
        echo [INFO] Running setup wizard...
        echo.
        call pnpm openclaw setup
        goto :end
    )
)

rem Open browser after a short delay
start "" cmd /c "timeout /t 3 >nul && start http://127.0.0.1:18789/"

call pnpm openclaw gateway --port 18789 --verbose

:end

echo.
echo ========================================
echo   OpenClaw stopped.
echo ========================================
pause
