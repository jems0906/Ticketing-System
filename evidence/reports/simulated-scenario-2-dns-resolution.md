# Simulated Incident Report - Scenario 2 DNS Not Resolving

## Incident metadata
- Date/Time: 2026-06-16 11:05
- Affected hostname/service: atlas-fs1.atlaslab.local
- Affected clients: ATLAS-CL1, ATLAS-CL2
- Reported by: User ticket escalation

## Symptoms observed
- Users unable to access department DFS paths.
- Name lookup for file server failed, ping by IP succeeded.

## Investigation steps
1. Verified client DNS server settings.
2. Queried DNS records and service state on DC.
3. Re-tested resolution after service/record correction.

## Commands and outputs
```powershell
ipconfig /all
Resolve-DnsName atlas-fs1.atlaslab.local
Get-Service DNS
```

Key output (simulated):
```text
DNS Servers . . . . . . . . . . : 1.1.1.1
Resolve-DnsName : atlas-fs1.atlaslab.local : DNS name does not exist
Status : Running
```

## Root cause
- Client DNS was manually set to external resolver, bypassing domain DNS.

## Remediation performed
- Reset client DNS to 10.20.30.10.
- Flushed DNS cache and renewed network lease.
- Confirmed host A record present in domain zone.

## Validation
- [x] Name resolution restored
- [x] Group policy and domain resource access succeed

## Lessons learned / prevention
- Enforce DNS settings via DHCP option 006 and GPO where applicable.
- Include DNS server check in client preflight.
