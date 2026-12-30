@echo off
title STILL PEOPLE
cd /d "%~dp0"
echo.
echo   STILL PEOPLE
echo.
echo   1  Play
echo   2  Play using DirectX (try this if the picture is black, garbled or slow)
echo   3  Play in a small window
echo   4  Speed test: plays five busy scenes by itself, then shows how fast they ran
echo   5  Open the folder with save files and speed test results
echo.
choice /c 12345 /n /t 15 /d 1 /m "  Press a number. Starts by itself in 15 seconds. "
if errorlevel 5 goto saves
if errorlevel 4 goto speed
if errorlevel 3 goto small
if errorlevel 2 goto angle
start "" "STILL PEOPLE.exe"
goto end
:angle
start "" "STILL PEOPLE.exe" --rendering-driver opengl3_angle
goto end
:small
start "" "STILL PEOPLE.exe" --windowed --resolution 960x540
goto end
:speed
start "" "STILL PEOPLE.exe" -- --speed-test
goto end
:saves
start "" "%APPDATA%\Godot\app_userdata\STILL PEOPLE"
:end
