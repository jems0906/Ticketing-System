# Creates backup artifacts for core lab services.
# Run on ATLAS-DC1 in elevated PowerShell.

[CmdletBinding()]
param(
    [Parameter()]
    [string]$OutputRoot = ".\backups"
)

$ErrorActionPreference = "Continue"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot

if (-not ([System.IO.Path]::IsPathRooted($OutputRoot))) {
    $OutputRoot = Join-Path $projectRoot $OutputRoot
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupRoot = Join-Path $OutputRoot $timestamp
$gpoBackupPath = Join-Path $backupRoot "gpo"
$dhcpBackupPath = Join-Path $backupRoot "dhcp"
$dnsBackupPath = Join-Path $backupRoot "dns"
$adBackupPath = Join-Path $backupRoot "ad"

New-Item -Path $gpoBackupPath -ItemType Directory -Force | Out-Null
New-Item -Path $dhcpBackupPath -ItemType Directory -Force | Out-Null
New-Item -Path $dnsBackupPath -ItemType Directory -Force | Out-Null
New-Item -Path $adBackupPath -ItemType Directory -Force | Out-Null

function Write-Step {
    param([string]$Message)
    Write-Host "`n=== $Message ===" -ForegroundColor Cyan
}

function Safe-Run {
    param(
        [string]$Name,
        [scriptblock]$Action
    )

    try {
        & $Action
        Write-Host "[OK] $Name" -ForegroundColor Green
    }
    catch {
        Write-Host "[WARN] $Name failed: $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

Write-Host "Backup root: $backupRoot" -ForegroundColor Yellow

Write-Step "Group Policy backup"
Safe-Run -Name "Backup all GPOs" -Action {
    Import-Module GroupPolicy -ErrorAction Stop
    Backup-GPO -All -Path $gpoBackupPath | Out-Null
}

Write-Step "DHCP backup"
Safe-Run -Name "Export DHCP server" -Action {
    $dhcpFile = Join-Path $dhcpBackupPath "dhcp-export.xml"
    Export-DhcpServer -File $dhcpFile -Leases -Force
}

Write-Step "DNS backup"
Safe-Run -Name "Export DNS zones and records" -Action {
    $zones = Get-DnsServerZone | Where-Object { -not $_.IsAutoCreated }

    foreach ($zone in $zones) {
        $zoneNameSafe = $zone.ZoneName.Replace(".", "_")
        $zoneFile = Join-Path $dnsBackupPath ("records_{0}.txt" -f $zoneNameSafe)

        Get-DnsServerResourceRecord -ZoneName $zone.ZoneName |
            Select-Object HostName, RecordType, Timestamp, RecordData |
            Format-Table -AutoSize |
            Out-String |
            Set-Content -Path $zoneFile -Encoding UTF8
    }
}

Write-Step "AD object snapshots"
Safe-Run -Name "Export AD users/groups/OUs" -Action {
    Import-Module ActiveDirectory -ErrorAction Stop

    Get-ADUser -Filter * -Properties DisplayName, Department, Enabled, UserPrincipalName |
        Select-Object SamAccountName, DisplayName, Department, Enabled, UserPrincipalName |
        Export-Csv -Path (Join-Path $adBackupPath "ad-users.csv") -NoTypeInformation -Encoding UTF8

    Get-ADGroup -Filter * -Properties GroupScope, GroupCategory |
        Select-Object Name, GroupScope, GroupCategory, DistinguishedName |
        Export-Csv -Path (Join-Path $adBackupPath "ad-groups.csv") -NoTypeInformation -Encoding UTF8

    Get-ADOrganizationalUnit -Filter * |
        Select-Object Name, DistinguishedName |
        Export-Csv -Path (Join-Path $adBackupPath "ad-ous.csv") -NoTypeInformation -Encoding UTF8
}

Write-Step "Service status snapshot"
Safe-Run -Name "Export critical service states" -Action {
    Get-Service DNS, DHCPServer, DFS, Spooler, NTDS -ErrorAction SilentlyContinue |
        Select-Object Name, DisplayName, Status, StartType |
        Export-Csv -Path (Join-Path $backupRoot "service-status.csv") -NoTypeInformation -Encoding UTF8
}

$manifest = Join-Path $backupRoot "manifest.txt"
@(
    "Atlas core services backup",
    "Timestamp: $timestamp",
    "Host: $env:COMPUTERNAME",
    "BackupRoot: $backupRoot",
    "Contains: GPO, DHCP, DNS records, AD snapshots, service status"
) | Set-Content -Path $manifest -Encoding UTF8

Write-Host "`nBackup complete." -ForegroundColor Green
Write-Host "Artifacts: $backupRoot" -ForegroundColor Green
