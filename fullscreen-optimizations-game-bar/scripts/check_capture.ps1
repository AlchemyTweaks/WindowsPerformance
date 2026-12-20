<#
  check_capture.ps1  -  post-capture sanity check (called by capture.bat)
  Reports frames, the captured process, and the dominant PresentMode,
  and WARNS on 0 rows, a process mismatch, or a Composed (borderless) present path.
  Usage:  powershell -File check_capture.ps1 -Csv "<path>.csv" -Proc cs2.exe
#>
param([string]$Csv, [string]$Proc)

if (-not (Test-Path $Csv)) { Write-Host "  WARNING: CSV not found: $Csv" -ForegroundColor Red; exit 1 }

$r = Import-Csv $Csv
if (-not $r -or $r.Count -eq 0) { Write-Host "  WARNING: 0 rows captured - capture FAILED" -ForegroundColor Red; exit 1 }

$cols  = $r[0].psobject.Properties.Name
$pmCol = $cols | Where-Object { $_ -match 'PresentMode' } | Select-Object -First 1
$apCol = $cols | Where-Object { $_ -match '^Application$' -or $_ -match 'ProcessName' } | Select-Object -First 1

Write-Host ("  frames captured : {0}" -f $r.Count)

if ($apCol) {
    $apps = $r.$apCol | Select-Object -Unique
    Write-Host ("  process in CSV  : {0}" -f ($apps -join ', '))
    $base = $Proc -replace '\.exe$',''
    if (-not ($apps | Where-Object { $_ -match [regex]::Escape($base) })) {
        Write-Host "  WARNING: captured process does not match $Proc" -ForegroundColor Red
    }
}

if ($pmCol) {
    $g = $r | Group-Object $pmCol | Sort-Object Count -Descending
    Write-Host ("  dominant PresentMode : {0}  ({1}/{2})" -f $g[0].Name, $g[0].Count, $r.Count)
    if ($g[0].Name -match 'Composed') {
        Write-Host "  WARNING: Composed = DWM compositing (borderless). FSO A/B INVALID for this run - redo." -ForegroundColor Red
    }
}
