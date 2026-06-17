# 12 - Runtime Pending Validation Checklist

## Status model
- Build Complete: scripts and documentation finalized.
- Runtime Pending: requires VM/cloud execution for live verification.
- Runtime Complete: live outputs/evidence captured and checked.

## A) Infrastructure runtime pending
- [ ] Hypervisor or cloud VM environment available
- [ ] ATLAS-DC1 deployed and reachable
- [ ] ATLAS-FS1 deployed and reachable
- [ ] ATLAS-CL1 and ATLAS-CL2 deployed and reachable
- [ ] All nodes on same lab subnet (`10.20.30.0/24`)

## B) Identity and services runtime pending
- [ ] AD DS forest promoted for `atlaslab.local`
- [ ] DNS zones and SRV records verified live
- [ ] DHCP scope active and issuing leases live
- [ ] DFS namespace and folder targets verified live
- [ ] Print queue published and accessible live
- [ ] GPO application confirmed by `gpresult` from clients

## C) Operations runtime pending
- [ ] `Run-DC1-PostPromotion.ps1` completed without blocking errors
- [ ] `Run-Client-Validation.ps1` completed on CL1 and CL2
- [ ] `Invoke-MaintenanceCycle.ps1` generated logs and artifacts
- [ ] Scheduled tasks registered and visible in Task Scheduler
- [ ] Retention cleanup tested with non-production sample data

## D) Troubleshooting runtime pending
- [ ] DNS drill injected and rolled back successfully
- [ ] DHCP drill injected and rolled back successfully
- [ ] Account lockout scenario validated and remediated
- [ ] Permission denied scenario validated and remediated

## E) Evidence runtime pending
- [x] Server/no-VM evidence folder generated (`evidence/reports/no-vm-20260616-174203`)
- [ ] Client evidence folders generated (`evidence/client-reports/...`)
- [ ] Baseline folder generated (`baselines/<timestamp>`)
- [ ] Backup folder generated (`backups/<timestamp>`)
- [x] Final package zip generated (`evidence/packages/atlas-evidence-20260616-174203.zip`)
- [x] Validation checklist updated in `docs/07-validation-checklist.md`

## Exit criteria
Mark `Runtime Complete: Yes` only when all items above are checked and artifacts exist in project paths.






