# 16 - Minimum 1-DC + Host-Client Plan (Ultra-Light Path)

## Goal
Run practical validation with only one VM (ATLAS-DC1) and your physical host as the client endpoint.

## Scope and limits
This path is for low-resource environments where two VMs are not possible.

### Covered
- AD DS deployment and identity operations on DC
- DNS and DHCP service validation on DC
- Baseline/backup/evidence/maintenance workflows on DC
- Simulated client-side validation using host-collected artifacts (no domain join)

### Not fully covered
- Real domain-joined client GPO processing
- Real DHCP lease from a dedicated VM client
- Full client drill realism for DNS/DHCP under domain context

## Requirements
- One Windows Server VM (ATLAS-DC1)
- Host machine running Windows PowerShell
- Shared access to this project folder from both DC and host

## Step 1: Build and configure ATLAS-DC1
Use sections A and B in `docs/10-command-pack.md`.

## Step 2: Run DC automation
On ATLAS-DC1:

```powershell
.\scripts\Initialize-LabWorkspace.ps1
.\scripts\Run-DC1-PostPromotion.ps1 -IncludeEventLogs -RegisterWeeklyTasks -RetentionDays 30
```

## Step 3: Host-side pseudo-client artifact capture
On your host machine (not domain-joined):

```powershell
.\scripts\Run-NoVM-Mode.ps1
```

This gives you runtime-pending artifacts and simulated client incidents.

## Step 4: Consolidate package on DC
On ATLAS-DC1:

```powershell
.\scripts\Deploy-AtlasLab.ps1 -PackageEvidence
```

## Step 5: Mark status honestly
Update:
- `docs/12-runtime-pending-checklist.md`
- `docs/13-project-status-board.md`

Set state to:
- Build Complete: Yes
- Runtime Pending: Partial (Client Runtime Pending)
- Runtime Complete: No

## Suggested wording for project notes
"Core infrastructure automation and server-side services were executed on a dedicated DC VM. Client-side domain-joined validation is pending additional runtime resources; simulated and operational artifacts are included to demonstrate execution design and troubleshooting methodology."
