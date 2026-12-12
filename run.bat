@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title AI Upscale YouTube Downloader

set "VENV_PY=%~dp0.venv\Scripts\python.exe"

if exist "%VENV_PY%" (
  "%VENV_PY%" -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 11) else 1)"
  if errorlevel 1 (
    echo YouTube downloads need Python 3.11 or newer. Recreating .venv ...
    rmdir /s /q "%~dp0.venv"
  )
)

if not exist "%VENV_PY%" (
  call :find_python
  if not defined PY (
    echo Python 3.11 or newer was not found. Install it from python.org or the Microsoft Store and try again.
    echo Disable the Windows "App execution aliases" for python.exe if those are on.
    pause
    exit /b 1
  )
  echo Creating virtual environment with:
  echo   %PY%
  "%PY%" -m venv .venv
  if errorlevel 1 (
    echo Could not create .venv
    pause
    exit /b 1
  )
)

for /d %%D in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\DenoLand.Deno*") do (
  if exist "%%~D\deno.exe" set "PATH=%%~D;%PATH%"
)
if exist "%USERPROFILE%\.deno\bin\deno.exe" set "PATH=%USERPROFILE%\.deno\bin;%PATH%"

echo Checking packages...
"%VENV_PY%" -m pip install -q --upgrade pip
"%VENV_PY%" -m pip install -q -r "%~dp0requirements.txt"
if errorlevel 1 (
  echo Package install failed.
  pause
  exit /b 1
)

"%VENV_PY%" -c "import downloader; raise SystemExit(downloader.app_port_status())" 2>nul
if errorlevel 2 (
  echo Port 8501 is already used by another program, so this downloader was not started.
  echo Close that program, then run this again.
  pause
  exit /b 1
)
if not errorlevel 1 (
  echo App is already running. Opening http://127.0.0.1:8501
  start "" "http://127.0.0.1:8501"
  exit /b 0
)

echo Starting http://127.0.0.1:8501
"%VENV_PY%" -m streamlit run "%~dp0app.py" --server.port 8501 --server.headless false
if errorlevel 1 (
  echo The app failed to start.
  pause
  exit /b 1
)
exit /b 0

:find_python
set "PY="
for %%P in (
  "%LocalAppData%\Programs\Python\Python313\python.exe"
  "%LocalAppData%\Programs\Python\Python312\python.exe"
  "%LocalAppData%\Programs\Python\Python311\python.exe"
  "C:\Python313\python.exe"
  "C:\Python312\python.exe"
  "C:\Python311\python.exe"
  "%LocalAppData%\Microsoft\WindowsApps\python3.13.exe"
  "%LocalAppData%\Microsoft\WindowsApps\python3.12.exe"
  "%LocalAppData%\Microsoft\WindowsApps\python3.11.exe"
) do if not defined PY if exist "%%~P" (
  "%%~P" -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 11) else 1)" >nul 2>&1
  if not errorlevel 1 set "PY=%%~P"
)
if defined PY goto :eof
if exist "%SystemRoot%\py.exe" (
  "%SystemRoot%\py.exe" -3 -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 11) else 1)" >nul 2>&1
  if not errorlevel 1 (
    "%SystemRoot%\py.exe" -3 -c "import sys; print(sys.executable)" >"%TEMP%\ydl_py.txt" 2>nul
    if exist "%TEMP%\ydl_py.txt" set /p PY=<"%TEMP%\ydl_py.txt"
  )
)
goto :eof
