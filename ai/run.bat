@echo off
setlocal

cd /d %~dp0

if exist requirements.txt (
    python -m pip install -r requirements.txt
)

python -m uvicorn app.main:app --reload 
