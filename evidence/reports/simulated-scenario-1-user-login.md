# Simulated Incident Report - Scenario 1 User Cannot Log In

## Incident metadata
- Date/Time: 2026-06-16 10:15
- Affected user: john.smith
- Affected endpoint: ATLAS-CL1
- Reported by: Helpdesk Queue

## Symptoms observed
- User received "account locked out" at Windows sign-in.
- Domain authentication failed while network connectivity remained normal.

## Investigation steps
1. Checked account lock and status in AD.
2. Confirmed repeated bad password attempts.
3. Verified no account disablement policy change applied.

## Commands and outputs
```powershell
Get-ADUser john.smith -Properties LockedOut,Enabled,BadLogonCount,LastBadPasswordAttempt
Search-ADAccount -LockedOut
```

Key output (simulated):
```text
SamAccountName : john.smith
Enabled        : True
LockedOut      : True
BadLogonCount  : 7

LockedOut Accounts:
john.smith
```

## Root cause
- Repeated stale credential attempts from a mapped drive session triggered account lockout threshold.

## Remediation performed
- Unlocked account.
- Reset temporary password and forced change at next logon.
- Cleared stored credentials on client.

## Validation
- [x] User can log in successfully
- [x] No recurring lockouts after testing window

## Lessons learned / prevention
- Review lockout threshold with helpdesk runbook.
- Add client-side credential manager check to first-line triage.
