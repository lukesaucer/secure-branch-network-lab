# Test plan

Run these after the build is finished (Phase 8 of the [lab guide](../LAB-GUIDE.md)). Fill in the **Result** column with Pass or Fail, and link a screenshot or saved command output in **Evidence**.

A test passes when what happens matches **Expected**, including when the expected result is that traffic is blocked.

## Part 1: Connectivity and policy checks

| ID | From | To / test | Expected | Policy | Result | Evidence |
|---|---|---|---|---|---|---|
| C1 | Staff-PC1 | Browser: `http://10.10.20.10` | Intranet page loads | P2 | | |
| C2 | Staff-PC1 | Browser: `http://intranet.rondout.internal` | Page loads (DNS works) | P2 | | |
| C3 | Staff-PC1 | Browser: `http://www.example.com` | Public page loads (through NAT) | P2 | | |
| C4 | Staff-PC1 | `ping 10.10.20.20` (Log-Srv) | Fails | P2 | | |
| C5 | Staff-PC1 | Ping Guest-Laptop's address | Fails | P2 | | |
| C6 | Staff-PC1 | `ssh -l admin 10.10.10.1` | Refused | P3 | | |
| C7 | Branch-PC1 | Browser: `http://intranet.rondout.internal` | Page loads | P2 | | |
| C8 | Branch-PC1 | Browser: `http://www.example.com` | Public page loads | P2 | | |
| C9 | Branch-PC1 | `ping 10.10.99.10` (Admin-PC) | Fails | P2 | | |
| C10 | Guest-Laptop | Browser: `http://www.example.com` | Public page loads | P1 | | |
| C11 | Guest-Laptop | Browser: `http://10.10.20.10` | Times out | P1 | | |
| C12 | Guest-Laptop | Ping Staff-PC1's address | Fails | P1 | | |
| C13 | Admin-PC | `ssh -l admin` to R1, R2, SW1 and SW2 | All four log in | P3 | | |
| C14 | Public-Web | Ping Staff-PC1's address | Fails (no route to private addresses) | P1 | | |
| C15 | R1, R2, SW1 and SW2 | `show ntp status` | Synchronized to 10.10.20.20 | P10 | | |
| C16 | Log-Srv | Syslog service log | Entries from R1, R2, SW1 and SW2 | P10 | | |

Useful counters while testing: `show access-lists` (each line shows how many packets it matched) and `show ip nat translations`.

## Part 2: Attack simulations

For each one, write down what you did, what happened and what the logs showed. These make the strongest part of the write-up.

### T1: Unauthorized device on a desk port (P5)

1. From Staff-PC2, ping its gateway so SW1 learns its MAC address on Fa0/2.
2. Delete the cable between Staff-PC2 and SW1. Connect Rogue-Laptop to Fa0/2 and give it any address in 10.10.10.0/24.
3. From Rogue-Laptop, ping 10.10.10.1.

**Expected:** Fa0/2 goes into err-disabled and the ping fails.

**Evidence:**
- `show port-security interface fa0/2` (security violation count 1, port status Secure-shutdown)
- `show interfaces status err-disabled`
- the `%PORT_SECURITY-2-PSECURE_VIOLATION` message on Log-Srv

**Clean up:** remove Rogue-Laptop, reconnect Staff-PC2, then `shutdown` and `no shutdown` on Fa0/2.

| Result | Evidence |
|---|---|
| | |

### T2: Rogue DHCP server (P6)

For the strongest write-up, run this once **before** Phase 6 to show the attack working, then again **after** to show it blocked.

1. Add a Server named Rogue-DHCP with address 10.10.10.200/24. Turn on its DHCP service: gateway 10.10.10.66, DNS 10.10.10.66, start address 10.10.10.150.
2. On SW1, temporarily set Fa0/7 to `switchport access vlan 10`, apply the same port-security settings as Fa0/1, and `no shutdown`. Connect Rogue-DHCP to Fa0/7.
3. On Staff-PC1, in the command prompt: `ipconfig /release` then `ipconfig /renew`.

**Expected before DHCP snooping:** Staff-PC1 may get an address from Rogue-DHCP, with gateway 10.10.10.66. That's the attack.

**Expected after DHCP snooping:** Staff-PC1 always gets its lease from R1, with gateway 10.10.10.1.

**Evidence:**
- `ipconfig /all` on Staff-PC1, before and after
- `show ip dhcp snooping binding` on SW1
- optional: Simulation mode showing the rogue DHCPOFFER dropped at Fa0/7

**Clean up:** remove Rogue-DHCP and put Fa0/7 back in VLAN 999, shut down.

| Result (before) | Result (after) | Evidence |
|---|---|---|
| | | |

### T3: Guest trying to reach internal systems (P1)

1. From Guest-Laptop, browse to `http://10.10.20.10` and ping 10.10.20.20.
2. Browse to `http://www.example.com`.

**Expected:** the internal attempts fail and the public site loads.

**Evidence:**
- `show access-lists GUEST-IN` on R1 (the deny line's match count goes up)
- `show ip nat translations` showing the guest's traffic translated to 198.51.100.2

| Result | Evidence |
|---|---|
| | |

### T4: Non-IT user trying to manage a device (P3)

1. From Staff-PC1: `ssh -l admin 10.10.10.1`.
2. From Admin-PC: `ssh -l admin 10.10.99.1`.

**Expected:** Staff-PC1 is refused and Admin-PC logs in.

**Evidence:** `show access-lists MGMT-ONLY` on R1, plus screenshots of both attempts.

| Result | Evidence |
|---|---|
| | |

### T5: SSH password guessing (P4)

1. From Admin-PC, SSH to R1 and enter a wrong password three times within a minute.
2. Immediately try again with the correct password.

**Expected:** R1 enters quiet mode for 120 seconds and refuses every login, even the correct one.

**Evidence:**
- `show login` on R1 from the console, showing quiet mode
- the quiet-mode log message on Log-Srv

**Write-up idea:** quiet mode also locks out the real admin. On real hardware you'd add `login quiet-mode access-class` so the management VLAN can still get in. Explain this trade-off in a sentence.

| Result | Evidence |
|---|---|
| | |

### T6: Unauthenticated routing update (P7)

1. Confirm the R1–R2 neighbor is up: `show ip ospf neighbor` on R2.
2. On R2's G0/0/0, change the key: `ip ospf message-digest-key 1 md5 WrongKey123`. If IOS won't replace the key, remove it with `no ip ospf message-digest-key 1` first.
3. Wait for the dead timer (40 seconds; use Fast Forward Time).

**Expected:** the adjacency drops and R2 loses its OSPF routes, including the default route.

**Evidence:**
- `show ip ospf neighbor` and `show ip route ospf` on R2, before and after
- the adjacency-change log message on Log-Srv

**Clean up:** put the correct key back and confirm the neighbor returns to FULL.

| Result | Evidence |
|---|---|
| | |

### T7: Trunk hardening review (P8)

Packet Tracer can't generate a real VLAN-hopping attack, so this one is a configuration review.

**Evidence:**
- `show interfaces gi0/1 switchport` on SW1 and SW2 (Negotiation of Trunking: Off, trunking native VLAN 999)
- `show interfaces trunk` (allowed VLANs limited to the ones in use)
- `show interfaces status` (unused ports disabled and in VLAN 999)

**Write-up idea:** explain in two or three sentences how switch spoofing and double tagging work, and which setting stops each one.

| Result | Evidence |
|---|---|
| | |
