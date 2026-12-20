@echo off
cd /d "%~dp0backend"
echo Starting EventWeather FastAPI backend on http://127.0.0.1:8000 ...
python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000
pause
