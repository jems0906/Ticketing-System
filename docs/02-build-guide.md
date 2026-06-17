# 02 - Build Guide

For fastest execution, keep this guide open with `docs/10-command-pack.md`.

## Phase 1: Base server configuration
1. Install Windows Server 2022 on `ATLAS-DC1` and `ATLAS-FS1`.
2. Set static IP on both servers.
3. Rename servers:
   - `ATLAS-DC1`
   - `ATLAS-FS1`
4. Reboot after rename.
5. Set DNS on `ATLAS-FS1` to `10.20.30.10`.

## Phase 2: Install core roles on ATLAS-DC1
Open elevated PowerShell on `ATLAS-DC1`:

```powershell
Set-ExecutionPolicy RemoteSigned -Scope Process -Force
.\scripts\Install-CoreRoles.ps1
```

## Phase 3: Promote to domain controller
Run on `ATLAS-DC1`:

```powershell
Install-ADDSForest `
  -DomainName "atlaslab.local" `
  -DomainNetbiosName "ATLASLAB" `
  -InstallDns `
  -SafeModeAdministratorPassword (Read-Host "DSRM Password" -AsSecureString) `
  -Force
```

After reboot, sign in with `ATLASLAB\Administrator`.

## Phase 4: Create AD structure and groups
```powershell
.\scripts\New-AtlasADStructure.ps1
```

## Phase 5: Create users from CSV
Edit `data/users.csv`, then run:

```powershell
.\scripts\New-AtlasUsersFromCsv.ps1 -CsvPath .\data\users.csv
```

## Phase 6: Join member server and clients to domain
- Join `ATLAS-FS1`, `ATLAS-CL1`, `ATLAS-CL2` to `atlaslab.local`.
- Move computer accounts to appropriate OUs.

## Phase 7: Configure DHCP
1. Open DHCP manager on `ATLAS-DC1`.
2. Create scope:
   - Name: `Atlas-Client-Scope`
   - Range: `10.20.30.100 - 10.20.30.199`
   - Exclusions: reserve `.10` and `.20` for servers
   - Lease: 8 days
3. Scope options:
   - 003 Router: `10.20.30.1`
   - 006 DNS Servers: `10.20.30.10`
   - 015 DNS Domain Name: `atlaslab.local`
4. Authorize DHCP server in AD.

## Phase 8: Configure DFS and file shares
1. Create departmental shares on `ATLAS-FS1` (`D:\Shares\HR`, `D:\Shares\IT`, `D:\Shares\Finance`).
2. Set NTFS permissions using domain local groups.
3. Create namespace on `ATLAS-DC1`:
   - `\\atlaslab.local\Departments`
4. Add folder targets for each department.

## Phase 9: Configure print services
1. Install and confirm Print Server role on `ATLAS-DC1`.
2. Add printer (physical, network, or Microsoft Print to PDF for lab).
3. Publish printer in AD.
4. Grant print access to department groups.

## Phase 10: Apply GPO baseline
Create and link GPOs:
- `GPO_Workstations_Security_Baseline`
  - Password and lockout policy (domain level)
  - Windows Defender and firewall enforced
- `GPO_Workstations_Restrictions`
  - Disable Control Panel access
  - Restrict command prompt for standard users
- `GPO_DriveMaps_Departments`
  - Map DFS department path by group

Run policy update and verify:

```powershell
gpupdate /force
gpresult /r
```

## Phase 11: Health check
```powershell
.\scripts\Test-LabHealth.ps1
```

Use output with `docs/07-validation-checklist.md` as proof artifacts.

## Phase 12: Export evidence package
Run on `ATLAS-DC1` to generate timestamped artifacts under `evidence/reports`:

```powershell
.\scripts\Export-LabEvidence.ps1
```

Optional (include recent System/Security logs):

```powershell
.\scripts\Export-LabEvidence.ps1 -IncludeEventLogs
```

Or via orchestrator:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -ExportEvidence
```

## Phase 13: Export client evidence (ATLAS-CL1 and ATLAS-CL2)
Run this on each domain-joined workstation:

```powershell
.\scripts\Export-ClientEvidence.ps1
```

Or via orchestrator (when run on a client machine):

```powershell
.\scripts\Deploy-AtlasLab.ps1 -ExportClientEvidence
```

## Phase 14: Package evidence for portfolio sharing
After server and client exports are generated, build a zip package:

```powershell
.\scripts\Package-Evidence.ps1
```

Or via orchestrator:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -PackageEvidence
```

## Phase 15: Apply DHCP reservations
Use reservations CSV for predictable endpoint addressing:

```powershell
.\scripts\Set-DhcpReservations.ps1 -CsvPath .\data\dhcp-reservations.csv
```

Or via orchestrator:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -ApplyDhcpReservations
```

## Phase 16: Validate DNS scavenging readiness
Review server and zone aging settings and detect possible stale records:

```powershell
.\scripts\Test-DnsScavengingReadiness.ps1
```

Or via orchestrator:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -CheckDnsScavenging
```

## Phase 17: Run DNS/DHCP incident drills
Run on a client machine for controlled failure simulation:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -RunDnsDhcpDrill -InjectDnsMisconfig
```

Rollback:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -RollbackDnsDhcpDrill
```

## Phase 18: Export configuration baseline
Capture current operational baseline after implementation is stable:

```powershell
.\scripts\Export-ConfigBaseline.ps1
```

Or via orchestrator:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -ExportBaseline
```

## Phase 19: Backup core services
Create recoverable snapshots of AD/GPO/DNS/DHCP artifacts:

```powershell
.\scripts\Backup-CoreServices.ps1
```

Or via orchestrator:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -BackupCoreServices
```

## Phase 20: Run full maintenance cycle
Execute baseline, backup, server evidence export, and packaging in one run:

```powershell
.\scripts\Invoke-MaintenanceCycle.ps1
```

Or via orchestrator:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -RunMaintenanceCycle
```

## Phase 21: Register scheduled maintenance tasks
Register weekly tasks under SYSTEM context:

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

To remove tasks:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -UnregisterScheduledTasks
```
