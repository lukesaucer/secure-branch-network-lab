# Security policy

These are the requirements for Rondout Outfitters' network, written the way a small business would state them, followed by the threat each one addresses and the control that enforces it.

ATT&CK IDs refer to the [MITRE ATT&CK](https://attack.mitre.org/) technique the control helps defend against. NIST CSF 2.0 functions show whether a control mainly protects or helps detect.

## Requirements

| ID | Requirement |
|---|---|
| P1 | Guests can use the internet and nothing inside the company network. |
| P2 | Staff at both sites can use the intranet web server (HTTP, HTTPS) and internal DNS, and the internet. They can't reach other servers, the guest network or the management network. |
| P3 | Only devices on a management VLAN can log in to routers and switches, and only over SSH. |
| P4 | Network devices use strong, non-default credentials, lock out repeated failed logins and log out idle sessions. |
| P5 | Only the approved computer can use each desk port. |
| P6 | Only the company's DHCP server can hand out addresses. |
| P7 | Routers only accept routing updates from routers that know the shared key. |
| P8 | Switch trunks can't be negotiated or abused to reach other VLANs. |
| P9 | Unused switch ports are disabled. |
| P10 | Every network device sends its logs to a central server with accurate timestamps. |

## Threats and controls

| ID | Threat | ATT&CK | Control | CSF |
|---|---|---|---|---|
| P1 | A guest scans or attacks internal systems | T1046 Network Service Discovery | `GUEST-IN` extended ACL on R1 G0/0/1.30 | Protect |
| P2 | A compromised staff PC moves sideways to servers or management | T1046 Network Service Discovery | `STAFF-IN` on R1 G0/0/1.10, `BRANCH-IN` on R2 G0/0/1.40 | Protect |
| P3 | Someone outside IT logs in to a network device | T1078 Valid Accounts | `MGMT-ONLY` standard ACL as `access-class` on every VTY line; `transport input ssh` | Protect |
| P4 | Password guessing against SSH | T1110.001 Password Guessing | `login block-for`, `security passwords min-length`, `exec-timeout`, `enable secret` | Protect, Detect |
| P5 | An attacker plugs in their own device | T1200 Hardware Additions | Port security: sticky MAC, maximum 1, violation shutdown | Protect, Detect |
| P6 | A rogue DHCP server hands out a malicious gateway or DNS server | T1557.003 DHCP Spoofing | DHCP snooping; only the trunk to the router is trusted | Protect |
| P7 | A rogue router injects routes | none | OSPF MD5 authentication; passive interfaces on LAN segments | Protect |
| P8 | VLAN hopping by switch spoofing or double tagging | none | Static trunks, `switchport nonegotiate`, unused native VLAN 999, allowed-VLAN lists | Protect |
| P9 | An attacker uses an open wall jack | T1200 Hardware Additions | Unused ports shut down and placed in VLAN 999 | Protect |
| P10 | Attacks go unnoticed or can't be reconstructed | none | `logging host` and `ntp server` pointing at Log-Srv; `service timestamps` | Detect |

## ACL design notes

- **Where:** extended ACLs go inbound on the subinterface closest to the source, so unwanted traffic is dropped before it is routed.
- **Order matters:** IOS reads an ACL from the top and stops at the first match. Put specific permits before broader denies.
- **Implicit deny:** every ACL ends with an invisible `deny any`. Anything not permitted is dropped, including DHCP.
- **DHCP:** a client asking for an address has no IP yet (source 0.0.0.0). An ACL that only permits the VLAN's subnet will silently break DHCP. Permit UDP port 67 first.
- **Return traffic:** these ACLs only filter traffic coming *from* each VLAN, so replies to allowed requests still get back.
