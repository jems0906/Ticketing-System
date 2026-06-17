# Executes client-side validation and evidence collection.
# Run on ATLAS-CL1 and ATLAS-CL2.

[CmdletBinding()]
param(
    [Parameter()]
    [switch]$RunDnsDrill,

    [Parameter()]
    [switch]$RunDhcpDrill,

    [Parameter()]
    [switch]$RollbackDrill
)

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$deployScript = Join-Path $scriptRoot "Deploy-AtlasLab.ps1"

Write-Host "Running client preflight checks..." -ForegroundColor Yellow
& (Join-Path $scriptRoot "Test-LabPreflight.ps1") -Role client

if ($RunDnsDrill) {
    & $deployScript -RunDnsDhcpDrill -InjectDnsMisconfig
}

if ($RunDhcpDrill) {
    & $deployScript -RunDnsDhcpDrill -InjectDhcpLeaseIssue
}

if ($RollbackDrill) {
    & $deployScript -RollbackDnsDhcpDrill
}

& $deployScript -ExportClientEvidence

Write-Host "Client validation complete." -ForegroundColor Green
