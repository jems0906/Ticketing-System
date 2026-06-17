# Runs a no-VM workflow that packages simulated artifacts and marks runtime as pending.
# Use this when ATLAS-DC1 / client VMs are not available.

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

$sessionRoot = Join-Path $projectRoot ("evidence\reports\no-vm-{0}" -f $timestamp)
New-Item -Path $sessionRoot -ItemType Directory -Force | Out-Null

# Ensure standard folder structure exists.
& (Join-Path $scriptRoot "Initialize-LabWorkspace.ps1")

# Copy simulated incident reports into this no-VM session folder.
$simulatedReports = @(
    "simulated-scenario-1-user-login.md",
    "simulated-scenario-2-dns-resolution.md",
    "simulated-scenario-3-dhcp-ip-issue.md",
    "simulated-scenario-4-permissions.md"
)

$sourceReportsRoot = Join-Path $projectRoot "evidence\reports"
foreach ($report in $simulatedReports) {
    $sourcePath = Join-Path $sourceReportsRoot $report
    if (Test-Path $sourcePath) {
        Copy-Item -Path $sourcePath -Destination (Join-Path $sessionRoot $report) -Force
    }
}

$summaryPath = Join-Path $sessionRoot "no-vm-summary.md"
@(
    "# No-VM Execution Summary",
    "",
    "Date: $(Get-Date)",
    "Host: $env:COMPUTERNAME",
    "Mode: Build Complete / Runtime Pending",
    "",
    "## Completed in this run",
    "- Workspace initialized",
    "- Simulated incident reports copied to session folder",
    "- Runtime remains pending until VM/cloud execution",
    "",
    "## Next required runtime docs",
    "- docs/12-runtime-pending-checklist.md",
    "- docs/07-validation-checklist.md",
    "- docs/13-project-status-board.md",
    "",
    "## Next command when VMs are available",
    ".\\scripts\\Run-DC1-PostPromotion.ps1 -IncludeEventLogs -RegisterWeeklyTasks -RetentionDays 30"
) | Set-Content -Path $summaryPath -Encoding UTF8

# Package available artifacts.
& (Join-Path $scriptRoot "Package-Evidence.ps1")

$latestPackage = Get-ChildItem -Path (Join-Path $projectRoot "evidence\packages") -Filter "atlas-evidence-*.zip" -File |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

$artifactList = @($sessionRoot)
if ($latestPackage) {
    $artifactList += $latestPackage.FullName
}

& (Join-Path $scriptRoot "Add-ExecutionHistoryEntry.ps1") `
    -Mode "No-VM" `
    -SessionLabel "No-VM Session" `
    -Command "PowerShell -ExecutionPolicy Bypass -File .\\scripts\\Run-NoVM-Mode.ps1" `
    -Result "Success" `
    -ExitCode 0 `
    -Artifacts $artifactList `
    -Notes @("Runtime remains pending until VM/cloud validation is completed.")

if ($latestPackage) {
    try {
        & (Join-Path $scriptRoot "Sync-LatestNoVmRun.ps1") `
            -SessionPath $sessionRoot `
            -PackagePath $latestPackage.FullName
    }
    catch {
        Write-Warning ("Latest-run doc sync failed: {0}" -f $_.Exception.Message)
    }
}

Write-Host "No-VM workflow complete." -ForegroundColor Green
Write-Host "Session folder: $sessionRoot" -ForegroundColor Cyan
