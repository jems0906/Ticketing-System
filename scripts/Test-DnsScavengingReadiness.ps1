# Reviews DNS scavenging/aging settings and reports potential stale records.
# Run on ATLAS-DC1 in elevated PowerShell.

[CmdletBinding()]
param(
    [Parameter()]
    [string]$ZoneName = "atlaslab.local",

    [Parameter()]
    [int]$StaleDays = 14
)

$ErrorActionPreference = "Continue"

$cutoff = (Get-Date).AddDays(-$StaleDays)
Write-Host "Checking DNS scavenging readiness for zone $ZoneName" -ForegroundColor Cyan
Write-Host "Stale record cutoff: $cutoff" -ForegroundColor Yellow

try {
    $serverAging = Get-DnsServerScavenging
    Write-Host "Server scavenging enabled: $($serverAging.ScavengingState)" -ForegroundColor Green
}
catch {
    Write-Host "Could not read server scavenging settings: $($_.Exception.Message)" -ForegroundColor Red
}

try {
    $zoneAging = Get-DnsServerZoneAging -Name $ZoneName
    Write-Host "Zone aging enabled: $($zoneAging.AgingEnabled)" -ForegroundColor Green
    Write-Host "No-refresh interval: $($zoneAging.NoRefreshInterval)" -ForegroundColor Green
    Write-Host "Refresh interval: $($zoneAging.RefreshInterval)" -ForegroundColor Green
}
catch {
    Write-Host "Could not read zone aging settings: $($_.Exception.Message)" -ForegroundColor Red
}

try {
    $records = Get-DnsServerResourceRecord -ZoneName $ZoneName -RRType A -ErrorAction Stop

    $stale = foreach ($record in $records) {
        if ($record.Timestamp -and $record.Timestamp -ne [datetime]::MinValue -and $record.Timestamp -lt $cutoff) {
            [pscustomobject]@{
                HostName = $record.HostName
                RecordData = $record.RecordData.IPv4Address
                Timestamp = $record.Timestamp
            }
        }
    }

    if ($stale -and $stale.Count -gt 0) {
        Write-Host "Potential stale A records found: $($stale.Count)" -ForegroundColor Yellow
        $stale | Sort-Object Timestamp | Format-Table -AutoSize
    }
    else {
        Write-Host "No stale A records older than $StaleDays days detected." -ForegroundColor Green
    }
}
catch {
    Write-Host "Could not evaluate DNS records: $($_.Exception.Message)" -ForegroundColor Red
}
