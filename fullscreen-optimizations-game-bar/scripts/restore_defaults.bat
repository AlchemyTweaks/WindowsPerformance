@echo off
REM Run as Administrator. Restores all settings to Windows defaults.
REM ===== EDIT THIS ONE LINE (full path to the game exe) =====
set "GAME_EXE=C:\Path\To\cs2.exe"
REM ==========================================================
echo Restoring defaults: FSO ON, Game Bar/DVR ON, Game Mode ON

reg delete "HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" /v "%GAME_EXE%" /f 2>nul
reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 1 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v AppCaptureEnabled /t REG_DWORD /d 1 /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /f 2>nul
reg add "HKCU\Software\Microsoft\GameBar" /v AutoGameModeEnabled /t REG_DWORD /d 1 /f

echo.
echo Defaults restored. For a bit-exact restore you can also double-click the .reg files in results\_backup\.
pause
