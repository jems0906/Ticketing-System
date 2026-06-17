# 11 - Simulated Execution Log (Expected Outputs)

## Purpose
This document provides representative command outputs for environments where runtime infrastructure is not yet available. Use it to verify execution flow and expected states before running in VMs/cloud.

## DC pre-promotion
Command:
```powershell
.\scripts\Test-LabPreflight.ps1 -Role dc
```
Expected highlights:
```text
[PASS] Administrator session - Elevated
[PASS] Path exists - ...\scripts
[PASS] Cmdlet Get-Service - Available
[FAIL] DC cmdlet Get-ADDomain - Missing (before AD DS promotion is expected)
```

Command:
```powershell
.\scripts\Deploy-AtlasLab.ps1 -InstallRoles
```
Expected highlights:
```text
=== Install core roles/features ===
Success Restart Needed Exit Code      Feature Result
True    No             Success        {AD-Domain-Services, DNS, DHCP, FS-DFS-Namespace...}
Completed: Install core roles/features
Next manual step: Promote ATLAS-DC1 to domain controller...
```

## DC post-promotion full prep
Command:
```powershell
.\scripts\Run-DC1-PostPromotion.ps1 -IncludeEventLogs -RegisterWeeklyTasks -RetentionDays 30
```
Expected highlights:
```text
=== Create Atlas AD structure ===
Created OU: OU=Atlas,DC=atlaslab,DC=local
Created group: GG_IT_Users
Nested GG_IT_Users -> DLG_IT_Share_RW

=== Import users from CSV ===
Created user: john.smith
Created user: emily.nguyen

=== Check DNS scavenging readiness ===
Server scavenging enabled: True
Zone aging enabled: True
No stale A records older than 14 days detected.

=== Run lab health checks ===
[PASS] Active Directory - Domain detected: atlaslab.local
[PASS] DNS Service - Status: Running
[PASS] DHCP Service - Status: Running
```

## Client validation and drill
Command:
```powershell
.\scripts\Run-Client-Validation.ps1 -RunDnsDrill -RollbackDrill
```
Expected highlights:
```text
=== Run DNS/DHCP client drill ===
Injected DNS misconfiguration on Ethernet (set to 1.1.1.1).

=== Rollback DNS/DHCP client drill ===
Rollback complete. Restored adapter settings for Ethernet

=== Export client evidence package ===
[OK] IP config -> ...\evidence\client-reports\ATLAS-CL1-<timestamp>\03-ipconfig-all.txt
[OK] GPO HTML report -> ...\10-gpresult.html
```

## Maintenance and packaging
Command:
```powershell
.\scripts\Deploy-AtlasLab.ps1 -RunMaintenanceCycle -IncludeEventLogs
```
Expected highlights:
```text
=== Export configuration baseline ===
[OK] 01-host-and-os.txt
[OK] 11-gpo-list.txt

=== Backup core services ===
[OK] Backup all GPOs
[OK] Export DHCP server

=== Export server evidence ===
[OK] DNS zones -> ...\21-dns-zones.txt
[OK] DHCP scopes -> ...\31-dhcp-scopes.txt

=== Package evidence bundle ===
Evidence package created: ...\evidence\packages\atlas-evidence-<timestamp>.zip
```

## Scheduled tasks
Command:
```powershell
.\scripts\Deploy-AtlasLab.ps1 -RegisterScheduledTasks -RetentionDays 30 -IncludeEventLogs
```
Expected highlights:
```text
Scheduled tasks registered:
- AtlasLab-WeeklyMaintenance (Sunday 02:00)
- AtlasLab-WeeklyCleanup (Sunday 03:00, retention 30 days)
```

## Notes
- Output content varies by host, installed role state, and run order.
- Use this file as a baseline expectation map, not as runtime proof.
