# Lab guide

This guide walks you through building the network in nine phases. Each phase has a goal, the tasks, hints for the less familiar commands, and a check to run before you move on.

The hints show syntax, not finished configs. Work out the rest from the [addressing plan](docs/addressing-plan.md) and the [security policy](docs/security-policy.md). That's what makes the finished repo your own work.

**Before you start**

- **Software:** Cisco Packet Tracer 8.2 or newer.
- **Time:** about 8–12 hours, spread over a few sessions.
- **Saving:** save the file as `lab/secure-branch-network.pkt` and save often.
- **Git:** commit after each phase with a clear message, such as `Phase 3: VLANs and trunk hardening`. A history of small commits shows how you built it.
- **If a command is rejected:** Packet Tracer doesn't support every IOS feature. Write down what it rejected and how you worked around it. That's good material for the README.

---

## Phase 1: Build the topology

**Goal:** every device placed, named and cabled.

1. Add three ISR4331 routers (R1, R2, ISP) and two 2960-24TT switches (SW1, SW2).
2. Add the end devices from the addressing plan: Staff-PC1, Staff-PC2, Web-Srv, Log-Srv, Guest-Laptop, Admin-PC, Branch-PC1 and Public-Web.
3. Cable them using the interface tables in the addressing plan. Copper straight-through works for every link.
4. Group the devices visually into HQ, Branch and Internet. Packet Tracer's rectangle and note tools work well for this.

**Check:** every link shows on both ends (link lights turn green once interfaces are up and configured).

---

## Phase 2: Base configuration and device hardening

**Goal:** all five network devices are hardened and reachable only over SSH (policy P3 and P4). Do this on R1, R2, ISP, SW1 and SW2.

Tasks:

- Set the hostname and turn off DNS lookups of mistyped commands.
- Set the domain name and generate a 2048-bit RSA key.
- Enable SSH version 2.
- Set a minimum password length of 10, then an `enable secret` and a local `admin` user with a secret.
- Encrypt any plain-text passwords.
- Block logins for 120 seconds after 3 failures within 60 seconds.
- Add a login banner.
- On the console and VTY lines: use the local user, time out after 5 minutes idle, and allow only SSH on VTY.

Hints:

```
no ip domain-lookup
ip domain-name rondout.internal
security passwords min-length 10
username admin privilege 15 secret <your-secret>
crypto key generate rsa          (enter 2048 when asked)
ip ssh version 2
login block-for 120 attempts 3 within 60
banner motd # Authorized access only. Activity is monitored. #
line vty 0 4
 login local
 transport input ssh
 exec-timeout 5 0
```

Routers usually have `line vty 0 4`; the 2960 has `line vty 0 15`.

**Check:**
- `show ip ssh` shows SSH enabled, version 2.0.
- `show running-config` shows no plain-text passwords.

---

## Phase 3: VLANs, trunks and access ports

**Goal:** the switches are segmented and hardened (P8, P9).

Tasks on SW1 (and the matching subset on SW2):

1. Create VLANs 10, 20, 30, 99 and 999 with the names from the addressing plan. SW2 needs 40, 99 and 999.
2. Make Gi0/1 a static trunk: turn off DTP negotiation, set native VLAN 999 and allow only the VLANs in use.
3. Assign the access ports. Turn on PortFast and BPDU Guard on every access port.
4. Put every unused port in VLAN 999 and shut it down.
5. Give the switch a management address on VLAN 99 and a default gateway.

Hints:

```
interface gi0/1
 switchport mode trunk
 switchport trunk native vlan 999
 switchport trunk allowed vlan 10,20,30,99
 switchport nonegotiate
interface range fa0/7 - 24 , gi0/2
 switchport mode access
 switchport access vlan 999
 shutdown
interface vlan 99
 ip address 10.10.99.2 255.255.255.0
ip default-gateway 10.10.99.1
```

```
spanning-tree portfast
spanning-tree bpduguard enable
```

**Check:**
- `show vlan brief` shows the right ports in each VLAN.
- `show interfaces trunk` shows native 999 and the allowed list.
- `show interfaces gi0/1 switchport` shows Negotiation of Trunking: Off.

---

## Phase 4: Routing, DHCP and NAT

**Goal:** every site can route to every other site and out to the simulated internet.

Tasks:

1. **R1 and R2 trunks:** create the subinterfaces from the addressing plan with 802.1Q tags. Add a `.999` subinterface with no IP address, marked as the native VLAN, so the router matches the switch.
2. **DHCP:** R1 serves STAFF and GUEST, and R2 serves BRANCH-STAFF. Exclude .1–.10 in each subnet. Guests get 203.0.113.10 as their DNS server; staff get 10.10.20.10.
3. **OSPF:** run process 1, area 0 on R1 and R2. Make every interface passive except the R1–R2 link. Set router IDs 1.1.1.1 and 2.2.2.2.
4. **OSPF authentication:** turn on MD5 authentication on both ends of the R1–R2 link with the same key.
5. **Default route:** add a static default route on R1 pointing at the ISP, and have OSPF advertise it to R2.
6. **NAT:** on R1, create a standard ACL named `NAT-INSIDE` that permits 10.10.0.0/16 and 10.20.0.0/16, and translate those addresses to G0/0/0's address (PAT). Mark the inside and outside interfaces. Remember that R1's link to R2 is also an inside interface, or branch traffic won't be translated.
7. **ISP:** address both interfaces and add no routes back to the 10.x networks. The ISP should only know about 198.51.100.0/30 and 203.0.113.0/24, like a real ISP.
8. Turn off CDP on R1's interface facing the ISP.

Hints:

```
interface g0/0/1.999
 encapsulation dot1Q 999 native
ip dhcp excluded-address 10.10.10.1 10.10.10.10
ip dhcp pool STAFF
 network 10.10.10.0 255.255.255.0
 default-router 10.10.10.1
 dns-server 10.10.20.10
router ospf 1
 passive-interface default
 no passive-interface g0/0/2
 default-information originate
interface g0/0/2
 ip ospf authentication message-digest
 ip ospf message-digest-key 1 md5 <your-key>
ip nat inside source list NAT-INSIDE interface g0/0/0 overload
```

**Check:**
- `show ip ospf neighbor` on R2 shows R1 in FULL state.
- `show ip ospf interface g0/0/0` on R2 shows message digest authentication enabled.
- `show ip route` on R2 shows an `O*E2` default route.
- Staff-PC1, Guest-Laptop and Branch-PC1 get DHCP addresses.
- Every PC can ping 203.0.113.10, and `show ip nat translations` on R1 shows entries.

---

## Phase 5: Services, logging and time

**Goal:** the servers work and every network device logs centrally with correct timestamps (P10).

1. **Web-Srv (10.10.20.10):** turn on HTTP and HTTPS and edit `index.html` to say something like "Rondout Outfitters Intranet". Turn on DNS with the two records from the addressing plan.
2. **Log-Srv (10.10.20.20):** turn on Syslog and NTP; turn off the other services.
3. **Public-Web (203.0.113.10):** turn on HTTP with a page that says "Public internet site". Turn on DNS with the `www.example.com` record.
4. **On R1, R2, SW1 and SW2:** add timestamps to log messages, point NTP and logging at Log-Srv. Leave the ISP out; it stands in for someone else's network.

Hints:

```
service timestamps log datetime msec
ntp server 10.10.20.20
logging host 10.10.20.20
```

Some Packet Tracer versions use `logging 10.10.20.20` instead of `logging host`.

**Check:**
- `show ntp status` shows synchronized. This can take a minute; use Fast Forward Time.
- Shut and re-enable an unused interface on R2, then look for the message in Log-Srv's Syslog service.

**Before Phase 6:** this is the time to run attack test T2 once without protection, so your write-up can show before and after.

---

## Phase 6: Layer 2 security

**Goal:** stop rogue devices and rogue DHCP servers (P5, P6).

1. **Port security on SW1 Fa0/1–6 and SW2 Fa0/1:** sticky MAC learning, a maximum of 1 address, shutdown on violation.
2. **DHCP snooping:** enable it on SW1 for VLANs 10 and 30, and on SW2 for VLAN 40. Trust only the trunk to the router.

Hints:

```
switchport port-security
switchport port-security maximum 1
switchport port-security mac-address sticky
switchport port-security violation shutdown
ip dhcp snooping
ip dhcp snooping vlan 10,30
no ip dhcp snooping information option
interface gi0/1
 ip dhcp snooping trust
```

`no ip dhcp snooping information option` stops the switch from adding option 82 to DHCP requests. The router's DHCP server would otherwise drop them, and clients would stop getting addresses.

**Check:**
- `show port-security` lists the protected ports.
- After a PC renews its address, `show ip dhcp snooping binding` shows its lease.

**Stretch:** try Dynamic ARP Inspection (`ip arp inspection vlan 10,30` plus `ip arp inspection trust` on the trunk). If your Packet Tracer version rejects it, note in the README that you'd add it on real hardware and why.

---

## Phase 7: Access control lists

**Goal:** turn the policy into ACLs (P1, P2, P3). Read the ACL design notes at the end of the [security policy](docs/security-policy.md) first.

### Worked example: GUEST-IN (policy P1)

```
ip access-list extended GUEST-IN
 permit udp any any eq 67
 deny ip 10.10.30.0 0.0.0.255 10.0.0.0 0.255.255.255
 permit ip 10.10.30.0 0.0.0.255 any
interface g0/0/1.30
 ip access-group GUEST-IN in
```

Line by line:

1. Allow DHCP. A new guest has no address yet, so without this line guests can't get online at all.
2. Block guests from every private 10.x network, including the other VLANs and the branch.
3. Allow everything else, which here means the internet.

### Your turn

| ACL | Type | Apply to | Policy |
|---|---|---|---|
| `STAFF-IN` | Extended | R1 G0/0/1.10, inbound | P2 |
| `BRANCH-IN` | Extended | R2 G0/0/1.40, inbound | P2 |
| `MGMT-ONLY` | Standard | `access-class MGMT-ONLY in` on the VTY lines of R1, R2, SW1 and SW2 | P3 |

Tips for `STAFF-IN` and `BRANCH-IN`:

- Start with the DHCP permit, as in the example.
- Permit HTTP (80), HTTPS (443) and DNS (UDP 53) to 10.10.20.10. Also permit ping to it, so you can troubleshoot.
- Then deny the rest of the server VLAN, the guest VLAN and both management VLANs.
- End by permitting everything else, so staff keep internet access and the two sites can reach each other.

`MGMT-ONLY` only needs to permit 10.10.99.0/24 and 10.20.99.0/24.

**Check:** run the connectivity tests C1–C14 in the [test plan](docs/test-plan.md). Watch `show access-lists` while you test. If something is blocked that shouldn't be, the match counters show which line caught it.

---

## Phase 8: Attack simulations

Run T1–T7 in the [test plan](docs/test-plan.md). Save screenshots and command output in `evidence/` as you go (see `evidence/README.md` for naming).

---

## Phase 9: Publish

1. Export each device's running config into `configs/` and redact it (see `configs/README.md`).
2. Fill in the results tables in the test plan and README.
3. Write the "What I learned" section in the README.
4. Update the status line at the top of the README.
5. Commit, push, and pin the repo on your GitHub profile.
6. Add it to the Projects section of your LinkedIn profile and to Featured, and write a short post about one thing you found.

## Stretch goals

- **RADIUS:** authenticate logins against a RADIUS server (Packet Tracer's Server has an AAA service), with the local user as a fallback.
- **Guest Wi-Fi:** add a wireless access point for guests using WPA2.
- **IPv6:** dual-stack one VLAN and repeat the ACL tests with IPv6 ACLs.
- **ACL logging:** add `log` to the deny lines and show the resulting syslog entries.
