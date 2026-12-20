@echo off
REM ============================================================
REM  capture.bat v2  -  Alchemy measurement harness
REM  Auto-detects the game (game_target.bat) + post-capture sanity check.
REM  Usage:  capture.bat CELL RUN      e.g.  capture.bat C2 1
REM  PresentMon.exe in this folder OR on PATH. Run as Administrator.
REM  Run detect_game.ps1 ONCE (game open) before the first capture.
REM ============================================================
setlocal
if not exist "%~dp0game_target.bat" (
  echo ERROR: game_target.bat not found.
  echo Open the game, then run:  powershell -ExecutionPolicy Bypass -File detect_game.ps1 -Name cs2
  pause & exit /b 1
)
call "%~dp0game_target.bat"
if "%GAME_PROC%"=="" ( echo ERROR: GAME_PROC empty. Re-run detect_game.ps1. & pause & exit /b 1 )

set "CELL=%~1"
set "RUN=%~2"
if "%CELL%"=="" ( echo Usage: capture.bat CELL RUN   e.g. capture.bat C2 1 & pause & exit /b 1 )
if "%RUN%"=="" ( echo Usage: capture.bat CELL RUN   e.g. capture.bat C2 1 & pause & exit /b 1 )

tasklist /fi "imagename eq %GAME_PROC%" | find /i "%GAME_PROC%" >nul
if errorlevel 1 ( echo ERROR: %GAME_PROC% is not running. Launch the game, warm up, then retry. & pause & exit /b 1 )

set "OUTDIR=%~dp0..\results\%CELL%"
if not exist "%OUTDIR%" mkdir "%OUTDIR%"
set "OUT=%OUTDIR%\%CELL%_run%RUN%.csv"

echo Capturing %GAME_PROC% for 90s  ->  %OUT%
echo (Same repeatable scene. For the latency pass, click at a steady cadence + move the mouse during the 90s.)

REM --- PresentMon 2.x (double-dash). Default. ---
PresentMon.exe --process_name %GAME_PROC% --output_file "%OUT%" --timed 90 --terminate_after_timed --stop_existing_session
REM --- PresentMon 1.x fallback: comment the line above, use this ---
REM PresentMon.exe -process_name %GAME_PROC% -output_file "%OUT%" -timed 90 -terminate_after_timed -no_top -stop_existing_session

if not exist "%OUT%" ( echo WARNING: no output file produced. Capture FAILED. & pause & exit /b 1 )
echo.
echo --- SANITY CHECK (%CELL% run %RUN%) ---
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0check_capture.ps1" -Csv "%OUT%" -Proc "%GAME_PROC%"
echo ----------------------------------------
echo Done: %OUT%
endlocal
