# Cleans old artifacts based on retention policy.
# Run on ATLAS-DC1 in elevated PowerShell.

[CmdletBinding()]
param(
    [Parameter()]
    [int]$RetentionDays = 30
)

$ErrorActionPreference = "Continue"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot
$cutoff = (Get-Date).AddDays(-$RetentionDays)

$targets = @(
    (Join-Path $projectRoot "backups"),
    (Join-Path $projectRoot "baselines"),
    (Join-Path $projectRoot "evidence\reports"),
    (Join-Path $projectRoot "evidence\client-reports"),
    (Join-Path $projectRoot "evidence\packages"),
    (Join-Path $projectRoot "logs\maintenance")
)

function Remove-OldItems {
    param(
        [string]$Path
    )

    if (-not (Test-Path $Path)) {
        Write-Host "[SKIP] Missing path: $Path" -ForegroundColor DarkYellow
        return
    }

    Write-Host "`nChecking retention path: $Path" -ForegroundColor Cyan

    # Remove old directories
    $oldDirs = Get-ChildItem -Path $Path -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -lt $cutoff }

    foreach ($dir in $oldDirs) {
        try {
            Remove-Item -Path $dir.FullName -Recurse -Force
            Write-Host "[REMOVED] $($dir.FullName)" -ForegroundColor Green
        }
        catch {
            Write-Host "[WARN] Could not remove $($dir.FullName): $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }

    # Remove old files in package/log roots
    $oldFiles = Get-ChildItem -Path $Path -File -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -lt $cutoff }

    foreach ($file in $oldFiles) {
        try {
            Remove-Item -Path $file.FullName -Force
            Write-Host "[REMOVED] $($file.FullName)" -ForegroundColor Green
        }
        catch {
            Write-Host "[WARN] Could not remove $($file.FullName): $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }
}

Write-Host "Retention cleanup started. RetentionDays=$RetentionDays, Cutoff=$cutoff" -ForegroundColor Yellow

foreach ($target in $targets) {
    Remove-OldItems -Path $target
}

Write-Host "Retention cleanup complete." -ForegroundColor Green
