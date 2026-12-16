# Evidence

Screenshots and saved command output from the tests in [docs/test-plan.md](../docs/test-plan.md).

## Naming

Start each file with the test ID so it sorts next to its test:

| Example | Shows |
|---|---|
| `T1-port-security-violation.png` | `show port-security interface fa0/2` after the rogue laptop was connected |
| `T1-syslog.png` | The violation message on Log-Srv |
| `T2-before-rogue-lease.png` | Staff-PC1 getting gateway 10.10.10.66 before DHCP snooping |
| `T2-after-legit-lease.png` | Staff-PC1 getting 10.10.10.1 after DHCP snooping |
| `C11-guest-blocked.txt` | `show access-lists GUEST-IN` with the deny counter |

## Tips

- Crop screenshots to the window or output that matters.
- For CLI output, a text file is better than a screenshot because it's searchable. Paste the output into a `.txt` file.
- Link each file from the Evidence column of the test plan, for example `[screenshot](../evidence/T1-syslog.png)`.
