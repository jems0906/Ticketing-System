# 14 - Minimum 2-VM Runtime Plan (Low-Resource Path)

## Goal
Complete practical runtime validation with only two VMs:
- ATLAS-DC1 (Windows Server 2022)
- ATLAS-CL1 (Windows 11)

This path validates AD DS, DNS, DHCP, GPO, user/group operations, and troubleshooting drills.

## What this path covers
- AD domain creation and OU/group/user automation
- DNS resolution through domain controller
- DHCP scope and lease validation for one client
- GPO application validation on one client
- Client-side DNS and DHCP incident drill and rollback
- Evidence export, baseline, backup, and package generation

## What this path does not fully cover
- DFS multi-server folder target behavior with dedicated FS server
- Print service distribution across multiple clients
- Cross-client comparison between CL1 and CL2

## Minimum host recommendations
- Host RAM: 16 GB recommended
- Free disk: 120 GB minimum
- CPU virtualization enabled (VT-x/AMD-V)

## VM sizing suggestions
- ATLAS-DC1: 2 vCPU, 6 GB RAM, 80 GB disk
- ATLAS-CL1: 2 vCPU, 4 GB RAM, 50 GB disk

## Network plan
- Subnet: 10.20.30.0/24
- DC static IP: 10.20.30.10
- Client via DHCP
- Client DNS should resolve to 10.20.30.10

## Execution sequence

### Step 1: DC pre-promotion
Run on ATLAS-DC1:
Set-ExecutionPolicy RemoteSigned -Scope Process -Force
.\scripts\Initialize-LabWorkspace.ps1
.\scripts\Test-LabPreflight.ps1 -Role dc
.\scripts\Deploy-AtlasLab.ps1 -InstallRoles

Promote AD DS manually:
Install-ADDSForest -DomainName "atlaslab.local" -DomainNetbiosName "ATLASLAB" -InstallDns -SafeModeAdministratorPassword (Read-Host "DSRM Password" -AsSecureString) -Force

### Step 2: DC post-promotion automation
Run on ATLAS-DC1 after reboot/sign-in:
.\scripts\Run-DC1-PostPromotion.ps1 -IncludeEventLogs -RegisterWeeklyTasks -RetentionDays 30

### Step 3: Client join and validation
- Join ATLAS-CL1 to atlaslab.local
- Sign in with a domain user

Run on ATLAS-CL1:
.\scripts\Initialize-LabWorkspace.ps1
.\scripts\Run-Client-Validation.ps1

Optional drill run:
.\scripts\Run-Client-Validation.ps1 -RunDnsDrill -RollbackDrill
.\scripts\Run-Client-Validation.ps1 -RunDhcpDrill -RollbackDrill

### Step 4: Package and status update
Run on ATLAS-DC1:
.\scripts\Deploy-AtlasLab.ps1 -PackageEvidence

Then update:
- docs/07-validation-checklist.md
- docs/12-runtime-pending-checklist.md
- docs/13-project-status-board.md

## Runtime completion target for 2-VM path
Mark Runtime Complete when all applicable items are checked and evidence artifacts exist under:
- evidence/reports
- evidence/client-reports
- baselines
- backups
- evidence/packages

## Extension path when resources improve
Add ATLAS-FS1 and ATLAS-CL2 later to complete full DFS and multi-client coverage.
