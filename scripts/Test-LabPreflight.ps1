# Preflight validation for Atlas lab execution scripts.
# Run on any node (DC/server/client) before executing role-specific scripts.

[CmdletBinding()]
param(
    [Parameter()]
    [ValidateSet("dc", "client", "any")]
    [string]$Role = "any"
)

$ErrorActionPreference = "Continue"

function Write-Check {
    param(
        [string]$Name,
        [bool]$Passed,
        [string]$Detail
    )

    if ($Passed) {
        Write-Host "[PASS] $Name - $Detail" -ForegroundColor Green
    }
    else {
        Write-Host "[FAIL] $Name - $Detail" -ForegroundColor Red
    }
}

$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
Write-Check -Name "Administrator session" -Passed $isAdmin -Detail (if ($isAdmin) { "Elevated" } else { "Not elevated" })

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot
Write-Check -Name "Project root" -Passed (Test-Path $projectRoot) -Detail $projectRoot

$requiredPaths = @(
    (Join-Path $projectRoot "docs"),
    (Join-Path $projectRoot "scripts"),
    (Join-Path $projectRoot "data"),
    (Join-Path $projectRoot "evidence")
)

foreach ($path in $requiredPaths) {
    Write-Check -Name "Path exists" -Passed (Test-Path $path) -Detail $path
}

$commonCmdlets = @("Get-Service", "Resolve-DnsName", "Get-NetIPConfiguration")
foreach ($cmd in $commonCmdlets) {
    $exists = [bool](Get-Command $cmd -ErrorAction SilentlyContinue)
    Write-Check -Name "Cmdlet $cmd" -Passed $exists -Detail (if ($exists) { "Available" } else { "Missing" })
}

if ($Role -in @("dc", "any")) {
    $dcCmdlets = @(
        "Get-ADDomain",
        "Get-DhcpServerv4Scope",
        "Get-DnsServerZone",
        "Get-DfsnRoot",
        "Get-Printer",
        "Backup-GPO"
    )

    foreach ($cmd in $dcCmdlets) {
        $exists = [bool](Get-Command $cmd -ErrorAction SilentlyContinue)
        Write-Check -Name "DC cmdlet $cmd" -Passed $exists -Detail (if ($exists) { "Available" } else { "Missing" })
    }
}

if ($Role -in @("client", "any")) {
    $clientCmdlets = @("gpresult", "klist", "nslookup")
    foreach ($cmd in $clientCmdlets) {
        $exists = [bool](Get-Command $cmd -ErrorAction SilentlyContinue)
        Write-Check -Name "Client command $cmd" -Passed $exists -Detail (if ($exists) { "Available" } else { "Missing" })
    }
}

Write-Host "Preflight complete for role: $Role" -ForegroundColor Cyan
