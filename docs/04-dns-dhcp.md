# 04 - DNS and DHCP

## DNS configuration
### Zones
- Forward lookup zone: `atlaslab.local` (AD-integrated)
- Reverse lookup zone: `30.20.10.in-addr.arpa`

### Aging and scavenging baseline
- Enable server scavenging with a recurring schedule (for lab: every 7 days).
- Enable zone aging on `atlaslab.local`.
- Recommended lab intervals:
	- No-refresh interval: 7 days
	- Refresh interval: 7 days

### Key records
- Host (A): `atlas-dc1 -> 10.20.30.10`
- Host (A): `atlas-fs1 -> 10.20.30.20`
- Verify SRV records for AD services in `_msdcs.atlaslab.local`

### DNS validation commands
```powershell
Resolve-DnsName atlas-dc1.atlaslab.local
Resolve-DnsName atlas-fs1.atlaslab.local
nslookup atlaslab.local
.\scripts\Test-DnsScavengingReadiness.ps1
```

## DHCP configuration
### Scope design
- Scope name: `Atlas-Client-Scope`
- Network: `10.20.30.0/24`
- Start/End: `10.20.30.100 - 10.20.30.199`
- Exclusions: `10.20.30.1-10.20.30.99` and `10.20.30.200-10.20.30.254`

### Scope options
- Router: `10.20.30.1`
- DNS server: `10.20.30.10`
- DNS domain: `atlaslab.local`

### Reservations and exclusions strategy
- Keep infrastructure addresses (DC, file server, print server) outside dynamic pool or reserved explicitly.
- Use reservations for key managed endpoints (admin workstations, IT test clients).
- Keep at least 10 percent of scope unallocated for temporary growth and troubleshooting.

Sample reservation import:
```powershell
.\scripts\Set-DhcpReservations.ps1 -CsvPath .\data\dhcp-reservations.csv
```

CSV format:
- `Name,ScopeId,IPAddress,ClientId,Description`
- Example `ClientId` format: `08-00-27-AA-BB-01`

### DHCP validation commands
```powershell
Get-DhcpServerv4Scope
Get-DhcpServerv4Lease -ScopeId 10.20.30.0
Get-DhcpServerv4Reservation -ScopeId 10.20.30.0
ipconfig /release
ipconfig /renew
ipconfig /all
```

## Fault injection drills (client-side)
Run on a domain-joined client in elevated PowerShell.

Check current state:
```powershell
.\scripts\Invoke-DnsDhcpDrill.ps1
```

Inject DNS misconfiguration:
```powershell
.\scripts\Invoke-DnsDhcpDrill.ps1 -InjectDnsMisconfig
```

Inject DHCP lease disruption:
```powershell
.\scripts\Invoke-DnsDhcpDrill.ps1 -InjectDhcpLeaseIssue
```

Rollback to saved adapter state:
```powershell
.\scripts\Invoke-DnsDhcpDrill.ps1 -Rollback
```

During drill validation, confirm expected failure and recovery:
```powershell
Resolve-DnsName atlas-fs1.atlaslab.local
ipconfig /all
gpupdate /force
```

## Common operational checks
- DHCP server authorized in AD
- DNS service running on DC
- Client DNS points to DC, not external resolver
- No conflicting static IP in DHCP range
- DNS aging/scavenging is enabled and stale records are reviewed regularly
- Reservations are documented and match actual client MAC addresses
