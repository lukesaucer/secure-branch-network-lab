# Addressing plan

All addresses are private or reserved for documentation, so nothing here points at a real network.

## Sites and VLANs

| Site | VLAN | Name | Subnet | Gateway | Addressing |
|---|---|---|---|---|---|
| HQ (Kingston) | 10 | STAFF | 10.10.10.0/24 | 10.10.10.1 | DHCP from R1 (.11–.254) |
| HQ | 20 | SERVERS | 10.10.20.0/24 | 10.10.20.1 | Static |
| HQ | 30 | GUEST | 10.10.30.0/24 | 10.10.30.1 | DHCP from R1 (.11–.254) |
| HQ | 99 | MGMT | 10.10.99.0/24 | 10.10.99.1 | Static |
| HQ | 999 | PARKING | none | none | Unused ports and trunk native VLAN |
| Branch (New Paltz) | 40 | BRANCH-STAFF | 10.20.40.0/24 | 10.20.40.1 | DHCP from R2 (.11–.254) |
| Branch | 99 | MGMT | 10.20.99.0/24 | 10.20.99.1 | Static |
| Branch | 999 | PARKING | none | none | Unused ports and trunk native VLAN |

## Point-to-point and outside links

| Link | Subnet | Addresses |
|---|---|---|
| R1 to ISP | 198.51.100.0/30 | R1 198.51.100.2, ISP 198.51.100.1 |
| R1 to R2 | 10.0.12.0/30 | R1 10.0.12.1, R2 10.0.12.2 |
| ISP to Public-Web ("the internet") | 203.0.113.0/24 | ISP 203.0.113.1, Public-Web 203.0.113.10 |

## Device interfaces

| Device | Interface | Address | Purpose |
|---|---|---|---|
| R1 (ISR4331) | G0/0/0 | 198.51.100.2/30 | To ISP (NAT outside) |
| R1 | G0/0/1 | none | Trunk to SW1 |
| R1 | G0/0/1.10 | 10.10.10.1/24 | STAFF gateway |
| R1 | G0/0/1.20 | 10.10.20.1/24 | SERVERS gateway |
| R1 | G0/0/1.30 | 10.10.30.1/24 | GUEST gateway |
| R1 | G0/0/1.99 | 10.10.99.1/24 | MGMT gateway |
| R1 | G0/0/1.999 | none | Native VLAN (untagged) |
| R1 | G0/0/2 | 10.0.12.1/30 | To R2 (OSPF) |
| R2 (ISR4331) | G0/0/0 | 10.0.12.2/30 | To R1 (OSPF) |
| R2 | G0/0/1 | none | Trunk to SW2 |
| R2 | G0/0/1.40 | 10.20.40.1/24 | BRANCH-STAFF gateway |
| R2 | G0/0/1.99 | 10.20.99.1/24 | MGMT gateway |
| R2 | G0/0/1.999 | none | Native VLAN (untagged) |
| ISP (ISR4331) | G0/0/0 | 198.51.100.1/30 | To R1 |
| ISP | G0/0/1 | 203.0.113.1/24 | To Public-Web |
| SW1 (2960-24TT) | VLAN 99 | 10.10.99.2/24 | Management (gateway 10.10.99.1) |
| SW2 (2960-24TT) | VLAN 99 | 10.20.99.2/24 | Management (gateway 10.20.99.1) |

## End devices

| Device | Connects to | VLAN | Address | Gateway | DNS |
|---|---|---|---|---|---|
| Staff-PC1 | SW1 Fa0/1 | 10 | DHCP | 10.10.10.1 | 10.10.20.10 |
| Staff-PC2 | SW1 Fa0/2 | 10 | DHCP | 10.10.10.1 | 10.10.20.10 |
| Web-Srv | SW1 Fa0/3 | 20 | 10.10.20.10/24 | 10.10.20.1 | 10.10.20.10 |
| Log-Srv | SW1 Fa0/4 | 20 | 10.10.20.20/24 | 10.10.20.1 | 10.10.20.10 |
| Guest-Laptop | SW1 Fa0/5 | 30 | DHCP | 10.10.30.1 | 203.0.113.10 |
| Admin-PC | SW1 Fa0/6 | 99 | 10.10.99.10/24 | 10.10.99.1 | 10.10.20.10 |
| Branch-PC1 | SW2 Fa0/1 | 40 | DHCP | 10.20.40.1 | 10.10.20.10 |
| Public-Web | ISP G0/0/1 | none | 203.0.113.10/24 | 203.0.113.1 | itself |

Test-only devices (added during the attack simulations, then removed):

| Device | Used in | Notes |
|---|---|---|
| Rogue-Laptop | T1 | Plugged into Staff-PC2's port in place of the real PC |
| Rogue-DHCP | T2 | A Server with the DHCP service turned on, 10.10.10.200/24 |

## Switch port assignments

| Switch | Ports | Mode | VLAN | Notes |
|---|---|---|---|---|
| SW1 | Gi0/1 | Trunk | 10, 20, 30, 99 allowed; native 999 | To R1 |
| SW1 | Fa0/1–2 | Access | 10 | Staff PCs |
| SW1 | Fa0/3–4 | Access | 20 | Servers |
| SW1 | Fa0/5 | Access | 30 | Guest |
| SW1 | Fa0/6 | Access | 99 | Admin PC |
| SW1 | Fa0/7–24, Gi0/2 | Access | 999 | Shut down |
| SW2 | Gi0/1 | Trunk | 40, 99 allowed; native 999 | To R2 |
| SW2 | Fa0/1 | Access | 40 | Branch PC |
| SW2 | Fa0/2–24, Gi0/2 | Access | 999 | Shut down |

## DNS records

| Server | Name | Address |
|---|---|---|
| Web-Srv (internal DNS) | intranet.rondout.internal | 10.10.20.10 |
| Web-Srv (internal DNS) | www.example.com | 203.0.113.10 |
| Public-Web (outside DNS) | www.example.com | 203.0.113.10 |

## Credentials

Pick your own lab-only passwords and keep them out of this repository. Never reuse a password from a real account.

| Item | Value |
|---|---|
| Local admin username | `admin` |
| Domain name (for SSH keys) | `rondout.internal` |
| Minimum password length | 10 |
