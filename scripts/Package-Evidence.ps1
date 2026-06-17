# Packages latest evidence into a zip file for sharing and portfolio submission.

[CmdletBinding()]
param(
    [Parameter()]
    [string]$EvidenceRoot = ".\evidence",

    [Parameter()]
    [string]$PackageRoot = ".\evidence\packages"
)

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot

if (-not ([System.IO.Path]::IsPathRooted($EvidenceRoot))) {
    $EvidenceRoot = Join-Path $projectRoot $EvidenceRoot
}
if (-not ([System.IO.Path]::IsPathRooted($PackageRoot))) {
    $PackageRoot = Join-Path $projectRoot $PackageRoot
}

$reportsRoot = Join-Path $EvidenceRoot "reports"
$clientReportsRoot = Join-Path $EvidenceRoot "client-reports"
$templatesRoot = Join-Path $EvidenceRoot "templates"
$baselinesRoot = Join-Path $projectRoot "baselines"
$backupsRoot = Join-Path $projectRoot "backups"

New-Item -Path $PackageRoot -ItemType Directory -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$stageRoot = Join-Path $PackageRoot ("atlas-evidence-stage-{0}" -f $timestamp)
New-Item -Path $stageRoot -ItemType Directory -Force | Out-Null

function Copy-LatestFolder {
    param(
        [string]$SourceRoot,
        [string]$DestinationName
    )

    if (-not (Test-Path $SourceRoot)) {
        Write-Host "[WARN] Not found: $SourceRoot" -ForegroundColor Yellow
        return $null
    }

    $latest = Get-ChildItem -Path $SourceRoot -Directory | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $latest) {
        Write-Host "[WARN] No folders under: $SourceRoot" -ForegroundColor Yellow
        return $null
    }

    $dest = Join-Path $stageRoot $DestinationName
    Copy-Item -Path $latest.FullName -Destination $dest -Recurse -Force
    Write-Host "[OK] Included latest: $($latest.FullName)" -ForegroundColor Green
    return $dest
}

$serverEvidencePath = Copy-LatestFolder -SourceRoot $reportsRoot -DestinationName "server-evidence"
$clientEvidencePath = Copy-LatestFolder -SourceRoot $clientReportsRoot -DestinationName "client-evidence"
$baselinePath = Copy-LatestFolder -SourceRoot $baselinesRoot -DestinationName "config-baseline"
$backupPath = Copy-LatestFolder -SourceRoot $backupsRoot -DestinationName "core-backup"

if (Test-Path $templatesRoot) {
    Copy-Item -Path $templatesRoot -Destination (Join-Path $stageRoot "incident-templates") -Recurse -Force
    Write-Host "[OK] Included incident templates" -ForegroundColor Green
}

$summaryPath = Join-Path $stageRoot "package-summary.txt"
@(
    "Atlas Enterprise IT Lab Evidence Package",
    "Created: $(Get-Date)",
    "Server evidence included: $([bool]$serverEvidencePath)",
    "Client evidence included: $([bool]$clientEvidencePath)",
    "Config baseline included: $([bool]$baselinePath)",
    "Core backup included: $([bool]$backupPath)",
    "Templates included: $(Test-Path $templatesRoot)",
    "Stage path: $stageRoot"
) | Set-Content -Path $summaryPath -Encoding UTF8

$zipPath = Join-Path $PackageRoot ("atlas-evidence-{0}.zip" -f $timestamp)
if (Test-Path $zipPath) {
    Remove-Item -Path $zipPath -Force
}

Compress-Archive -Path (Join-Path $stageRoot "*") -DestinationPath $zipPath -Force
Remove-Item -Path $stageRoot -Recurse -Force

Write-Host "Evidence package created: $zipPath" -ForegroundColor Cyan
