# 10 - Command Pack (Ready-to-Run)

## Goal
Provide minimal command sets for each lab role so execution is fast and repeatable.

Before using this file, pick your resource path in `docs/00-start-here.md`.

If runtime infrastructure is not currently available, review:
- `docs/11-simulated-execution-log.md`
- `docs/12-runtime-pending-checklist.md`

## A) ATLAS-DC1 pre-promotion
Run after base OS/network setup, before AD promotion:

```powershell
Set-ExecutionPolicy RemoteSigned -Scope Process -Force
.\scripts\Initialize-LabWorkspace.ps1
.\scripts\Test-LabPreflight.ps1 -Role dc
.\scripts\Deploy-AtlasLab.ps1 -InstallRoles
```

Then promote AD DS manually (required):

```powershell
Install-ADDSForest `
  -DomainName "atlaslab.local" `
  -DomainNetbiosName "ATLASLAB" `
  -InstallDns `
  -SafeModeAdministratorPassword (Read-Host "DSRM Password" -AsSecureString) `
  -Force
```

## B) ATLAS-DC1 post-promotion full prep
After reboot and sign-in as `ATLASLAB\Administrator`:

```powershell
.\scripts\Run-DC1-PostPromotion.ps1 -IncludeEventLogs -RegisterWeeklyTasks -RetentionDays 30
```

This runs:
- AD structure + user import
- DHCP reservations + DNS scavenging check
- Health check + baseline + backup
- Server evidence export + package
- Optional weekly scheduler registration

## C) ATLAS-CL1 / ATLAS-CL2 validation
Standard client validation and evidence export:

```powershell
.\scripts\Run-Client-Validation.ps1
```

Optional DNS drill + rollback + evidence:

```powershell
.\scripts\Run-Client-Validation.ps1 -RunDnsDrill -RollbackDrill
```

Optional DHCP drill + rollback + evidence:

```powershell
.\scripts\Run-Client-Validation.ps1 -RunDhcpDrill -RollbackDrill
```

## D) Maintenance operations (DC)
One-shot maintenance cycle:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -RunMaintenanceCycle -IncludeEventLogs
```

Manual retention cleanup:

```powershell
.\scripts\Invoke-RetentionCleanup.ps1 -RetentionDays 30
```

## E) Scheduler control (DC)
Register weekly maintenance/cleanup:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -RegisterScheduledTasks -RetentionDays 30 -IncludeEventLogs
```

Unregister tasks:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -UnregisterScheduledTasks
```

## F) Runtime pending closure
When VM/cloud access is available, complete all unchecked items in:

```text
docs/12-runtime-pending-checklist.md
docs/07-validation-checklist.md
docs/13-project-status-board.md
```

## G) No-VM fallback execution
If no VM/cloud is available, run this on your current machine:

```powershell
.\scripts\Run-NoVM-Mode.ps1
```

Expected result:
- Creates a no-VM session folder under `evidence/reports/no-vm-<timestamp>`
- Copies simulated scenario reports into that folder
- Generates a no-VM summary file
- Builds the latest evidence package zip
- Appends a run entry to `docs/18-execution-history.md`

Manual history append (if you run a path manually):

```powershell
.\scripts\Add-ExecutionHistoryEntry.ps1 -Mode "No-VM" -SessionLabel "No-VM Session" -Command "PowerShell -ExecutionPolicy Bypass -File .\scripts\Run-NoVM-Mode.ps1" -Result "Success" -ExitCode 0 -Artifacts @("evidence/reports/no-vm-<timestamp>","evidence/packages/atlas-evidence-<timestamp>.zip")
```

## H) Minimum 2-VM runtime path
If you can run only two VMs, use:
- docs/14-minimum-2vm-runtime-plan.md
- docs/15-minimum-2vm-checklist.md

This path uses:
- ATLAS-DC1
- ATLAS-CL1

and still validates core AD, DNS, DHCP, GPO, drill, and evidence workflows.

## I) Minimum 1-DC + host-client path
If you can run only one VM, use:
- docs/16-minimum-1dc-host-client-plan.md
- docs/17-minimum-1dc-host-client-checklist.md

This path uses:
- One DC VM (ATLAS-DC1)
- Host machine for no-VM simulated client artifacts
