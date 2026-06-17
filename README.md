# Atlas Enterprise IT Lab

Enterprise Network + Active Directory Lab (Core Infrastructure Project)

## What this project proves
- Windows Server administration in a corporate-style lab
- Active Directory Domain Services (AD DS) design and management
- DNS and DHCP deployment, configuration, and troubleshooting
- DFS and Print Services administration
- Group Policy hardening and workstation restrictions
- Multi-user troubleshooting (logon, name resolution, IP lease, account lockout, permissions)

## Lab outcomes
By completing this lab, you can demonstrate hands-on experience with:
- Organizational Unit (OU) design
- User and group lifecycle management
- Name resolution and address assignment services
- File and print infrastructure
- Security baselines with GPOs
- Incident triage in a multi-user environment

## Suggested VM topology
- `ATLAS-DC1` (Windows Server 2022): AD DS, DNS, DHCP, DFS Namespace, DFS Replication, Print Server
- `ATLAS-FS1` (Windows Server 2022): File Server target for DFS folders
- `ATLAS-CL1` (Windows 11): domain-joined client
- `ATLAS-CL2` (Windows 11): domain-joined client

Optional bonus:
- Microsoft Entra ID / Azure AD Connect hybrid identity test

## Project structure

### Docs
- `docs/00-start-here.md`: choose No-VM, 1-VM, 2-VM, or full-lab execution path
- `docs/01-lab-architecture.md`: network and systems architecture
- `docs/02-build-guide.md`: full build sequence
- `docs/03-ad-design.md`: AD users, groups, and OUs
- `docs/04-dns-dhcp.md`: DNS and DHCP implementation
- `docs/05-dfs-print-gpo.md`: DFS, print services, and GPO baseline
- `docs/06-troubleshooting-scenarios.md`: real-world incident simulations
- `docs/07-validation-checklist.md`: final validation and evidence checklist
- `docs/09-operations-maintenance.md`: day-2 operations, backup, and recovery runbook
- `docs/10-command-pack.md`: role-based ready-to-run command sequences
- `docs/11-simulated-execution-log.md`: expected command/output walkthrough without runtime infrastructure
- `docs/12-runtime-pending-checklist.md`: runtime completion checklist for VM/cloud execution
- `docs/13-project-status-board.md`: central lifecycle and artifact tracking board
- `docs/14-minimum-2vm-runtime-plan.md`: low-resource runtime plan using only DC and one client
- `docs/15-minimum-2vm-checklist.md`: completion checklist for the 2-VM path
- `docs/16-minimum-1dc-host-client-plan.md`: ultra-light runtime plan using DC VM + host fallback client
- `docs/17-minimum-1dc-host-client-checklist.md`: completion checklist for 1-DC + host-client path
- `docs/18-execution-history.md`: append-only run history and artifact log
- `docs/19-requirements-status-matrix.md`: one-page done/pending matrix for the original request

### Scripts
- `scripts/Install-CoreRoles.ps1`: install server roles/features
- `scripts/Initialize-LabWorkspace.ps1`: create required backup/baseline/evidence/log folders
- `scripts/New-AtlasADStructure.ps1`: create OUs/groups/shared structure
- `scripts/New-AtlasUsersFromCsv.ps1`: bulk-create users from CSV
- `scripts/Test-LabHealth.ps1`: validation checks for AD/DNS/DHCP/DFS/print
- `scripts/Deploy-AtlasLab.ps1`: master orchestration script for setup steps
- `scripts/Export-LabEvidence.ps1`: automated export of AD/DNS/DHCP/DFS/GPO evidence
- `scripts/Export-ClientEvidence.ps1`: workstation evidence export (DNS, GPO, drives, printers)
- `scripts/Package-Evidence.ps1`: create zipped evidence package from latest runs
- `scripts/Set-DhcpReservations.ps1`: apply DHCP reservations from CSV
- `scripts/Test-DnsScavengingReadiness.ps1`: verify DNS scavenging and stale record risk
- `scripts/Invoke-DnsDhcpDrill.ps1`: inject and rollback DNS/DHCP client fault drills
- `scripts/Export-ConfigBaseline.ps1`: capture configuration baseline snapshots
- `scripts/Backup-CoreServices.ps1`: backup AD/GPO/DNS/DHCP artifacts
- `scripts/Invoke-MaintenanceCycle.ps1`: run full maintenance cycle with logging
- `scripts/Invoke-RetentionCleanup.ps1`: remove old artifacts by retention policy
- `scripts/Register-LabScheduledTasks.ps1`: register/unregister weekly scheduled maintenance tasks
- `scripts/Add-ExecutionHistoryEntry.ps1`: append standardized execution session entries to docs/18
- `scripts/Sync-LatestNoVmRun.ps1`: sync latest no-VM artifact references into status/checklist/README docs
- `scripts/Test-LabPreflight.ps1`: environment readiness checks for DC/client execution
- `scripts/Run-DC1-PostPromotion.ps1`: execute full DC post-promotion automation path
- `scripts/Run-Client-Validation.ps1`: execute client validation and evidence collection path
- `scripts/Run-NoVM-Mode.ps1`: no-VM fallback workflow for runtime-pending artifact generation

### Data
- `data/users.csv`: sample user input data
- `data/dhcp-reservations.csv`: sample DHCP reservations input data

### Evidence
- `evidence/README.md`: evidence collection guide
- `evidence/templates/*.md`: incident report templates for portfolio proof
- `evidence/reports/simulated-scenario-*.md`: simulated completed incident reports

## Quick start
1. Open `docs/00-start-here.md` and choose your resource path (No-VM, 1-VM, 2-VM, or full lab).
2. Run commands from `docs/10-command-pack.md`.
3. Use `docs/02-build-guide.md` for full phase-by-phase implementation details.
4. Track completion and runtime state in:
	- `docs/07-validation-checklist.md`
	- `docs/12-runtime-pending-checklist.md`
	- `docs/13-project-status-board.md`
	- `docs/18-execution-history.md`

No-VM quick command:
```powershell
.\scripts\Run-NoVM-Mode.ps1
```

## Technical completion summary
Built an enterprise lab environment using Windows Server technologies including Active Directory, DNS, DHCP, DFS, Print Services, and Group Policy. Implemented user/group lifecycle management, file and print infrastructure, security baselines, operational backup/baseline routines, scheduled maintenance, and incident troubleshooting for authentication, name resolution, and IP address management.

## Completed Today
- Date: 2026-06-16
- Execution mode: No-VM fallback
- Command completed successfully:
	- `PowerShell -ExecutionPolicy Bypass -File .\scripts\Run-NoVM-Mode.ps1`
- Artifacts generated:
    - `evidence/reports/no-vm-20260616-174203/`
    - `evidence/packages/atlas-evidence-20260616-174203.zip`
- Tracking docs updated:
	- `docs/07-validation-checklist.md`
	- `docs/12-runtime-pending-checklist.md`
	- `docs/13-project-status-board.md`
	- `docs/18-execution-history.md`





