# Example handoff report

Fictional training record for ticket DEMO-014. The example team requires 20 GiB free and Microsoft Edge.

```text
Workstation handoff | LAB-LAPTOP-014 | 2026-06-02 09:30
[INFO] Windows release: 24H2 (build 26100)
[REVIEW] System drive C:\: 12.4 GiB available (minimum 20 GiB).
[PASS] Machine-wide app registration found: Microsoft Edge.
Next step: resolve REVIEW items and complete the handoff checklist.
```

| Manual verification | Technician finding |
| --- | --- |
| Device and OS | Device name and asset tag match the ticket. Build matches the lab baseline. |
| Updates | Approved updates applied and restart completed. |
| Enrollment and encryption | Lab management console shows enrollment and encryption active. |
| Sign-in and network | Test user signed in and opened the internal help page. |
| Required apps and peripherals | Edge launched and the assigned charger worked. No dock assigned. |

**Decision: Hold.** Technician Alex will review storage usage with the desktop team, then rerun the disk check. Release the laptop once the ticket records at least 20 GiB available and technician sign-off.
