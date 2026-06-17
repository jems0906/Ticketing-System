# Applies DHCP reservations from CSV on the DHCP server.
# Run on ATLAS-DC1 in elevated PowerShell.
# CSV columns: Name,ScopeId,IPAddress,ClientId,Description

[CmdletBinding()]
param(
    [Parameter()]
    [string]$CsvPath = ".\data\dhcp-reservations.csv"
)

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot

if (-not ([System.IO.Path]::IsPathRooted($CsvPath))) {
    $CsvPath = Join-Path $projectRoot $CsvPath
}

if (-not (Test-Path $CsvPath)) {
    throw "Reservation CSV not found: $CsvPath"
}

$rows = Import-Csv -Path $CsvPath

foreach ($row in $rows) {
    $name = $row.Name.Trim()
    $scopeId = $row.ScopeId.Trim()
    $ip = $row.IPAddress.Trim()
    $clientId = $row.ClientId.Trim()
    $description = $row.Description

    if ([string]::IsNullOrWhiteSpace($scopeId) -or [string]::IsNullOrWhiteSpace($ip) -or [string]::IsNullOrWhiteSpace($clientId)) {
        Write-Warning "Skipping invalid reservation row: $($row | ConvertTo-Json -Compress)"
        continue
    }

    $existing = Get-DhcpServerv4Reservation -ScopeId $scopeId -ErrorAction SilentlyContinue |
        Where-Object { $_.IPAddress.IPAddressToString -eq $ip -or $_.ClientId -eq $clientId }

    if ($existing) {
        Write-Host "Reservation exists for $clientId / $ip" -ForegroundColor DarkYellow
        continue
    }

    Add-DhcpServerv4Reservation -ScopeId $scopeId -IPAddress $ip -ClientId $clientId -Name $name -Description $description | Out-Null
    Write-Host "Added reservation: $name -> $ip ($clientId)" -ForegroundColor Green
}

Write-Host "DHCP reservation import complete." -ForegroundColor Cyan
