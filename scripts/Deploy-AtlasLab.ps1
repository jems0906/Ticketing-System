# Master orchestration script for Atlas Enterprise IT Lab.
# Run on ATLAS-DC1 as Domain Admin in elevated PowerShell.
# This script does not automatically promote AD DS (interactive/sensitive step).

[CmdletBinding()]
param(
    [Parameter()]
    [switch]$InstallRoles,

    [Parameter()]
    [switch]$CreateAdStructure,

    [Parameter()]
    [switch]$ImportUsers,

    [Parameter()]
    [string]$UsersCsv = ".\data\users.csv",

    [Parameter()]
    [switch]$HealthCheck,

    [Parameter()]
    [switch]$ExportEvidence,

    [Parameter()]
    [switch]$IncludeEventLogs,

    [Parameter()]
    [switch]$ExportClientEvidence,

    [Parameter()]
    [switch]$PackageEvidence,

    [Parameter()]
    [switch]$ApplyDhcpReservations,

    [Parameter()]
    [string]$DhcpReservationsCsv = ".\data\dhcp-reservations.csv",

    [Parameter()]
    [switch]$CheckDnsScavenging,

    [Parameter()]
    [switch]$ExportBaseline,

    [Parameter()]
    [switch]$BackupCoreServices,

    [Parameter()]
    [switch]$RunMaintenanceCycle,

    [Parameter()]
    [switch]$RegisterScheduledTasks,

    [Parameter()]
    [switch]$UnregisterScheduledTasks,

    [Parameter()]
    [int]$RetentionDays = 30,

    [Parameter()]
    [switch]$RunDnsDhcpDrill,

    [Parameter()]
    [switch]$InjectDnsMisconfig,

    [Parameter()]
    [switch]$InjectDhcpLeaseIssue,

    [Parameter()]
    [switch]$RollbackDnsDhcpDrill,

    [Parameter()]
    [switch]$All
)

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptRoot

function Invoke-Step {
    param(
        [string]$Name,
        [scriptblock]$Action
    )

    Write-Host "`n=== $Name ===" -ForegroundColor Cyan
    & $Action
    Write-Host "Completed: $Name" -ForegroundColor Green
}

if ($All) {
    $InstallRoles = $true
    $CreateAdStructure = $true
    $ImportUsers = $true
    $HealthCheck = $true
    $ApplyDhcpReservations = $true
    $CheckDnsScavenging = $true
    $ExportBaseline = $true
    $BackupCoreServices = $true
    $RunMaintenanceCycle = $true
    $ExportEvidence = $true
    $ExportClientEvidence = $true
    $PackageEvidence = $true
}

Write-Host "Atlas Enterprise IT Lab Orchestrator" -ForegroundColor Yellow
Write-Host "Project root: $projectRoot" -ForegroundColor DarkGray

if (-not ($InstallRoles -or $CreateAdStructure -or $ImportUsers -or $HealthCheck -or $ApplyDhcpReservations -or $CheckDnsScavenging -or $ExportBaseline -or $BackupCoreServices -or $RunMaintenanceCycle -or $RegisterScheduledTasks -or $UnregisterScheduledTasks -or $RunDnsDhcpDrill -or $RollbackDnsDhcpDrill -or $ExportEvidence -or $ExportClientEvidence -or $PackageEvidence)) {
    Write-Host "No actions selected." -ForegroundColor Red
    Write-Host "Examples:" -ForegroundColor Yellow
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -InstallRoles"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -CreateAdStructure"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -ImportUsers -UsersCsv .\data\users.csv"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -HealthCheck"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -ApplyDhcpReservations"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -CheckDnsScavenging"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -ExportBaseline"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -BackupCoreServices"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -RunMaintenanceCycle"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -RegisterScheduledTasks"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -UnregisterScheduledTasks"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -RunDnsDhcpDrill -InjectDnsMisconfig"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -RollbackDnsDhcpDrill"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -ExportEvidence"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -ExportEvidence -IncludeEventLogs"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -ExportClientEvidence"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -PackageEvidence"
    Write-Host "  .\scripts\Deploy-AtlasLab.ps1 -All"
    exit 1
}

if ($InstallRoles) {
    Invoke-Step -Name "Install core roles/features" -Action {
        & (Join-Path $scriptRoot "Install-CoreRoles.ps1")
    }

    Write-Host "Next manual step:" -ForegroundColor Yellow
    Write-Host "Promote ATLAS-DC1 to domain controller using docs/02-build-guide.md." -ForegroundColor Yellow
}

if ($CreateAdStructure) {
    Invoke-Step -Name "Create Atlas AD structure" -Action {
        & (Join-Path $scriptRoot "New-AtlasADStructure.ps1")
    }
}

if ($ImportUsers) {
    $resolvedCsv = $UsersCsv
    if (-not ([System.IO.Path]::IsPathRooted($resolvedCsv))) {
        $resolvedCsv = Join-Path $projectRoot $UsersCsv
    }

    Invoke-Step -Name "Import users from CSV" -Action {
        & (Join-Path $scriptRoot "New-AtlasUsersFromCsv.ps1") -CsvPath $resolvedCsv
    }
}

if ($HealthCheck) {
    Invoke-Step -Name "Run lab health checks" -Action {
        & (Join-Path $scriptRoot "Test-LabHealth.ps1")
    }
}

if ($ApplyDhcpReservations) {
    $resolvedReservationCsv = $DhcpReservationsCsv
    if (-not ([System.IO.Path]::IsPathRooted($resolvedReservationCsv))) {
        $resolvedReservationCsv = Join-Path $projectRoot $DhcpReservationsCsv
    }

    Invoke-Step -Name "Apply DHCP reservations from CSV" -Action {
        & (Join-Path $scriptRoot "Set-DhcpReservations.ps1") -CsvPath $resolvedReservationCsv
    }
}

if ($CheckDnsScavenging) {
    Invoke-Step -Name "Check DNS scavenging readiness" -Action {
        & (Join-Path $scriptRoot "Test-DnsScavengingReadiness.ps1")
    }
}

if ($ExportBaseline) {
    Invoke-Step -Name "Export configuration baseline" -Action {
        & (Join-Path $scriptRoot "Export-ConfigBaseline.ps1")
    }
}

if ($BackupCoreServices) {
    Invoke-Step -Name "Backup core services" -Action {
        & (Join-Path $scriptRoot "Backup-CoreServices.ps1")
    }
}

if ($RunMaintenanceCycle) {
    Invoke-Step -Name "Run full maintenance cycle" -Action {
        $maintenanceArgs = @{}
        if ($IncludeEventLogs) {
            $maintenanceArgs["IncludeEventLogs"] = $true
        }

        & (Join-Path $scriptRoot "Invoke-MaintenanceCycle.ps1") @maintenanceArgs
    }
}

if ($RegisterScheduledTasks) {
    Invoke-Step -Name "Register scheduled maintenance tasks" -Action {
        $taskArgs = @{ RetentionDays = $RetentionDays }
        if ($IncludeEventLogs) {
            $taskArgs["IncludeEventLogs"] = $true
        }

        & (Join-Path $scriptRoot "Register-LabScheduledTasks.ps1") @taskArgs
    }
}

if ($UnregisterScheduledTasks) {
    Invoke-Step -Name "Unregister scheduled maintenance tasks" -Action {
        & (Join-Path $scriptRoot "Register-LabScheduledTasks.ps1") -Unregister
    }
}

if ($RunDnsDhcpDrill) {
    Invoke-Step -Name "Run DNS/DHCP client drill" -Action {
        $drillArgs = @{}
        if ($InjectDnsMisconfig) {
            $drillArgs["InjectDnsMisconfig"] = $true
        }
        if ($InjectDhcpLeaseIssue) {
            $drillArgs["InjectDhcpLeaseIssue"] = $true
        }

        & (Join-Path $scriptRoot "Invoke-DnsDhcpDrill.ps1") @drillArgs
    }
}

if ($RollbackDnsDhcpDrill) {
    Invoke-Step -Name "Rollback DNS/DHCP client drill" -Action {
        & (Join-Path $scriptRoot "Invoke-DnsDhcpDrill.ps1") -Rollback
    }
}

if ($ExportEvidence) {
    Invoke-Step -Name "Export evidence package" -Action {
        $evidenceArgs = @{}
        if ($IncludeEventLogs) {
            $evidenceArgs["IncludeEventLogs"] = $true
        }

        & (Join-Path $scriptRoot "Export-LabEvidence.ps1") @evidenceArgs
    }
}

if ($ExportClientEvidence) {
    Invoke-Step -Name "Export client evidence package" -Action {
        & (Join-Path $scriptRoot "Export-ClientEvidence.ps1")
    }
}

if ($PackageEvidence) {
    Invoke-Step -Name "Create evidence zip package" -Action {
        & (Join-Path $scriptRoot "Package-Evidence.ps1")
    }
}

Write-Host "`nAll selected actions completed." -ForegroundColor Green
