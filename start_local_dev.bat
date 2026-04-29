@echo off
setlocal enabledelayedexpansion

echo ========================================================
echo       Chemistry Question Classifier - Local Start
echo ========================================================
echo.

:: 1. Cleanup old processes
echo [1/5] Cleaning up old processes...
taskkill /F /IM node.exe /T 2>nul
taskkill /F /IM python.exe /T 2>nul
taskkill /F /IM redis-server.exe /T 2>nul
timeout /t 2 /nobreak >nul

:: 2. Start Redis
echo [2/5] Checking Redis Server...
netstat -ano | findstr :6379 >nul
if %ERRORLEVEL% equ 0 (
    echo Redis is already running.
) else (
    echo Starting Redis Server...
    start "Redis-Server" /min cmd /c "redis-server || (echo Redis start failed! && pause)"
)

:: 3. Start Celery
echo [3/5] Starting Celery Worker...
if exist ".venv\Scripts\activate.bat" (
    start "Celery-Worker" cmd /k "call .venv\Scripts\activate.bat && python -m celery -A backend.celery_app worker --pool=solo --loglevel=info"
) else (
    echo Error: .venv not found.
    pause
    exit /b
)

:: 4. Start Backend API
echo [4/5] Starting Backend API...
start "Backend-API" cmd /k "call .venv\Scripts\activate.bat && uvicorn backend.main:app --reload --host 127.0.0.1 --port 8000"

:: 5. Start Frontend
echo [5/5] Starting Frontend...
cd frontend
start "Frontend-Vite" cmd /k "npm run dev"

echo.
echo ========================================================
echo              ALL SERVICES STARTED!
echo ========================================================
echo.
echo Frontend: http://localhost:5173
echo Backend Docs: http://127.0.0.1:8000/docs
echo.
echo Note: Please keep the 4 windows open.
echo.
pause
