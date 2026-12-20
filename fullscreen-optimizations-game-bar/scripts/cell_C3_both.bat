@echo off
REM [C3 both] FSO OFF (exclusive) + Game Bar/DVR OFF  - v2 auto-detect + apply-check
setlocal
if not exist "%~dp0game_target.bat" ( echo ERROR: run detect_game.ps1 first ^(game open^). & pause & exit /b 1 )
call "%~dp0game_target.bat"
if "%GAME_EXE%"=="" ( echo ERROR: GAME_EXE empty. Re-run detect_game.ps1. & pause & exit /b 1 )
if not exist "%GAME_EXE%" ( echo [FAIL] GAME_EXE path NOT found on disk: & echo        %GAME_EXE% & echo Re-run detect_game.ps1 with the game OPEN in the foreground, then retry. & pause & exit /b 1 )
echo Target exe: %GAME_EXE%
echo Setting C3: FSO OFF, Game Bar/DVR OFF
echo.

reg add "HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" /v "%GAME_EXE%" /t REG_SZ /d "~ DISABLEDXMAXIMIZEDWINDOWEDMODE" /f >nul
reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v AppCaptureEnabled /t REG_DWORD /d 0 /f >nul
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /t REG_DWORD /d 0 /f >nul

echo ========== APPLY CHECK (C3: FSO OFF, GameDVR OFF) ==========
set "OK=1"
reg query "HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" /v "%GAME_EXE%" 2>nul | find /i "DISABLEDXMAXIMIZEDWINDOWEDMODE" >nul && ( echo [ OK ] FSO = OFF  ^(layer present^) ) || ( echo [FAIL] FSO layer NOT set & set "OK=0" )
reg query "HKCU\System\GameConfigStore" /v GameDVR_Enabled | find "0x0" >nul && ( echo [ OK ] GameDVR_Enabled = 0 ) || ( echo [FAIL] GameDVR_Enabled not 0 & set "OK=0" )
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR 2>nul | find "0x0" >nul && ( echo [ OK ] AllowGameDVR = 0 ) || ( echo [FAIL] AllowGameDVR not 0 & set "OK=0" )
echo ==========================================================
if "%OK%"=="1" ( echo RESULT: ALL APPLIED - reboot, launch, warm up, then: capture.bat C3 1 .. 5 ) else ( echo RESULT: APPLY FAILED - fix before capturing. )
echo NOTE: FSO-off is only real if the capture / fullscreen-report says "Hardware: Legacy Flip". Independent Flip = FSO did NOT engage.
pause
endlocal
