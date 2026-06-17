# Creates standard folder structure used by automation scripts.
# Run once on each VM where the project folder exists.

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot

$paths = @(
    (Join-Path $projectRoot "backups"),
    (Join-Path $projectRoot "baselines"),
    (Join-Path $projectRoot "logs"),
    (Join-Path $projectRoot "logs\maintenance"),
    (Join-Path $projectRoot "evidence"),
    (Join-Path $projectRoot "evidence\reports"),
    (Join-Path $projectRoot "evidence\client-reports"),
    (Join-Path $projectRoot "evidence\packages"),
    (Join-Path $projectRoot "evidence\templates")
)

foreach ($path in $paths) {
    New-Item -Path $path -ItemType Directory -Force | Out-Null
    Write-Host "Ensured: $path" -ForegroundColor Green
}

Write-Host "Lab workspace initialization complete." -ForegroundColor Cyan
