<#
  detect_game.ps1  -  Alchemy measurement harness v2
  Finds the game process and writes its EXACT running exe path to game_target.bat,
  so the FSO registry key and PresentMon capture can never key off a wrong/stale path.

  Usage:
    powershell -ExecutionPolicy Bypass -File detect_game.ps1            (auto: alt-tab into the game)
    powershell -ExecutionPolicy Bypass -File detect_game.ps1 -Name cs2  (force by process name)

  Output: game_target.bat  (two lines: set "GAME_PROC=..."  and  set "GAME_EXE=...")
#>
param(
    [string]$Name = ""
)

$ErrorActionPreference = "Stop"
$outFile = Join-Path $PSScriptRoot "game_target.bat"

function Write-Target($procName, $exePath) {
    if (-not (Test-Path -LiteralPath $exePath)) {
        Write-Host "ERROR: resolved exe path does not exist on disk - NOT writing game_target.bat:" -ForegroundColor Red
        Write-Host "       $exePath" -ForegroundColor Red
        Write-Host "       Launch the real game and re-run detect_game.ps1." -ForegroundColor Red
        exit 1
    }
    "set `"GAME_PROC=$procName`"`r`nset `"GAME_EXE=$exePath`"" | Set-Content -Path $outFile -Encoding ASCII
    Write-Host ""
    Write-Host "  GAME_PROC = $procName"
    Write-Host "  GAME_EXE  = $exePath"
    Write-Host "  folder    = $(Split-Path -Parent $exePath)   (eyeball this - is it the right Steam library?)"
    Write-Host "  (path verified to exist on disk)"
    Write-Host ""
    Write-Host "  Wrote $outFile"
    Write-Host "  All cell_*.bat and capture.bat will now use this exact path."
}

# --- Path 1: forced by name ---------------------------------------------------
if ($Name -ne "") {
    $n = $Name -replace '\.exe$',''
    $p = Get-Process -Name $n -ErrorAction SilentlyContinue | Where-Object { $_.Path } | Select-Object -First 1
    if (-not $p) { Write-Host "ERROR: no running process '$n' with a readable path. Launch the game first." -ForegroundColor Red; exit 1 }
    Write-Target ("{0}.exe" -f $n) $p.Path
    exit 0
}

# --- Path 2: auto, from the foreground window --------------------------------
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class FG {
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint pid);
}
"@

Write-Host ""
Write-Host "  Alt-Tab INTO THE GAME now (fullscreen). Detecting the foreground window in:" -ForegroundColor Cyan
foreach ($s in 5,4,3,2,1) { Write-Host "    $s..." ; Start-Sleep -Seconds 1 }

$hwnd = [FG]::GetForegroundWindow()
$pid2 = 0
[void][FG]::GetWindowThreadProcessId($hwnd, [ref]$pid2)
if ($pid2 -eq 0) { Write-Host "ERROR: could not read the foreground window." -ForegroundColor Red; exit 1 }

$proc = Get-Process -Id $pid2 -ErrorAction SilentlyContinue
if (-not $proc -or -not $proc.Path) { Write-Host "ERROR: foreground process has no readable path (run as the same user)." -ForegroundColor Red; exit 1 }

$bad = @("explorer","powershell","pwsh","cmd","conhost","WindowsTerminal","dwm","ApplicationFrameHost","SearchHost")
if ($bad -contains $proc.ProcessName) {
    Write-Host "WARNING: foreground was '$($proc.ProcessName)', not a game. Alt-tab into the game and re-run," -ForegroundColor Yellow
    Write-Host "         or use:  detect_game.ps1 -Name <gameexe>" -ForegroundColor Yellow
    exit 1
}

Write-Target ("{0}.exe" -f $proc.ProcessName) $proc.Path
exit 0
