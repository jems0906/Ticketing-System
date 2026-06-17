# Requires: ActiveDirectory module, run as Domain Admin
# CSV columns: FirstName,LastName,Department,Title,InitialPassword

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$CsvPath,

    [Parameter()]
    [string]$DomainSuffix = "atlaslab.local",

    [Parameter()]
    [string]$AtlasRootOu = "OU=Atlas,DC=atlaslab,DC=local"
)

$ErrorActionPreference = "Stop"
Import-Module ActiveDirectory

if (-not (Test-Path -Path $CsvPath)) {
    throw "CSV file not found: $CsvPath"
}

$rows = Import-Csv -Path $CsvPath

foreach ($row in $rows) {
    $firstName = $row.FirstName.Trim()
    $lastName = $row.LastName.Trim()
    $department = $row.Department.Trim()
    $title = $row.Title.Trim()
    $initialPassword = $row.InitialPassword

    if ([string]::IsNullOrWhiteSpace($firstName) -or [string]::IsNullOrWhiteSpace($lastName) -or [string]::IsNullOrWhiteSpace($department)) {
        Write-Warning "Skipping invalid row: $($row | ConvertTo-Json -Compress)"
        continue
    }

    $sam = ("{0}.{1}" -f $firstName.ToLower(), $lastName.ToLower())
    $upn = "$sam@$DomainSuffix"

    $deptOu = "OU=$department,OU=Users,$AtlasRootOu"
    $groupName = "GG_{0}_Users" -f $department

    $existing = Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue
    if ($existing) {
        Write-Host "User exists: $sam" -ForegroundColor DarkYellow
        continue
    }

    $securePass = ConvertTo-SecureString $initialPassword -AsPlainText -Force

    New-ADUser `
        -Name "$firstName $lastName" `
        -GivenName $firstName `
        -Surname $lastName `
        -SamAccountName $sam `
        -UserPrincipalName $upn `
        -Department $department `
        -Title $title `
        -Path $deptOu `
        -AccountPassword $securePass `
        -Enabled $true `
        -ChangePasswordAtLogon $true

    try {
        Add-ADGroupMember -Identity $groupName -Members $sam
    }
    catch {
        Write-Warning "Could not add $sam to $groupName. Verify group exists."
    }

    Write-Host "Created user: $sam" -ForegroundColor Green
}

Write-Host "CSV user import completed." -ForegroundColor Cyan
