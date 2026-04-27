@echo off
setlocal

cd /d "%~dp0"

set "PYTHON_CMD="

if exist "%~dp0.venv\Scripts\python.exe" set "PYTHON_CMD=%~dp0.venv\Scripts\python.exe"
if not defined PYTHON_CMD if exist "%~dp0venv\Scripts\python.exe" set "PYTHON_CMD=%~dp0venv\Scripts\python.exe"

if not defined PYTHON_CMD (
    python -V >nul 2>&1
    if not errorlevel 1 set "PYTHON_CMD=python"
)

if not defined PYTHON_CMD (
    py -V >nul 2>&1
    if not errorlevel 1 set "PYTHON_CMD=py"
)

if not defined PYTHON_CMD (
    for /d %%D in ("%LocalAppData%\Programs\Python\Python*") do (
        if exist "%%~fD\python.exe" set "PYTHON_CMD=%%~fD\python.exe"
    )
)

if not defined PYTHON_CMD (
    echo [PremierLeagueML] No se encontro una instalacion de Python utilizable.
    echo.
    echo Opciones recomendadas:
    echo   1. Activa tu entorno virtual del proyecto.
    echo   2. O instala Python y vuelve a ejecutar este archivo.
    echo.
    pause
    exit /b 1
)

echo [PremierLeagueML] Usando Python: %PYTHON_CMD%
echo [PremierLeagueML] Carpeta del proyecto: %CD%
echo [PremierLeagueML] API:       http://127.0.0.1:8001/health
echo [PremierLeagueML] Dashboard: http://127.0.0.1:8000/dashboard/index.html

start "Premier API" cmd /k "cd /d ""%~dp0"" && ""%PYTHON_CMD%"" -m uvicorn api.main:app --reload --host 127.0.0.1 --port 8001"
timeout /t 2 >nul
start "Premier Dashboard" cmd /k "cd /d ""%~dp0"" && ""%PYTHON_CMD%"" -m http.server 8000"
