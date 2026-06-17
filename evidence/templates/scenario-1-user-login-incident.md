# Scenario 1 Incident Report - User Cannot Log In

## Incident metadata
- Date/Time:
- Affected user:
- Affected endpoint:
- Reported by:

## Symptoms observed
- 

## Investigation steps
1. 
2. 
3. 

## Commands and outputs
```powershell
Get-ADUser <samAccountName> -Properties LockedOut,Enabled,BadLogonCount,LastBadPasswordAttempt
Search-ADAccount -LockedOut
```

Paste key output:

## Root cause
- 

## Remediation performed
- 

## Validation
- [ ] User can log in successfully
- [ ] No recurring lockouts after testing window

## Lessons learned / prevention
- 
