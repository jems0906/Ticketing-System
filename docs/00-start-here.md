# 00 - Start Here (Execution Path Selector)

## Choose your available resources

### Option A: No VM available
Use this when you cannot run any Windows Server VM yet.

Run:
```powershell
.\scripts\Run-NoVM-Mode.ps1
```

Then follow:
- docs/11-simulated-execution-log.md
- docs/12-runtime-pending-checklist.md
- docs/13-project-status-board.md

Expected state:
- Build Complete: Yes
- Runtime Pending: Yes
- Runtime Complete: No

### Option B: One VM available (ATLAS-DC1 only)
Use this when you can run only one server VM and use your host as pseudo-client.

Follow:
- docs/16-minimum-1dc-host-client-plan.md
- docs/17-minimum-1dc-host-client-checklist.md

Expected state:
- Build Complete: Yes
- Runtime Pending: Yes (Partial - client domain runtime pending)
- Runtime Complete: No

### Option C: Two VMs available (ATLAS-DC1 + ATLAS-CL1)
Use this for the minimum real runtime validation path.

Follow:
- docs/14-minimum-2vm-runtime-plan.md
- docs/15-minimum-2vm-checklist.md

Expected state:
- Build Complete: Yes
- Runtime Pending: Yes (Closing)
- Runtime Complete: No (until checklist closure)

### Option D: Full lab resources (DC + FS + 2 clients)
Use this for complete project coverage.

Follow:
- docs/10-command-pack.md
- docs/02-build-guide.md
- docs/07-validation-checklist.md

Expected state:
- Build Complete: Yes
- Runtime Pending: No
- Runtime Complete: Yes

## First command by option
- No VM: `.\scripts\Run-NoVM-Mode.ps1`
- 1 VM: run section A/B in docs/10-command-pack.md
- 2 VMs: run section A/B/C in docs/10-command-pack.md
- Full lab: run full sequence in docs/10-command-pack.md and docs/02-build-guide.md

## Always update status after any run
- docs/13-project-status-board.md
- docs/12-runtime-pending-checklist.md
- docs/07-validation-checklist.md
