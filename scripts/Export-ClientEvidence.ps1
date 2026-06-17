# Exports client-side evidence from a domain-joined workstation.
# Run on ATLAS-CL1 / ATLAS-CL2 as local admin or standard user (best-effort output).

[CmdletBinding()]
param(
    [Parameter()]
    [string]$OutputRoot = ".\evidence\client-reports",

    [Parameter()]
    [string]$DomainName = "atlaslab.local"
)

$ErrorActionPreference = "Continue"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot

if (-not ([System.IO.Path]::IsPathRooted($OutputRoot))) {
    $OutputRoot = Join-Path $projectRoot $OutputRoot
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$hostTag = $env:COMPUTERNAME
$outDir = Join-Path $OutputRoot ("{0}-{1}" -f $hostTag, $timestamp)
New-Item -Path $outDir -ItemType Directory -Force | Out-Null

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

Write-Host "Exporting client evidence to: $outDir" -ForegroundColor Yellow

Save-CommandOutput -FileName "00-hostname.txt" -Description "Hostname" -Command { hostname }
Save-CommandOutput -FileName "01-current-user.txt" -Description "Current user" -Command { whoami }
Save-CommandOutput -FileName "02-user-groups.txt" -Description "User security groups" -Command { whoami /groups }
Save-CommandOutput -FileName "03-ipconfig-all.txt" -Description "IP config" -Command { ipconfig /all }
Save-CommandOutput -FileName "04-route-print.txt" -Description "Route table" -Command { route print }
Save-CommandOutput -FileName "05-nslookup-domain.txt" -Description "NSLookup domain" -Command { nslookup $DomainName }
Save-CommandOutput -FileName "06-dns-resolve-domain.txt" -Description "Resolve domain" -Command { Resolve-DnsName $DomainName }
Save-CommandOutput -FileName "07-dns-resolve-dc1.txt" -Description "Resolve DC" -Command { Resolve-DnsName "atlas-dc1.$DomainName" }
Save-CommandOutput -FileName "08-klist.txt" -Description "Kerberos tickets" -Command { klist }
Save-CommandOutput -FileName "09-gpresult-r.txt" -Description "GPO summary" -Command { gpresult /r }

$gpHtml = Join-Path $outDir "10-gpresult.html"
try {
    gpresult /h $gpHtml /f | Out-Null
    Write-Host "[OK] GPO HTML report -> $gpHtml" -ForegroundColor Green
}
catch {
    "ERROR: $($_.Exception.Message)" | Set-Content -Path (Join-Path $outDir "10-gpresult-error.txt") -Encoding UTF8
    Write-Host "[WARN] GPO HTML report failed" -ForegroundColor Yellow
}

Save-CommandOutput -FileName "11-mapped-drives.txt" -Description "Mapped drives" -Command { net use }
Save-CommandOutput -FileName "12-printers.txt" -Description "Client printers" -Command { Get-Printer }
Save-CommandOutput -FileName "13-ping-dc1.txt" -Description "Ping DC" -Command { ping -n 4 atlas-dc1.$DomainName }
Save-CommandOutput -FileName "14-ping-fs1.txt" -Description "Ping FS" -Command { ping -n 4 atlas-fs1.$DomainName }

$manifest = Join-Path $outDir "manifest.txt"
@(
    "Atlas Client Evidence Export",
    "Timestamp: $timestamp",
    "Host: $hostTag",
    "User: $env:USERDOMAIN\$env:USERNAME",
    "Domain target: $DomainName",
    "Output path: $outDir"
) | Set-Content -Path $manifest -Encoding UTF8

Write-Host "Client evidence export completed." -ForegroundColor Cyan
Write-Host "Output folder: $outDir" -ForegroundColor Cyan
