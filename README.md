# Windows workstation handoff

Prepare a Windows laptop for a new hire. Run a read-only PowerShell check on the target device, review the findings, and record the hands-on checks in the [handoff checklist](CHECKLIST.md).

## Run the checks

Open Windows PowerShell 5.1 or PowerShell 7 on Windows in this folder and run:

```powershell
.\Test-WorkstationHandoff.ps1
```

The defaults are 20 GiB of available space on the Windows system drive and a machine-wide registration for Microsoft Edge. Adjust them to your team's requirements. Use the exact installed display name for the application. To save a local report:

```powershell
.\Test-WorkstationHandoff.ps1 -MinimumFreeGB 30 -RequiredApp 'Microsoft Edge' |
    Out-File -Encoding utf8 -FilePath "$env:TEMP\handoff-report.txt"
```

## Interpret the results

- **INFO** records the Windows release and build for comparison with your approved baseline.
- **PASS** indicates that the individual check met its configured condition.
- **REVIEW** calls for technician follow-up. The app check only reads machine-wide desktop uninstall entries. Per-user, portable, and Store apps can require manual verification.

See the [fictional example](SAMPLE-HANDOFF.md) for a completed report with an open issue. Keep real device reports in your approved internal ticket system.
