@echo off
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" py -m venv .venv
if errorlevel 1 goto failed
".venv\Scripts\python.exe" -m pip install -r requirements.txt
if errorlevel 1 goto failed
echo Open http://127.0.0.1:5000 in browser.
".venv\Scripts\python.exe" run.py
goto end
:failed
echo Setup failed. Please install Python 3 and check your internet connection.
pause
:end
