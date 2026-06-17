# Evidence Folder Guide

Use this folder to store technical proof artifacts for validation, troubleshooting, and operations review.

## Recommended structure
- `screenshots/` for ADUC, DHCP, DNS, DFS, and GPO screenshots
- `reports/` for scenario reports and command outputs
- `gpresult/` for Group Policy HTML reports

## File naming
Use consistent names and timestamps:
- `YYYYMMDD-ad-structure.png`
- `YYYYMMDD-dhcp-leases.png`
- `YYYYMMDD-dns-resolution.txt`
- `YYYYMMDD-gpresult.html`
- `YYYYMMDD-scenario1-user-login.md`

## Required evidence checklist
Reference `docs/07-validation-checklist.md` and ensure every checkbox has supporting evidence.

## Simulated artifacts (no runtime infrastructure)
Use the following as temporary placeholders until live VM/cloud outputs are available:
- `evidence/reports/simulated-scenario-1-user-login.md`
- `evidence/reports/simulated-scenario-2-dns-resolution.md`
- `evidence/reports/simulated-scenario-3-dhcp-ip-issue.md`
- `evidence/reports/simulated-scenario-4-permissions.md`
