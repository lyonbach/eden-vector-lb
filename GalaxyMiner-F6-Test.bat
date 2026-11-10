@echo off
setlocal
set "GM_ENGINE=%~dp0Godot.exe"
if exist "%GM_ENGINE%" goto run
set "GM_ENGINE=godot"
where godot >nul 2>nul
if not errorlevel 1 goto run
echo Put the official Godot 4.7.2 executable here as Godot.exe, or add godot to PATH.
pause
exit /b 1
:run
"%GM_ENGINE%" --headless --editor --path "%~dp0godot" --import --quit
if errorlevel 1 exit /b 1
"%GM_ENGINE%" --path "%~dp0godot" --script res://tools/flow_test_session.gd
