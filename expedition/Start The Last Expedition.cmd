@echo off
setlocal
set "LUMA_SAVE_DIR=%LOCALAPPDATA%\Luma\Nereus"
cd /d "%~dp0"
set "LUMA_LOCAL_KEY="
set "EXPEDITION_SERVERPOD="
set "ECHO_DISABLE_MODEL="
if not exist "node_modules\three\build\three.module.js" goto missing
if not exist "node_modules\gltf-validator" goto missing
if not exist "echo.gguf" echo Local model missing. ECHO will use its built-in field guide.
echo Open http://127.0.0.1:18815/?case=1 in a browser when Luma starts.
echo Local preview only. Keep this window open. Stop with Ctrl+C.
if exist "node.exe" (
  ".\node.exe" server.mjs 127.0.0.1 18815
) else (
  node server.mjs 127.0.0.1 18815
)
if errorlevel 1 pause
exit /b
:missing
echo Dependencies missing. See README.md for initial installation.
pause
exit /b 1
