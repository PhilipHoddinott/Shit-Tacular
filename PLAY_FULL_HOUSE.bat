@echo off
setlocal DisableDelayedExpansion
set "GODOT_NAME=Godot_v4.7.2-stable_win64"
set "GODOT_DIR=%~dp0%GODOT_NAME%"
if not exist "%GODOT_DIR%\%GODOT_NAME%.exe" set "GODOT_DIR=%~dp0%GODOT_NAME%.exe"
if not exist "%GODOT_DIR%\%GODOT_NAME%.exe" set "GODOT_DIR=%~dp0."
if not exist "%GODOT_DIR%\%GODOT_NAME%.exe" goto missing
set "APPDATA=%~dp0.godot_userdata"
echo Preparing full-house assets...
"%GODOT_DIR%\%GODOT_NAME%.exe" --headless --path "%~dp0." --import
if errorlevel 1 goto import_failed
start "" "%GODOT_DIR%\%GODOT_NAME%.exe" --path "%~dp0." -- --play-full-house
exit /b 0
:import_failed
echo Asset preparation failed. Run PLAY_GAME_DIAGNOSTIC.bat for a log.
pause
exit /b 1
:missing
echo Godot 4.7.2 was not found. See README.md for setup.
pause
exit /b 1
