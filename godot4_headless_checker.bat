@echo off
rem ============================================================
rem  Godot 4 Headless Checker (self-contained version)
rem
rem  Purpose:
rem    - Run Godot headless to parse all scripts in THIS project folder
rem    - Save logs with timestamp under this project's logs/ folder
rem    - Detect "Parse Error:" even if Godot exits with code 0
rem
rem  Usage:
rem    1. Put this file next to project.godot (project root)
rem    2. Double-click it
rem    3. Check logs\build_log_YYYYMMDD_HHMMSS.txt
rem ============================================================

rem === Configure this once ===================================

rem Path to the Godot executable (must be quoted if it contains spaces)
set "GODOT_EXE=C:\path\to\your\godot_console.exe"

rem %~dp0 = directory of this .bat, with trailing backslash
set "PROJECT_DIR=%~dp0"

rem Timestamp pieces from %date% / %time%
set "RAW_DATE=%date%"
set "RAW_TIME=%time%"

rem Make sure hour doesn't start with a space (pad leading 0)
set "RAW_TIME=%RAW_TIME: =0%"

rem Split date into 3 tokens. Handles both YYYY/MM/DD and MM/DD/YYYY style.
for /f "tokens=1-3 delims=/- " %%a in ("%RAW_DATE%") do (
    set "D1=%%a"
    set "D2=%%b"
    set "D3=%%c"
)

rem Split time (HH:MM:SS.xx)
for /f "tokens=1-3 delims=:. " %%h in ("%RAW_TIME%") do (
    set "H1=%%h"
    set "M1=%%i"
    set "S1=%%j"
)

rem Assume YYYY/MM/DD if first token length == 4, else assume MM/DD/YYYY
set "YYYY=%D1%"
set "MM=%D2%"
set "DD=%D3%"
if not "%YYYY:~4,1%"=="" (
    rem first token wasn't 4 chars -> swap to MM/DD/YYYY interpretation
    set "YYYY=%D3%"
    set "MM=%D1%"
    set "DD=%D2%"
)

rem Zero-pad hour again just in case
if "%H1:~1,1%"=="" set "H1=0%H1%"

rem Final timestamp string: 20251028_073015
set "DATETIME=%YYYY%%MM%%DD%_%H1%%M1%%S1%"

rem logs folder inside this project
set "LOG_DIR=%PROJECT_DIR%logs"
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"

rem log file path
set "LOG_FILE=%LOG_DIR%\build_log_%DATETIME%.txt"

echo.
echo ============================================================
echo Running Godot Headless Parse Check
echo Project: %PROJECT_DIR%
echo Godot:   %GODOT_EXE%
echo Output:  %LOG_FILE%
echo ============================================================
echo.

pushd "%PROJECT_DIR%"
"%GODOT_EXE%" --headless --quit > "%LOG_FILE%" 2>&1
set "ERRLEVEL_GODOT=%ERRORLEVEL%"
popd

rem Detect "Parse Error:" in the captured log even if exit code is 0
findstr /C:"Parse Error:" "%LOG_FILE%" >nul 2>&1
set "ERRLEVEL_PARSE=%ERRORLEVEL%"

echo.
echo ============================================================
echo Parse Check Finished

if %ERRLEVEL_GODOT% EQU 0 (
    if %ERRLEVEL_PARSE% EQU 0 (
        echo Errors were detected (Parse Error found). >> "%LOG_FILE%"
        echo Errors were detected (Parse Error found).
    ) else (
        echo No errors detected. >> "%LOG_FILE%"
        echo No errors detected.
    )
) else (
    echo Errors were detected (Godot exit code %ERRLEVEL_GODOT%). >> "%LOG_FILE%"
    echo Errors were detected (Godot exit code %ERRLEVEL_GODOT%).
)

echo ============================================================
echo Log file saved to: %LOG_FILE%
echo.
pause
