# 07 - Validation Checklist and Evidence

## Core infrastructure checks
- [ ] Domain `atlaslab.local` is healthy and reachable
- [ ] `ATLAS-DC1` advertises AD DS and DNS services
- [ ] `ATLAS-FS1` joined to domain and resolvable by DNS
- [ ] Clients receive DHCP leases in expected range
- [ ] Configuration baseline export generated in `baselines/<timestamp>`
- [ ] Core services backup generated in `backups/<timestamp>`
- [ ] Maintenance cycle log generated in `logs/maintenance`
- [ ] Scheduled tasks exist for weekly maintenance and cleanup

## AD checks
- [ ] OUs created according to design
- [ ] Department users created and enabled
- [ ] Global and domain local groups configured
- [ ] Group nesting follows AGDLP

## DNS checks
- [ ] Forward and reverse zones present
- [ ] Host records resolve for DC and file server
- [ ] Client DNS points to domain controller
- [ ] DNS aging/scavenging readiness reviewed with script output

## DHCP checks
- [ ] Scope active and authorized
- [ ] Scope options configured (router, DNS, domain)
- [ ] Active leases visible for clients
- [ ] Reservations applied for managed endpoints

## DFS and file services checks
- [ ] Namespace `\\atlaslab.local\Departments` available
- [ ] Department folder targets accessible by correct groups
- [ ] Unauthorized user access denied

## Print services checks
- [ ] Printer queue created and published in AD
- [ ] Print permissions applied by groups
- [ ] Test page prints from client

## GPO checks
- [ ] Security baseline GPO applied
- [ ] Restriction GPO applied to workstation OU
- [ ] Drive map policy works by department group
- [ ] `gpresult` confirms expected policy application

## Troubleshooting evidence package
Capture and store the following in a portfolio folder:
- [ ] Automated evidence export generated in `evidence/reports/<timestamp>`
- [ ] Client evidence exports generated in `evidence/client-reports/<host>-<timestamp>`
- [ ] Final zipped evidence bundle generated in `evidence/packages`
- [ ] DNS/DHCP drill run and rollback outputs captured
- [ ] Screenshots of ADUC OU/group/user structure
- [ ] `ipconfig /all` from working client
- [ ] DNS test outputs (`Resolve-DnsName`, `nslookup`)
- [ ] DHCP scope/lease screenshots
- [ ] DFS namespace and permissions screenshots
- [ ] GPO report (`gpresult /h`)
- [ ] Incident notes for each scenario in `docs/06-troubleshooting-scenarios.md`

## Suggested evidence naming
- `evidence/01-ad-structure.png`
- `evidence/02-dhcp-lease.png`
- `evidence/03-dns-resolution.txt`
- `evidence/04-gpo-result.html`
- `evidence/05-scenario-user-login-fix.md`

## Runtime pending mode
If VM/cloud runtime is not available yet:
- [x] Reviewed expected outputs in `docs/11-simulated-execution-log.md`
- [x] Filled simulated incident reports in `evidence/reports/simulated-scenario-*.md`
- [x] Tracked open runtime tasks in `docs/12-runtime-pending-checklist.md`
