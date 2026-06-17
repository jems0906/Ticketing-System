# Executes the standard DC1 post-promotion automation sequence.
# Run on ATLAS-DC1 after AD DS promotion and reboot.

[CmdletBinding()]
param(
    [Parameter()]
    [switch]$IncludeEventLogs,

    [Parameter()]
    [switch]$RegisterWeeklyTasks,

    [Parameter()]
    [int]$RetentionDays = 30
)

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "Running preflight checks..." -ForegroundColor Yellow
& (Join-Path $scriptRoot "Test-LabPreflight.ps1") -Role dc

Write-Host "Executing DC1 post-promotion sequence..." -ForegroundColor Cyan

$deployArgs = @(
    "-CreateAdStructure",
    "-ImportUsers",
    "-ApplyDhcpReservations",
    "-CheckDnsScavenging",
    "-HealthCheck",
    "-ExportBaseline",
    "-BackupCoreServices",
    "-ExportEvidence",
    "-PackageEvidence"
)

if ($IncludeEventLogs) {
    $deployArgs += "-IncludeEventLogs"
}

$deployScript = Join-Path $scriptRoot "Deploy-AtlasLab.ps1"
& $deployScript @deployArgs

if ($RegisterWeeklyTasks) {
    if ($IncludeEventLogs) {
        & $deployScript -RegisterScheduledTasks -RetentionDays $RetentionDays -IncludeEventLogs
    }
    else {
        & $deployScript -RegisterScheduledTasks -RetentionDays $RetentionDays
    }
}

Write-Host "DC1 post-promotion sequence complete." -ForegroundColor Green
