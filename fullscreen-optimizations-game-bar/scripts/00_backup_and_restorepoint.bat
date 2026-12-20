@echo off
REM Run as Administrator. Creates a restore point and exports the registry keys we touch.
REM The .reg exports are the reliable revert (restore point may be skipped if one was made in the last 24h).

echo Creating system restore point (may be skipped by Windows frequency limit)...
powershell -NoProfile -Command "try { Checkpoint-Computer -Description 'AlchemyFSO_GameBar_test' -RestorePointType 'MODIFY_SETTINGS' } catch { Write-Host 'Restore point skipped:' $_.Exception.Message }"

set "BK=%~dp0..\results\_backup"
if not exist "%BK%" mkdir "%BK%"

echo Exporting registry keys to %BK% ...
reg export "HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" "%BK%\Layers.reg" /y 2>nul
reg export "HKCU\System\GameConfigStore" "%BK%\GameConfigStore.reg" /y 2>nul
reg export "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" "%BK%\GameDVR_HKCU.reg" /y 2>nul
reg export "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" "%BK%\GameDVR_Policy.reg" /y 2>nul

echo.
echo Done. Backups saved in %BK%
echo To fully restore later: run restore_defaults.bat, or double-click the .reg files here.
pause
