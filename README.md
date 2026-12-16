# Secure Branch Network Lab

A two-site small-business network built in Cisco Packet Tracer, designed and hardened as a security engineering exercise. Each security control is tied to a threat it addresses and tested with a simulated attack, with the evidence saved in this repository.

<!--
  Status line: update this as you go, e.g. "Status: Phases 1–4 complete" and finally "Status: Complete".
-->
**Status:** In progress

![Network topology](docs/topology.svg)

## Scenario

Rondout Outfitters (a fictional company) has a headquarters in Kingston, NY and a small branch office in New Paltz, NY. The owner wants:

- staff at both sites to reach the internal web server and the internet
- a guest network that can reach the internet and nothing else
- network devices that only IT can manage
- protection against the common things that go wrong on a small-office LAN: rogue devices, rogue DHCP servers, password guessing and spoofed routing updates

The full requirements are in [docs/security-policy.md](docs/security-policy.md).

## What this lab demonstrates

| Area | What I configured |
|---|---|
| Segmentation | VLANs for staff, servers, guests and management; router-on-a-stick inter-VLAN routing |
| Routing | OSPF between sites with MD5 authentication; default route and PAT to the simulated internet |
| Access control | Extended ACLs enforcing the traffic policy; management restricted to the management VLAN |
| Device hardening | SSH v2 only, local AAA, password policy, login brute-force protection, timeouts, banners |
| Layer 2 security | Port security, DHCP snooping, BPDU Guard, hardened trunks, unused ports disabled |
| Monitoring | Centralized syslog and NTP so every device logs with accurate timestamps |

## Security controls and evidence

<!--
  Fill in the "Result" and "Evidence" columns as you complete each test in docs/test-plan.md.
  Link screenshots in evidence/ and configs in configs/.
-->

| Control | Threat it addresses | Test | Result | Evidence |
|---|---|---|---|---|
| Port security (sticky MAC, max 1) | Unauthorized device on a desk port | T1 | | |
| DHCP snooping | Rogue DHCP server redirecting traffic | T2 | | |
| Guest ACL | Guests reaching internal systems | T3 | | |
| Management ACL on VTY lines | Non-IT users accessing network devices | T4 | | |
| Login block-for | SSH password guessing | T5 | | |
| OSPF MD5 authentication | Unauthenticated routing updates | T6 | | |
| Trunk hardening | VLAN hopping through DTP or the native VLAN | T7 | | |

Full test plan, including the connectivity checks: [docs/test-plan.md](docs/test-plan.md)

## Repository layout

```
.
├── README.md               This page
├── LAB-GUIDE.md            Step-by-step build guide
├── lab/                    Packet Tracer file (.pkt)
├── configs/                Exported running-configs (secrets redacted)
├── docs/
│   ├── topology.svg        Network diagram
│   ├── addressing-plan.md  VLANs, subnets, interfaces and port assignments
│   ├── security-policy.md  Requirements, threats and the controls that meet them
│   └── test-plan.md        Connectivity tests and attack simulations
├── evidence/               Screenshots and command output from the tests
└── scripts/
    └── redact-configs.sh   Removes secrets from exported configs before committing
```

## How to open it

1. Install Cisco Packet Tracer 8.2 or newer (free through Cisco Networking Academy).
2. Open `lab/secure-branch-network.pkt`.
3. Device credentials are lab-only and are not stored in this repository.

## What I learned

<!--
  Write 3–5 bullets in your own words once you finish. Good material:
  - something that broke and how you diagnosed it (ACL order, DHCP behind an ACL, native VLAN mismatch)
  - a trade-off you noticed (for example, login block-for also locks out the real admin)
  - what you would do differently on real hardware
-->

_In progress._

## Tools and skills

Cisco IOS · VLANs and 802.1Q trunking · OSPF · NAT/PAT · Extended ACLs · Port security · DHCP snooping · SSH hardening · Syslog · NTP · Network security testing

---

Built by [Luke Saucer](https://www.linkedin.com/in/lukesaucer) as hands-on practice alongside CCNA study.
