# 17 - Minimum 1-DC + Host-Client Checklist

## Scope
One domain controller VM plus host-based simulated client artifacts.

## DC runtime checks
- [ ] ATLAS-DC1 deployed
- [ ] Domain `atlaslab.local` promoted
- [ ] AD structure created by script
- [ ] Users imported successfully
- [ ] DNS service running and resolving domain records
- [ ] DHCP scope configured and active
- [ ] Baseline export generated
- [ ] Core backup generated
- [ ] Server evidence export generated
- [ ] Maintenance cycle run completed

## Host/client fallback checks
- [ ] No-VM workflow executed (`Run-NoVM-Mode.ps1`)
- [ ] Simulated incident reports copied into no-VM session folder
- [ ] No-VM summary generated

## Packaging checks
- [ ] Final evidence package zip generated
- [ ] Package contains server evidence and simulated artifacts

## Documentation checks
- [ ] `docs/07-validation-checklist.md` updated where applicable
- [ ] `docs/12-runtime-pending-checklist.md` updated
- [ ] `docs/13-project-status-board.md` updated to partial runtime state

## Exit condition
- Build Complete remains checked.
- Runtime Pending remains open for domain-joined client validation until a second VM or cloud client is available.
