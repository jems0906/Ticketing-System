# 15 - Minimum 2-VM Completion Checklist

## Scope
This checklist is for ATLAS-DC1 + ATLAS-CL1 only.

## Infrastructure
- [ ] ATLAS-DC1 installed and running
- [ ] ATLAS-CL1 installed and running
- [ ] Same virtual network and subnet
- [ ] DC static IP set to 10.20.30.10

## AD and identity
- [ ] Domain atlaslab.local promoted
- [ ] OUs and groups created by script
- [ ] Users imported from users.csv
- [ ] Client joined to domain

## DNS and DHCP
- [ ] Client resolves atlas-dc1.atlaslab.local
- [ ] DHCP lease received by CL1
- [ ] DHCP options include domain DNS server
- [ ] DNS scavenging readiness reviewed

## Policy and access
- [ ] gpresult output generated from CL1
- [ ] GPO baseline policies visible on CL1
- [ ] At least one access-control scenario validated

## Drill and recovery
- [ ] DNS drill injected and rolled back
- [ ] DHCP drill injected and rolled back

## Operations and artifacts
- [ ] Baseline export created
- [ ] Core backup created
- [ ] Server evidence export created
- [ ] Client evidence export created
- [ ] Evidence package zip created

## Documentation closure
- [ ] docs/07-validation-checklist.md updated
- [ ] docs/12-runtime-pending-checklist.md updated
- [ ] docs/13-project-status-board.md lifecycle updated
