# Requires elevated PowerShell on Windows Server
# Installs core roles/features for the Atlas infrastructure lab.

$ErrorActionPreference = "Stop"

$features = @(
    "AD-Domain-Services",
    "DNS",
    "DHCP",
    "FS-DFS-Namespace",
    "FS-DFS-Replication",
    "Print-Server",
    "RSAT-AD-Tools",
    "RSAT-DNS-Server",
    "RSAT-DHCP"
)

Write-Host "Installing Windows features..." -ForegroundColor Cyan
Install-WindowsFeature -Name $features -IncludeManagementTools

Write-Host "Feature installation completed." -ForegroundColor Green
Write-Host "Next: Promote this server to a domain controller (atlaslab.local)." -ForegroundColor Yellow
