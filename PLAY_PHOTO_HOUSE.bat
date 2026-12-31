@echo off
setlocal DisableDelayedExpansion
set "GODOT_NAME=Godot_v4.7.2-stable_win64"
set "GODOT_DIR=%~dp0%GODOT_NAME%"
if not exist "%GODOT_DIR%\%GODOT_NAME%.exe" set "GODOT_DIR=%~dp0%GODOT_NAME%.exe"
if not exist "%GODOT_DIR%\%GODOT_NAME%.exe" set "GODOT_DIR=%~dp0."
if not exist "%GODOT_DIR%\%GODOT_NAME%.exe" goto missing
set "APPDATA=%~dp0.godot_userdata"
start "" "%GODOT_DIR%\%GODOT_NAME%.exe" --path "%~dp0." -- --play-photo-house
exit /b 0
:missing
echo Godot 4.7.2 was not found. See README.md for setup.
pause
exit /b 1
