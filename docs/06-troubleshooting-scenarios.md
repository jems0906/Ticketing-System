# 06 - Troubleshooting Scenarios

Use these scenarios as interview-grade evidence. For each, record symptoms, commands, root cause, fix, and validation.

## Scenario 1: User cannot log in
### Symptoms
- User receives logon failure message
- Account appears locked or disabled

### Investigation
```powershell
Get-ADUser j.smith -Properties LockedOut,Enabled,BadLogonCount,LastBadPasswordAttempt
Search-ADAccount -LockedOut
```

### Likely causes
- Account locked due to bad password attempts
- Account disabled
- Incorrect OU or group-based logon restrictions

### Fix
```powershell
Unlock-ADAccount j.smith
Enable-ADAccount j.smith
```
Reset password if needed and force change at next sign-in.

### Validate
- User logs in from domain-joined client
- Event logs show successful logon

## Scenario 2: DNS not resolving
### Symptoms
- `ping atlas-fs1` fails by name
- Domain join/policy updates fail

### Investigation
```powershell
ipconfig /all
Resolve-DnsName atlas-fs1.atlaslab.local
Get-Service DNS
```

### Likely causes
- Client using wrong DNS server
- Missing A/PTR record
- DNS service stopped

### Fix
- Set client DNS to `10.20.30.10`
- Restart DNS service if stopped
- Add missing DNS records

### Validate
```powershell
ipconfig /flushdns
Resolve-DnsName atlas-fs1.atlaslab.local
```

## Scenario 3: IP addressing issues
### Symptoms
- Client has APIPA (`169.254.x.x`)
- Cannot reach domain resources

### Investigation
```powershell
ipconfig /all
Get-DhcpServerv4Scope
Get-DhcpServerv4Lease -ScopeId 10.20.30.0
```

### Likely causes
- DHCP scope exhausted or inactive
- DHCP service stopped
- VLAN/network mismatch

### Fix
- Activate scope and expand range if needed
- Restart DHCP Server service
- Correct network binding

### Validate
```powershell
ipconfig /release
ipconfig /renew
ipconfig /all
```

## Scenario 4: Permission denied to shared folder
### Symptoms
- User can browse DFS namespace but cannot open folder

### Investigation
```powershell
Get-ADPrincipalGroupMembership j.smith
icacls D:\Shares\HR
```

### Likely causes
- Missing membership in required group
- NTFS ACL does not include domain local permission group
- Access token stale (user needs re-logon)

### Fix
- Add user to proper global group
- Ensure global group nested in domain local ACL group
- Correct NTFS and share ACLs

### Validate
- Re-logon user and re-test access to DFS path
