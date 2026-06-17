# 19 - Requirements Status Matrix

This matrix maps the original lab request to the current project state.

## Overall status
- Build work: Complete
- No-VM execution path: Complete
- Live VM/cloud runtime: Pending because the required VM environment is not available in this workspace

## Original request items

| Requirement | Status | Evidence / Notes |
| --- | --- | --- |
| Windows Server setup | Done in build artifacts | Documented in build guide and supported by setup scripts |
| Active Directory: create users, groups, OUs | Build complete, live execution pending | Scripts and design docs exist; live domain deployment requires VM runtime |
| DNS configuration | Build complete, live execution pending | DNS docs/scripts are in place; live verification requires VM runtime |
| DHCP configuration | Build complete, live execution pending | DHCP docs/scripts are in place; live verification requires VM runtime |
| File sharing with DFS | Build complete, live execution pending | DFS docs/scripts are in place; live verification requires VM runtime |
| Print services | Build complete, live execution pending | Print docs/scripts are in place; live verification requires VM runtime |
| Group Policy for security and restrictions | Build complete, live execution pending | GPO docs/scripts are in place; live verification requires VM runtime |
| User can’t log in debugging AD | Simulated scenario complete, live scenario pending | Captured in simulated troubleshooting artifacts |
| DNS not resolving troubleshooting | Simulated scenario complete, live scenario pending | Captured in simulated troubleshooting artifacts |
| Network IP issues / DHCP fixes | Simulated scenario complete, live scenario pending | Captured in simulated troubleshooting artifacts |
| Locked accounts / permission issues | Simulated scenario complete, live scenario pending | Captured in simulated troubleshooting artifacts |
| VirtualBox or VMware | Blocked in this workspace | No hypervisor/VM environment is available here |
| Windows Server ISO | Blocked in this workspace | Required for live VM build; not available here |
| Corporate network environment | Simulated only | Project docs model the environment; live deployment is pending |
| Troubleshooting multi-user systems | Build and simulation complete, live runtime pending | Scenarios and evidence templates exist; live validation requires VM runtime |

## What is complete right now
- Project structure and documentation
- Setup and validation scripts
- No-VM workflow and evidence packaging
- Append-only execution history
- Latest-run synchronization for tracking docs

## What remains to reach full runtime completion
- Provision a VM or cloud environment
- Deploy ATLAS-DC1, ATLAS-FS1, ATLAS-CL1, and ATLAS-CL2
- Promote AD DS for `atlaslab.local`
- Validate DNS, DHCP, DFS, Print Services, and GPO live
- Capture live client evidence and baseline/backup artifacts
- Check off [docs/07-validation-checklist.md](docs/07-validation-checklist.md) and [docs/12-runtime-pending-checklist.md](docs/12-runtime-pending-checklist.md)
