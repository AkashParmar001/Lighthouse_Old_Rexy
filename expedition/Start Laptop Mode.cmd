@echo off
setlocal
cd /d "%~dp0"
if exist "node.exe" (
  ".\node.exe" tools\laptop.mjs
) else (
  node tools\laptop.mjs
)
if errorlevel 1 pause
