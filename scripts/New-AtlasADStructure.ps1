# Requires: ActiveDirectory module, run as Domain Admin after domain creation

[CmdletBinding()]
param(
    [Parameter()]
    [string]$DomainDn = "DC=atlaslab,DC=local"
)

$ErrorActionPreference = "Stop"
Import-Module ActiveDirectory

function Ensure-OU {
    param(
        [string]$Name,
        [string]$Path
    )

    $ouDn = "OU=$Name,$Path"
    $existing = Get-ADOrganizationalUnit -LDAPFilter "(distinguishedName=$ouDn)" -ErrorAction SilentlyContinue
    if (-not $existing) {
        New-ADOrganizationalUnit -Name $Name -Path $Path -ProtectedFromAccidentalDeletion $true | Out-Null
        Write-Host "Created OU: $ouDn" -ForegroundColor Green
    }
    else {
        Write-Host "OU exists: $ouDn" -ForegroundColor DarkYellow
    }
}

function Ensure-Group {
    param(
        [string]$Name,
        [string]$Path,
        [ValidateSet("Global", "DomainLocal", "Universal")]
        [string]$Scope,
        [ValidateSet("Security", "Distribution")]
        [string]$Category = "Security"
    )

    $group = Get-ADGroup -Filter "Name -eq '$Name'" -ErrorAction SilentlyContinue
    if (-not $group) {
        New-ADGroup -Name $Name -SamAccountName $Name -GroupScope $Scope -GroupCategory $Category -Path $Path | Out-Null
        Write-Host "Created group: $Name" -ForegroundColor Green
    }
    else {
        Write-Host "Group exists: $Name" -ForegroundColor DarkYellow
    }
}

$atlasRoot = "OU=Atlas,$DomainDn"

Ensure-OU -Name "Atlas" -Path $DomainDn
Ensure-OU -Name "Users" -Path $atlasRoot
Ensure-OU -Name "Groups" -Path $atlasRoot
Ensure-OU -Name "Computers" -Path $atlasRoot

Ensure-OU -Name "IT" -Path "OU=Users,$atlasRoot"
Ensure-OU -Name "HR" -Path "OU=Users,$atlasRoot"
Ensure-OU -Name "Finance" -Path "OU=Users,$atlasRoot"

Ensure-OU -Name "Security" -Path "OU=Groups,$atlasRoot"
Ensure-OU -Name "Distribution" -Path "OU=Groups,$atlasRoot"

Ensure-OU -Name "Servers" -Path "OU=Computers,$atlasRoot"
Ensure-OU -Name "Workstations" -Path "OU=Computers,$atlasRoot"

$securityGroupsPath = "OU=Security,OU=Groups,$atlasRoot"

Ensure-Group -Name "GG_IT_Users" -Path $securityGroupsPath -Scope "Global"
Ensure-Group -Name "GG_HR_Users" -Path $securityGroupsPath -Scope "Global"
Ensure-Group -Name "GG_Finance_Users" -Path $securityGroupsPath -Scope "Global"

Ensure-Group -Name "DLG_IT_Share_RW" -Path $securityGroupsPath -Scope "DomainLocal"
Ensure-Group -Name "DLG_HR_Share_RW" -Path $securityGroupsPath -Scope "DomainLocal"
Ensure-Group -Name "DLG_Finance_Share_RW" -Path $securityGroupsPath -Scope "DomainLocal"

# AGDLP nesting
$nesting = @(
    @{ Member = "GG_IT_Users"; Target = "DLG_IT_Share_RW" },
    @{ Member = "GG_HR_Users"; Target = "DLG_HR_Share_RW" },
    @{ Member = "GG_Finance_Users"; Target = "DLG_Finance_Share_RW" }
)

foreach ($item in $nesting) {
    $alreadyMember = Get-ADGroupMember -Identity $item.Target -Recursive | Where-Object { $_.SamAccountName -eq $item.Member }
    if (-not $alreadyMember) {
        Add-ADGroupMember -Identity $item.Target -Members $item.Member
        Write-Host "Nested $($item.Member) -> $($item.Target)" -ForegroundColor Green
    }
    else {
        Write-Host "Nesting exists $($item.Member) -> $($item.Target)" -ForegroundColor DarkYellow
    }
}

Write-Host "Atlas AD structure complete." -ForegroundColor Cyan
