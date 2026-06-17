# Runs a full maintenance cycle for baseline, backup, evidence export, and packaging.
# Run on ATLAS-DC1 in elevated PowerShell.

[CmdletBinding()]
param(
    [Parameter()]
    [switch]$IncludeEventLogs,

    [Parameter()]
    [string]$LogRoot = ".\logs\maintenance"
)

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot

if (-not ([System.IO.Path]::IsPathRooted($LogRoot))) {
    $LogRoot = Join-Path $projectRoot $LogRoot
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
New-Item -Path $LogRoot -ItemType Directory -Force | Out-Null
$logFile = Join-Path $LogRoot ("maintenance-{0}.log" -f $timestamp)

function Invoke-Step {
    param(
        [string]$Name,
        [scriptblock]$Action
    )

    Write-Host "`n=== $Name ===" -ForegroundColor Cyan
    & $Action
    Write-Host "Completed: $Name" -ForegroundColor Green
}

Start-Transcript -Path $logFile -Force | Out-Null

try {
    Write-Host "Atlas maintenance cycle started: $timestamp" -ForegroundColor Yellow

    Invoke-Step -Name "Export configuration baseline" -Action {
        & (Join-Path $scriptRoot "Export-ConfigBaseline.ps1")
    }

    Invoke-Step -Name "Backup core services" -Action {
        & (Join-Path $scriptRoot "Backup-CoreServices.ps1")
    }

    Invoke-Step -Name "Export server evidence" -Action {
        $args = @{}
        if ($IncludeEventLogs) {
            $args["IncludeEventLogs"] = $true
        }

        & (Join-Path $scriptRoot "Export-LabEvidence.ps1") @args
    }

    Invoke-Step -Name "Package evidence bundle" -Action {
        & (Join-Path $scriptRoot "Package-Evidence.ps1")
    }

    Write-Host "Maintenance cycle completed successfully." -ForegroundColor Green
}
catch {
    Write-Host "Maintenance cycle failed: $($_.Exception.Message)" -ForegroundColor Red
    throw
}
finally {
    Stop-Transcript | Out-Null
    Write-Host "Log file: $logFile" -ForegroundColor Yellow
}
