# Simulated Incident Report - Scenario 3 DHCP IP Addressing Issue

## Incident metadata
- Date/Time: 2026-06-16 12:10
- Affected client(s): ATLAS-CL2
- Scope/network: 10.20.30.0/24
- Reported by: Endpoint monitoring alert

## Symptoms observed
- Client received APIPA address 169.254.x.x.
- Domain resources unavailable from affected workstation.

## Investigation steps
1. Checked client adapter and lease state.
2. Verified scope status and available leases on DC.
3. Tested release/renew after scope correction.

## Commands and outputs
```powershell
ipconfig /all
Get-DhcpServerv4Scope
Get-DhcpServerv4Lease -ScopeId 10.20.30.0
```

Key output (simulated):
```text
IPv4 Address. . . . . . . . . . : 169.254.88.42
State : Inactive
Lease count: 0
```

## Root cause
- DHCP scope was present but inactive after service restart.

## Remediation performed
- Activated DHCP scope.
- Verified options (router/DNS/domain).
- Renewed client lease.

## Validation
- [x] Client receives valid IP, gateway, DNS
- [x] Client can reach domain resources

## Lessons learned / prevention
- Add scope-state check to post-maintenance health validation.
- Alert on inactive scope condition.
