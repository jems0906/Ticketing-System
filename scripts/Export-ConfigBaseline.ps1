# Exports configuration baseline snapshots for operational drift checks.
# Run on ATLAS-DC1 in elevated PowerShell.

[CmdletBinding()]
param(
    [Parameter()]
    [string]$OutputRoot = ".\baselines"
)

$ErrorActionPreference = "Continue"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot

if (-not ([System.IO.Path]::IsPathRooted($OutputRoot))) {
    $OutputRoot = Join-Path $projectRoot $OutputRoot
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$outDir = Join-Path $OutputRoot $timestamp
New-Item -Path $outDir -ItemType Directory -Force | Out-Null

function Save-Output {
    param(
        [string]$FileName,
        [scriptblock]$Command
    )

    $path = Join-Path $outDir $FileName
    try {
        & $Command | Out-String | Set-Content -Path $path -Encoding UTF8
        Write-Host "[OK] $FileName" -ForegroundColor Green
    }
    catch {
        "ERROR: $($_.Exception.Message)" | Set-Content -Path $path -Encoding UTF8
        Write-Host "[WARN] $FileName" -ForegroundColor Yellow
    }
}

Write-Host "Exporting baseline to: $outDir" -ForegroundColor Yellow

Save-Output -FileName "01-host-and-os.txt" -Command { systeminfo }
Save-Output -FileName "02-installed-features.txt" -Command {
    Get-WindowsFeature | Where-Object { $_.InstallState -eq "Installed" } | Select-Object Name, DisplayName
}
Save-Output -FileName "03-service-states.txt" -Command {
    Get-Service DNS, DHCPServer, DFS, Spooler, NTDS -ErrorAction SilentlyContinue | Select-Object Name, Status, StartType
}
Save-Output -FileName "04-network-config.txt" -Command { Get-NetIPConfiguration }
Save-Output -FileName "05-dns-client-config.txt" -Command { Get-DnsClientServerAddress -AddressFamily IPv4 }
Save-Output -FileName "06-dhcp-scopes.txt" -Command { Get-DhcpServerv4Scope }
Save-Output -FileName "07-dhcp-options.txt" -Command { Get-DhcpServerv4OptionValue -ScopeId 10.20.30.0 }
Save-Output -FileName "08-dhcp-reservations.txt" -Command { Get-DhcpServerv4Reservation -ScopeId 10.20.30.0 }
Save-Output -FileName "09-dns-zones.txt" -Command { Get-DnsServerZone }
Save-Output -FileName "10-dns-aging.txt" -Command { Get-DnsServerScavenging }
Save-Output -FileName "11-gpo-list.txt" -Command {
    Import-Module GroupPolicy -ErrorAction Stop
    Get-GPO -All | Select-Object DisplayName, Id, GpoStatus, CreationTime, ModificationTime
}
Save-Output -FileName "12-dfs-roots.txt" -Command { Get-DfsnRoot }
Save-Output -FileName "13-printers.txt" -Command { Get-Printer }

$manifest = Join-Path $outDir "manifest.txt"
@(
    "Atlas configuration baseline",
    "Timestamp: $timestamp",
    "Host: $env:COMPUTERNAME",
    "Path: $outDir"
) | Set-Content -Path $manifest -Encoding UTF8

Write-Host "Baseline export complete." -ForegroundColor Green
Write-Host "Artifacts: $outDir" -ForegroundColor Green
