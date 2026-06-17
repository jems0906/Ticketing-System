# Exports lab evidence artifacts for portfolio/reporting.
# Run on ATLAS-DC1 with administrative privileges.

[CmdletBinding()]
param(
    [Parameter()]
    [string]$OutputRoot = ".\evidence\reports",

    [Parameter()]
    [string]$DomainName = "atlaslab.local",

    [Parameter()]
    [switch]$IncludeEventLogs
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

function Write-Section {
    param([string]$Name)
    Write-Host "`n=== $Name ===" -ForegroundColor Cyan
}

function Save-CommandOutput {
    param(
        [string]$FileName,
        [scriptblock]$Command,
        [string]$Description
    )

    $path = Join-Path $outDir $FileName
    try {
        & $Command | Out-String | Set-Content -Path $path -Encoding UTF8
        Write-Host "[OK] $Description -> $path" -ForegroundColor Green
    }
    catch {
        "ERROR: $($_.Exception.Message)" | Set-Content -Path $path -Encoding UTF8
        Write-Host "[WARN] $Description failed -> $path" -ForegroundColor Yellow
    }
}

Write-Host "Exporting Atlas lab evidence to: $outDir" -ForegroundColor Yellow

Write-Section -Name "Host and Domain Baseline"
Save-CommandOutput -FileName "00-hostname.txt" -Description "Hostname" -Command { hostname }
Save-CommandOutput -FileName "01-ipconfig-all.txt" -Description "IP configuration" -Command { ipconfig /all }
Save-CommandOutput -FileName "02-systeminfo.txt" -Description "System info" -Command { systeminfo }

Write-Section -Name "AD Evidence"
Save-CommandOutput -FileName "10-ad-domain.txt" -Description "AD domain details" -Command {
    Import-Module ActiveDirectory -ErrorAction Stop
    Get-ADDomain
}
Save-CommandOutput -FileName "11-ad-forest.txt" -Description "AD forest details" -Command {
    Import-Module ActiveDirectory -ErrorAction Stop
    Get-ADForest
}
Save-CommandOutput -FileName "12-ad-ous.txt" -Description "Atlas OUs" -Command {
    Import-Module ActiveDirectory -ErrorAction Stop
    Get-ADOrganizationalUnit -Filter * -SearchBase "OU=Atlas,DC=atlaslab,DC=local" | Select-Object Name, DistinguishedName
}
Save-CommandOutput -FileName "13-ad-groups.txt" -Description "Security groups" -Command {
    Import-Module ActiveDirectory -ErrorAction Stop
    Get-ADGroup -Filter "Name -like 'GG_*' -or Name -like 'DLG_*'" | Select-Object Name, GroupScope, DistinguishedName
}
Save-CommandOutput -FileName "14-ad-users.txt" -Description "Department users" -Command {
    Import-Module ActiveDirectory -ErrorAction Stop
    Get-ADUser -Filter * -SearchBase "OU=Users,OU=Atlas,DC=atlaslab,DC=local" -Properties Department, Enabled | Select-Object SamAccountName, Name, Department, Enabled
}

Write-Section -Name "DNS Evidence"
Save-CommandOutput -FileName "20-dns-service.txt" -Description "DNS service state" -Command { Get-Service DNS }
Save-CommandOutput -FileName "21-dns-zones.txt" -Description "DNS zones" -Command { Get-DnsServerZone }
Save-CommandOutput -FileName "22-dns-resolve-domain.txt" -Description "Domain resolution" -Command { Resolve-DnsName $DomainName }
Save-CommandOutput -FileName "23-dns-resolve-dc1.txt" -Description "DC host resolution" -Command { Resolve-DnsName "atlas-dc1.$DomainName" }
Save-CommandOutput -FileName "24-dns-resolve-fs1.txt" -Description "File server host resolution" -Command { Resolve-DnsName "atlas-fs1.$DomainName" }

Write-Section -Name "DHCP Evidence"
Save-CommandOutput -FileName "30-dhcp-service.txt" -Description "DHCP service state" -Command { Get-Service DHCPServer }
Save-CommandOutput -FileName "31-dhcp-scopes.txt" -Description "DHCP scopes" -Command { Get-DhcpServerv4Scope }
Save-CommandOutput -FileName "32-dhcp-leases.txt" -Description "DHCP leases" -Command { Get-DhcpServerv4Lease -ScopeId 10.20.30.0 }
Save-CommandOutput -FileName "33-dhcp-options.txt" -Description "DHCP scope options" -Command { Get-DhcpServerv4OptionValue -ScopeId 10.20.30.0 }

Write-Section -Name "DFS and Print Evidence"
Save-CommandOutput -FileName "40-dfs-service.txt" -Description "DFS service state" -Command { Get-Service DFS }
Save-CommandOutput -FileName "41-dfs-namespaces.txt" -Description "DFS namespaces" -Command { Get-DfsnRoot }
Save-CommandOutput -FileName "42-dfs-folders.txt" -Description "DFS folders" -Command { Get-DfsnFolder -Path "\\atlaslab.local\Departments\*" }
Save-CommandOutput -FileName "43-printers.txt" -Description "Printer queues" -Command { Get-Printer }
Save-CommandOutput -FileName "44-print-service.txt" -Description "Print spooler service" -Command { Get-Service Spooler }

Write-Section -Name "Group Policy Evidence"
$gpTextPath = Join-Path $outDir "50-gpresult.txt"
$gpHtmlPath = Join-Path $outDir "51-gpresult.html"

try {
    gpresult /r > $gpTextPath
    Write-Host "[OK] GPO text result -> $gpTextPath" -ForegroundColor Green
}
catch {
    "ERROR: $($_.Exception.Message)" | Set-Content -Path $gpTextPath -Encoding UTF8
    Write-Host "[WARN] GPO text result failed -> $gpTextPath" -ForegroundColor Yellow
}

try {
    gpresult /h $gpHtmlPath /f | Out-Null
    Write-Host "[OK] GPO HTML report -> $gpHtmlPath" -ForegroundColor Green
}
catch {
    "ERROR: $($_.Exception.Message)" | Set-Content -Path (Join-Path $outDir "51-gpresult-error.txt") -Encoding UTF8
    Write-Host "[WARN] GPO HTML report failed" -ForegroundColor Yellow
}

if ($IncludeEventLogs) {
    Write-Section -Name "Event Logs (Optional)"
    Save-CommandOutput -FileName "60-events-system-last200.txt" -Description "System log last 200" -Command {
        Get-WinEvent -LogName System -MaxEvents 200 | Select-Object TimeCreated, Id, LevelDisplayName, ProviderName, Message
    }
    Save-CommandOutput -FileName "61-events-security-last200.txt" -Description "Security log last 200" -Command {
        Get-WinEvent -LogName Security -MaxEvents 200 | Select-Object TimeCreated, Id, LevelDisplayName, ProviderName, Message
    }
}

$manifest = Join-Path $outDir "manifest.txt"
@(
    "Atlas Enterprise IT Lab Evidence Export",
    "Timestamp: $timestamp",
    "Host: $env:COMPUTERNAME",
    "Domain target: $DomainName",
    "Output path: $outDir"
) | Set-Content -Path $manifest -Encoding UTF8

Write-Host "`nEvidence export completed." -ForegroundColor Cyan
Write-Host "Output folder: $outDir" -ForegroundColor Cyan
