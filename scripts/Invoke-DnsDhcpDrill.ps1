# Simulates and restores common DNS/DHCP client-side failure scenarios for lab drills.
# Run on a domain-joined client VM (ATLAS-CL1 or ATLAS-CL2) in elevated PowerShell.

[CmdletBinding(DefaultParameterSetName = "Status")]
param(
    [Parameter(ParameterSetName = "Inject")]
    [switch]$InjectDnsMisconfig,

    [Parameter(ParameterSetName = "Inject")]
    [switch]$InjectDhcpLeaseIssue,

    [Parameter(ParameterSetName = "Rollback")]
    [switch]$Rollback,

    [Parameter()]
    [string]$StatePath = "$env:ProgramData\AtlasLab\dnsdhcp-drill-state.json"
)

$ErrorActionPreference = "Stop"

function Get-PrimaryAdapter {
    $adapter = Get-NetAdapter |
        Where-Object { $_.Status -eq "Up" -and $_.HardwareInterface } |
        Sort-Object InterfaceMetric |
        Select-Object -First 1

    if (-not $adapter) {
        throw "No active physical network adapter found."
    }

    return $adapter
}

function Save-State {
    param([string]$AdapterAlias)

    $dns = Get-DnsClientServerAddress -InterfaceAlias $AdapterAlias -AddressFamily IPv4
    $ipIf = Get-NetIPInterface -InterfaceAlias $AdapterAlias -AddressFamily IPv4

    $state = [pscustomobject]@{
        AdapterAlias = $AdapterAlias
        Timestamp = (Get-Date)
        DnsServerAddresses = $dns.ServerAddresses
        DhcpEnabled = ($ipIf.Dhcp -eq "Enabled")
    }

    $dir = Split-Path -Parent $StatePath
    if (-not (Test-Path $dir)) {
        New-Item -Path $dir -ItemType Directory -Force | Out-Null
    }

    $state | ConvertTo-Json -Depth 4 | Set-Content -Path $StatePath -Encoding UTF8
}

function Show-Status {
    $adapter = Get-PrimaryAdapter
    Write-Host "Adapter: $($adapter.Name)" -ForegroundColor Cyan

    $dns = Get-DnsClientServerAddress -InterfaceAlias $adapter.Name -AddressFamily IPv4
    $ip = Get-NetIPAddress -InterfaceAlias $adapter.Name -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Where-Object { $_.IPAddress -notlike '169.254.*' } |
        Select-Object -First 1

    $ipIf = Get-NetIPInterface -InterfaceAlias $adapter.Name -AddressFamily IPv4

    Write-Host "DHCP Enabled: $($ipIf.Dhcp)" -ForegroundColor Yellow
    Write-Host "DNS Servers: $($dns.ServerAddresses -join ', ')" -ForegroundColor Yellow
    Write-Host "IPv4 Address: $($ip.IPAddress)" -ForegroundColor Yellow
    Write-Host "State file exists: $(Test-Path $StatePath)" -ForegroundColor Yellow
}

if ($PSCmdlet.ParameterSetName -eq "Status") {
    Show-Status
    return
}

if ($Rollback) {
    if (-not (Test-Path $StatePath)) {
        throw "No state file found at $StatePath"
    }

    $saved = Get-Content -Path $StatePath -Raw | ConvertFrom-Json
    $alias = $saved.AdapterAlias

    if ($saved.DhcpEnabled) {
        Set-NetIPInterface -InterfaceAlias $alias -Dhcp Enabled -AddressFamily IPv4 | Out-Null
        Set-DnsClientServerAddress -InterfaceAlias $alias -ResetServerAddresses
    }
    else {
        if ($saved.DnsServerAddresses -and $saved.DnsServerAddresses.Count -gt 0) {
            Set-DnsClientServerAddress -InterfaceAlias $alias -ServerAddresses $saved.DnsServerAddresses
        }
    }

    ipconfig /renew | Out-Null
    Write-Host "Rollback complete. Restored adapter settings for $alias" -ForegroundColor Green
    return
}

$adapter = Get-PrimaryAdapter
$alias = $adapter.Name
Save-State -AdapterAlias $alias

if ($InjectDnsMisconfig) {
    # Purposefully point to a public resolver to break internal AD/DNS name resolution in the lab.
    Set-DnsClientServerAddress -InterfaceAlias $alias -ServerAddresses "1.1.1.1"
    ipconfig /flushdns | Out-Null
    Write-Host "Injected DNS misconfiguration on $alias (set to 1.1.1.1)." -ForegroundColor Red
    Write-Host "Use -Rollback to restore." -ForegroundColor Yellow
    return
}

if ($InjectDhcpLeaseIssue) {
    ipconfig /release | Out-Null
    Write-Host "Released DHCP lease on $alias. Client currently has limited/no connectivity until renew." -ForegroundColor Red
    Write-Host "Use ipconfig /renew or run this script with -Rollback." -ForegroundColor Yellow
    return
}
