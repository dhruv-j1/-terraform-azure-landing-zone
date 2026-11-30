# Design decisions

| Decision | Reason |
|---|---|
| Separate state per environment | Keeps dev, test and prod changes apart. |
| Azure Blob remote state | Central state storage with lease-based locking. |
| Shared network and compute modules | Reuses the same baseline across environments. |
| Optional private VM | Shows the compute module without VM cost by default. |
| Policy starts in Audit | Gives time to review compliance before enforcing Deny. |
| GitHub OIDC | Avoids long-lived Azure credentials in GitHub. |
| Manual apply with reviewer gate | Keeps changes deliberate. |
| Scheduled plan only | Detects drift without making unreviewed changes. |
