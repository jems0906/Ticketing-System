# Registers scheduled tasks for Atlas maintenance and cleanup.
# Run on ATLAS-DC1 in elevated PowerShell.

[CmdletBinding()]
param(
    [Parameter()]
    [string]$TaskPrefix = "AtlasLab",

    [Parameter()]
    [string]$WeeklyDay = "Sunday",

    [Parameter()]
    [string]$MaintenanceTime = "02:00",

    [Parameter()]
    [string]$CleanupTime = "03:00",

    [Parameter()]
    [int]$RetentionDays = 30,

    [Parameter()]
    [switch]$IncludeEventLogs,

    [Parameter()]
    [switch]$Unregister
)

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

$maintenanceTaskName = "{0}-WeeklyMaintenance" -f $TaskPrefix
$cleanupTaskName = "{0}-WeeklyCleanup" -f $TaskPrefix

if ($Unregister) {
    Unregister-ScheduledTask -TaskName $maintenanceTaskName -Confirm:$false -ErrorAction SilentlyContinue
    Unregister-ScheduledTask -TaskName $cleanupTaskName -Confirm:$false -ErrorAction SilentlyContinue
    Write-Host "Removed scheduled tasks (if present): $maintenanceTaskName, $cleanupTaskName" -ForegroundColor Yellow
    return
}

$maintenanceScript = Join-Path $scriptRoot "Invoke-MaintenanceCycle.ps1"
$cleanupScript = Join-Path $scriptRoot "Invoke-RetentionCleanup.ps1"

$maintenanceArgs = "-NoProfile -ExecutionPolicy Bypass -File `"$maintenanceScript`""
if ($IncludeEventLogs) {
    $maintenanceArgs += " -IncludeEventLogs"
}

$cleanupArgs = "-NoProfile -ExecutionPolicy Bypass -File `"$cleanupScript`" -RetentionDays $RetentionDays"

$maintenanceAction = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument $maintenanceArgs
$cleanupAction = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument $cleanupArgs

$maintenanceTrigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek $WeeklyDay -At $MaintenanceTime
$cleanupTrigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek $WeeklyDay -At $CleanupTime

$principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -RunLevel Highest -LogonType ServiceAccount
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries

Register-ScheduledTask -TaskName $maintenanceTaskName -Action $maintenanceAction -Trigger $maintenanceTrigger -Principal $principal -Settings $settings -Force | Out-Null
Register-ScheduledTask -TaskName $cleanupTaskName -Action $cleanupAction -Trigger $cleanupTrigger -Principal $principal -Settings $settings -Force | Out-Null

Write-Host "Scheduled tasks registered:" -ForegroundColor Green
Write-Host "- $maintenanceTaskName ($WeeklyDay $MaintenanceTime)" -ForegroundColor Green
Write-Host "- $cleanupTaskName ($WeeklyDay $CleanupTime, retention $RetentionDays days)" -ForegroundColor Green
