# 09 - Operations and Maintenance Runbook

## Objective
Demonstrate day-2 operations capabilities: baseline capture, backup routines, and recovery readiness for AD/DNS/DHCP/GPO.

## Recommended cadence
- Baseline export: after major infrastructure change and weekly thereafter
- Core backup: weekly minimum, before major policy/network updates
- Drift review: compare newest baseline to previous baseline after changes
- Full maintenance cycle: weekly
- Retention cleanup: weekly after maintenance cycle

## 1) Export configuration baseline
Run on `ATLAS-DC1`:

```powershell
.\scripts\Export-ConfigBaseline.ps1
```

Artifacts are written to `baselines/<timestamp>`.

## 2) Backup core services
Run on `ATLAS-DC1`:

```powershell
.\scripts\Backup-CoreServices.ps1
```

Artifacts are written to `backups/<timestamp>` and include:
- GPO backups
- DHCP export
- DNS records snapshots
- AD users/groups/OUs snapshots
- Service state snapshot

## 3) Recovery validation checks
After backup, validate that:
- Backup folder contains timestamped manifest
- DHCP export file exists and is non-empty
- GPO backup folder contains one folder per GPO
- AD CSV snapshots can be opened and parsed

## 4) Controlled recovery drill examples
Use a non-production lab cycle:
1. Export baseline and backup
2. Introduce a reversible change (for example, DHCP option value change)
3. Re-export baseline
4. Compare previous and current baseline files
5. Roll back the change and confirm restored state

## 5) Suggested restore references
- GPO: use `Import-GPO` / `Restore-GPO` from backup path
- DHCP: use `Import-DhcpServer -File <export.xml>`
- DNS records: re-create records from exported snapshots as needed
- AD objects: use CSV snapshots to identify missing/deleted objects for manual recreation

## 6) Orchestrator shortcuts
```powershell
.\scripts\Deploy-AtlasLab.ps1 -ExportBaseline
.\scripts\Deploy-AtlasLab.ps1 -BackupCoreServices
```

## 7) Full maintenance cycle (one command)
Run the full weekly cycle with logging:

```powershell
.\scripts\Invoke-MaintenanceCycle.ps1
```

Include event logs in evidence export:

```powershell
.\scripts\Invoke-MaintenanceCycle.ps1 -IncludeEventLogs
```

Or via orchestrator:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -RunMaintenanceCycle
```

## 8) Retention cleanup
Remove old artifacts beyond retention window:

```powershell
.\scripts\Invoke-RetentionCleanup.ps1 -RetentionDays 30
```

## 9) Register weekly scheduled tasks
Register maintenance and cleanup tasks under SYSTEM:

```powershell
.\scripts\Register-LabScheduledTasks.ps1 -RetentionDays 30
```

Include event logs in scheduled maintenance exports:

```powershell
.\scripts\Register-LabScheduledTasks.ps1 -RetentionDays 30 -IncludeEventLogs
```

Or via orchestrator:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -RegisterScheduledTasks -RetentionDays 30
```

Remove scheduled tasks:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -UnregisterScheduledTasks
```

## Operational notes
- Run maintenance scripts in elevated PowerShell
- Keep at least two previous backup generations
- Store one backup generation off-VM if possible
