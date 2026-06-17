# 05 - DFS, Print, and GPO

## DFS setup
### Namespace
- Namespace server: `ATLAS-DC1`
- Namespace path: `\\atlaslab.local\Departments`

### Folder targets on ATLAS-FS1
- `D:\Shares\HR`
- `D:\Shares\IT`
- `D:\Shares\Finance`

### Permissions model
- Share permissions: change/read by domain local groups
- NTFS ACLs: least privilege, inherited from root where possible

## Print Services setup
1. Install Print Server role.
2. Add a lab printer queue.
3. Publish printer in AD.
4. Assign permissions with security groups.

PowerShell examples:
```powershell
Get-Printer
Get-PrintQueue
```

## Group Policy baseline
### Security GPO
- Enforce firewall enabled
- Disable guest account
- Audit logon events

### Restriction GPO
- Deny access to Control Panel for standard users
- Disable local admin rights for normal users

### Mapping GPO
- Drive mapping using group targeting:
  - HR -> `\\atlaslab.local\Departments\HR`
  - IT -> `\\atlaslab.local\Departments\IT`
  - Finance -> `\\atlaslab.local\Departments\Finance`

## Validation
```powershell
gpupdate /force
gpresult /h C:\Temp\gpresult.html
```
Open report and verify expected GPOs are applied.
