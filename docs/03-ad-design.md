# 03 - Active Directory Design

## AD goals
- Reflect real organizational structure
- Separate administrative scope with OUs
- Enable scalable permissions with group-based access

## Organizational Units
Top OU:
- `OU=Atlas,DC=atlaslab,DC=local`

Children:
- `OU=Users,OU=Atlas,DC=atlaslab,DC=local`
- `OU=Groups,OU=Atlas,DC=atlaslab,DC=local`
- `OU=Computers,OU=Atlas,DC=atlaslab,DC=local`

Sub-OUs:
- Users: `IT`, `HR`, `Finance`
- Groups: `Security`, `Distribution`
- Computers: `Servers`, `Workstations`

## Group strategy (AGDLP)
1. Add users to department global groups.
2. Nest global groups into resource domain local groups.
3. Assign domain local groups to share/NTFS ACLs.

Example mapping:
- `GG_HR_Users` -> `DLG_HR_Share_RW`
- `GG_IT_Users` -> `DLG_IT_Share_RW`
- `GG_Finance_Users` -> `DLG_Finance_Share_RW`

## User lifecycle tasks
- Onboard: create user, set temporary password, force change at next logon, assign department groups.
- Transfer: update department global group membership.
- Offboard: disable account, remove privileged groups, archive home data.

## Account policies
Domain-level policy recommendations:
- Min password length: 12
- Complexity: enabled
- Max password age: 90 days
- Lockout threshold: 5 invalid attempts
- Lockout duration: 15 minutes

## Administrative model
- Keep Domain Admin usage minimal
- Create delegated admins for OU-specific tasks
- Use separate admin accounts for privileged actions
