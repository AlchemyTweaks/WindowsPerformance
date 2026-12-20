@echo off
REM [C1 fso_off] FSO OFF (exclusive) + Game Bar/DVR ON (default)  - v2 auto-detect + apply-check
setlocal
if not exist "%~dp0game_target.bat" ( echo ERROR: run detect_game.ps1 first ^(game open^). & pause & exit /b 1 )
call "%~dp0game_target.bat"
if "%GAME_EXE%"=="" ( echo ERROR: GAME_EXE empty. Re-run detect_game.ps1. & pause & exit /b 1 )
if not exist "%GAME_EXE%" ( echo [FAIL] GAME_EXE path NOT found on disk: & echo        %GAME_EXE% & echo Re-run detect_game.ps1 with the game OPEN in the foreground, then retry. & pause & exit /b 1 )
echo Target exe: %GAME_EXE%
echo Setting C1: FSO OFF, Game Bar/DVR ON
echo.

reg add "HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" /v "%GAME_EXE%" /t REG_SZ /d "~ DISABLEDXMAXIMIZEDWINDOWEDMODE" /f >nul
reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 1 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v AppCaptureEnabled /t REG_DWORD /d 1 /f >nul
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /f 2>nul

echo ========== APPLY CHECK (C1: FSO OFF, GameDVR ON) ==========
set "OK=1"
reg query "HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" /v "%GAME_EXE%" 2>nul | find /i "DISABLEDXMAXIMIZEDWINDOWEDMODE" >nul && ( echo [ OK ] FSO = OFF  ^(layer present^) ) || ( echo [FAIL] FSO layer NOT set & set "OK=0" )
reg query "HKCU\System\GameConfigStore" /v GameDVR_Enabled | find "0x1" >nul && ( echo [ OK ] GameDVR_Enabled = 1 ) || ( echo [FAIL] GameDVR_Enabled not 1 & set "OK=0" )
echo ==========================================================
if "%OK%"=="1" ( echo RESULT: ALL APPLIED - reboot, launch, warm up, then: capture.bat C1 1 .. 5 ) else ( echo RESULT: APPLY FAILED - fix before capturing. )
echo NOTE: FSO-off is only real if the capture / fullscreen-report says "Hardware: Legacy Flip". Independent Flip = FSO did NOT engage.
pause
endlocal
