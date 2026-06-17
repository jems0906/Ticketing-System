# 01 - Lab Architecture

## Objectives
Create a realistic enterprise core infrastructure environment with centralized identity, naming, addressing, file, and print services.

## Hypervisor options
- VirtualBox
- VMware Workstation

## Host requirements
- CPU: 8+ logical cores recommended
- RAM: 24 GB minimum, 32 GB recommended
- Disk: 200 GB free SSD preferred

## VM layout

### Network
- Internal network name: `AtlasLabNet`
- Subnet: `10.20.30.0/24`
- Gateway: `10.20.30.1` (router VM optional)
- DNS (domain clients): `10.20.30.10`

### Servers
1. `ATLAS-DC1`
   - OS: Windows Server 2022
   - IP: `10.20.30.10`
   - Roles: AD DS, DNS, DHCP, DFS Namespace/Replication, Print Server

2. `ATLAS-FS1`
   - OS: Windows Server 2022
   - IP: `10.20.30.20`
   - Roles: File Server (DFS folder target)

### Clients
1. `ATLAS-CL1`
   - OS: Windows 11
   - IP: DHCP
2. `ATLAS-CL2`
   - OS: Windows 11
   - IP: DHCP

## Domain design
- Forest/Domain: `atlaslab.local`
- NetBIOS: `ATLASLAB`
- Site: `Default-First-Site-Name` (single-site lab)

## OU design
- `OU=Atlas`
  - `OU=Users`
    - `OU=IT`
    - `OU=HR`
    - `OU=Finance`
  - `OU=Groups`
    - `OU=Security`
    - `OU=Distribution`
  - `OU=Computers`
    - `OU=Workstations`
    - `OU=Servers`

## Security group model
Use AGDLP for clear access control:
- Accounts -> Global groups -> Domain Local groups -> Permissions

Example:
- `GG_HR_Users`
- `DLG_HR_Share_RW`
- Share/NTFS permission assigned to domain local group

## Naming standards
- Users: `first.last`
- Groups: `GG_<Dept>_<Purpose>` and `DLG_<Resource>_<Access>`
- GPOs: `GPO_<Scope>_<Purpose>`
- Shares: `\\atlaslab.local\Departments\<Dept>`

## Time sync
Use domain hierarchy (PDC emulator as authoritative source). For lab validation, ensure all VMs are synchronized and timezone is correct.
