# Validates key Atlas lab services on the current server.
# Run on domain controller with admin permissions.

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

Write-Host "Starting Atlas lab health checks..." -ForegroundColor Cyan

# AD checks
try {
    Import-Module ActiveDirectory -ErrorAction Stop
    $domain = Get-ADDomain -ErrorAction Stop
    Write-Check -Name "Active Directory" -Passed $true -Detail "Domain detected: $($domain.DNSRoot)"
}
catch {
    Write-Check -Name "Active Directory" -Passed $false -Detail $_.Exception.Message
}

# DNS service
$dns = Get-Service -Name DNS -ErrorAction SilentlyContinue
Write-Check -Name "DNS Service" -Passed ($dns -and $dns.Status -eq "Running") -Detail "Status: $($dns.Status)"

# DHCP service
$dhcp = Get-Service -Name DHCPServer -ErrorAction SilentlyContinue
Write-Check -Name "DHCP Service" -Passed ($dhcp -and $dhcp.Status -eq "Running") -Detail "Status: $($dhcp.Status)"

# DFS namespace service
$dfs = Get-Service -Name DFS -ErrorAction SilentlyContinue
Write-Check -Name "DFS Namespace Service" -Passed ($dfs -and $dfs.Status -eq "Running") -Detail "Status: $($dfs.Status)"

# Print spooler
$spooler = Get-Service -Name Spooler -ErrorAction SilentlyContinue
Write-Check -Name "Print Spooler" -Passed ($spooler -and $spooler.Status -eq "Running") -Detail "Status: $($spooler.Status)"

# DHCP scopes (if module available)
try {
    $scopes = Get-DhcpServerv4Scope -ErrorAction Stop
    Write-Check -Name "DHCP Scopes" -Passed ($scopes.Count -gt 0) -Detail "Found scopes: $($scopes.Count)"
}
catch {
    Write-Check -Name "DHCP Scopes" -Passed $false -Detail $_.Exception.Message
}

# DNS resolution test
try {
    $resolved = Resolve-DnsName -Name "atlaslab.local" -ErrorAction Stop
    Write-Check -Name "DNS Resolution" -Passed ($resolved.Count -gt 0) -Detail "atlaslab.local resolved"
}
catch {
    Write-Check -Name "DNS Resolution" -Passed $false -Detail $_.Exception.Message
}

Write-Host "Health checks complete." -ForegroundColor Cyan
