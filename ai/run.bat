@echo off
setlocal

cd /d %~dp0

if not exist .venv (
    python -m venv .venv
)

if exist requirements.txt (
    .\.venv\Scripts\python -m pip install -r requirements.txt
)

.\.venv\Scripts\python -m uvicorn app.main:app --reload
