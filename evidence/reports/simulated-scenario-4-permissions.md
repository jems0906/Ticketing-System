# Simulated Incident Report - Scenario 4 Share Permission Denied

## Incident metadata
- Date/Time: 2026-06-16 13:00
- Affected user(s): emily.nguyen
- Affected path: \\atlaslab.local\Departments\HR
- Reported by: HR operations team

## Symptoms observed
- User can browse namespace but access to HR folder denied.
- Other HR users unaffected.

## Investigation steps
1. Reviewed user group membership.
2. Reviewed NTFS ACLs on HR share target.
3. Confirmed token refresh after membership correction.

## Commands and outputs
```powershell
Get-ADPrincipalGroupMembership emily.nguyen
icacls D:\Shares\HR
```

Key output (simulated):
```text
Groups: Domain Users, GG_IT_Users
D:\Shares\HR BUILTIN\Administrators:(F)
             ATLASLAB\DLG_HR_Share_RW:(M)
```

## Root cause
- User was incorrectly assigned to IT global group instead of HR global group.

## Remediation performed
- Removed user from GG_IT_Users.
- Added user to GG_HR_Users (nested to DLG_HR_Share_RW).
- User signed out/in to refresh access token.

## Validation
- [x] Authorized users can access resource
- [x] Unauthorized users remain blocked

## Lessons learned / prevention
- Add department-group verification to onboarding checklist.
- Use periodic membership drift review.
