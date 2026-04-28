# Architecture — Active Directory Home Lab

Full technical breakdown of the lab environment: network topology, VM specifications, service configuration, and traffic flow.

---

## Full Network Diagram

```
                           ┌──────────────────────────────────────────────────────────────┐
                           │                    VIRTUALBOX HOST MACHINE                    │
                           │                                                              │
  ┌─────────────┐          │   ┌─────────────────────────────────────────────────────┐   │
  │             │          │   │               DOMAIN CONTROLLER — DC1               │   │
  │  INTERNET   │          │   │               Windows Server 2019 (Desktop Exp.)    │   │
  │             │◄─────────┼───►                                                     │   │
  └─────────────┘  NAT /   │   │  ┌──────────────────────┐  ┌──────────────────────┐│   │
                   Routing │   │  │    NIC 1 — EXTERNAL  │  │   NIC 2 — INTERNAL   ││   │
                           │   │  │    VirtualBox NAT     │  │  VirtualBox Internal ││   │
                           │   │  │    IP: DHCP (dynamic) │  │  IP: 172.16.0.1/24   ││   │
                           │   │  │    Role: upstream link│  │  Subnet: 255.255.255.0││  │
                           │   │  └──────────────────────┘  └──────────┬───────────┘│   │
                           │   │                                        │            │   │
                           │   │  SERVICES                              │            │   │
                           │   │  ─────────────────────────────────    │            │   │
                           │   │  ► AD DS        mydomain.com          │            │   │
                           │   │  ► DNS          172.16.0.1            │            │   │
                           │   │  ► DHCP         172.16.0.100–200      │            │   │
                           │   │  ► RAS/NAT      routes internal→ext   │            │   │
                           │   │  ► Kerberos KDC port 88               │            │   │
                           │   │  ► LDAP         port 389              │            │   │
                           │   │  ► SMB          port 445              │            │   │
                           │   └────────────────────────────────────── │ ───────────┘   │
                           │                                            │                │
                           │                    INTERNAL NETWORK        │                │
                           │                    172.16.0.0/24           │                │
                           │                    VirtualBox "intnet"     │                │
                           │                                            │                │
                           │   ┌────────────────────────────────────── │ ───────────┐   │
                           │   │              CLIENT — CLIENT1          │            │   │
                           │   │              Windows 10 Pro            │            │   │
                           │   │                                        ▼            │   │
                           │   │  ┌──────────────────────────────────────────────┐  │   │
                           │   │  │              NIC — INTERNAL ONLY             │  │   │
                           │   │  │              VirtualBox Internal Network      │  │   │
                           │   │  │              IP:      172.16.0.100 (DHCP)    │  │   │
                           │   │  │              Gateway: 172.16.0.1             │  │   │
                           │   │  │              DNS:     172.16.0.1             │  │   │
                           │   │  │              Domain:  mydomain.com           │  │   │
                           │   │  └──────────────────────────────────────────────┘  │   │
                           │   └─────────────────────────────────────────────────── ┘   │
                           │                                                              │
                           └──────────────────────────────────────────────────────────────┘
```

---

## IP Addressing Table

| Device | Interface | IP Address | Subnet Mask | Role |
|---|---|---|---|---|
| DC1 | NIC 1 (External) | Dynamic (DHCP from host) | — | Internet uplink |
| DC1 | NIC 2 (Internal) | `172.16.0.1` | `255.255.255.0` | Default gateway + DNS for clients |
| CLIENT1 | NIC (Internal) | `172.16.0.100` | `255.255.255.0` | Domain workstation |
| DHCP Pool | — | `172.16.0.100 – 172.16.0.200` | `255.255.255.0` | Client lease range |
| Broadcast | — | `172.16.0.255` | — | Subnet broadcast |

### DHCP Scope Options

| Option | Value |
|---|---|
| Scope Name | `Internal` |
| Start IP | `172.16.0.100` |
| End IP | `172.16.0.200` |
| Subnet Mask | `255.255.255.0` |
| Default Gateway | `172.16.0.1` |
| DNS Server | `172.16.0.1` |
| Lease Duration | 8 days |

---

## VM Specifications

### Domain Controller — DC1

| Setting | Value |
|---|---|
| Operating System | Windows Server 2019 (Desktop Experience) |
| CPU | 2 vCPUs |
| RAM | 2 GB minimum (4 GB recommended) |
| Storage | 50 GB |
| Network Adapter 1 | VirtualBox NAT |
| Network Adapter 2 | VirtualBox Internal Network (`intnet`) |
| Hostname | `DC1` |
| Domain | `mydomain.com` |
| IP (Internal NIC) | `172.16.0.1` |
| Installed Roles | AD DS, DNS, DHCP, Remote Access (RAS) |

### Client — CLIENT1

| Setting | Value |
|---|---|
| Operating System | Windows 10 Pro |
| CPU | 2 vCPUs |
| RAM | 2 GB minimum |
| Storage | 50 GB |
| Network Adapter | VirtualBox Internal Network (`intnet`) |
| Hostname | `CLIENT1` |
| Domain | `mydomain.com` |
| IP | `172.16.0.100` (DHCP lease from DC) |
| DNS | `172.16.0.1` |

---

## Services Running on DC1

### Active Directory Domain Services
- **Forest root domain:** `mydomain.com`
- **Domain functional level:** Windows Server 2016
- **Forest functional level:** Windows Server 2016
- **Global Catalog:** Enabled (DC1 is the sole GC)
- **FSMO roles:** All five FSMO roles held by DC1 (PDC Emulator, RID Master, Infrastructure Master, Schema Master, Domain Naming Master)
- **Organizational Units:** `_USERS` (1,000 generated accounts), default AD OUs

### DNS Server
- **Forward lookup zone:** `mydomain.com`
- **Reverse lookup zone:** `172.16.0.x` (PTR records)
- **DC registered SRV records:** `_ldap._tcp.mydomain.com`, `_kerberos._tcp.mydomain.com`
- **Forwarder:** DC's external NIC DHCP-assigned DNS server (for public name resolution)

### DHCP Server
- **Scope:** `Internal` — `172.16.0.100` to `172.16.0.200`
- **Authorized in AD:** Yes
- **Scope options:** Router (003) = `172.16.0.1`, DNS (006) = `172.16.0.1`, DNS Domain (015) = `mydomain.com`

### Remote Access / NAT
- **Role:** Remote Access (RRAS)
- **Configuration:** NAT routing
- **Public interface:** NIC 1 (External, DHCP)
- **Private interface:** NIC 2 (Internal, `172.16.0.1`)
- **Effect:** Clients on the internal network reach the internet through the DC's NAT table

---

## Traffic Flow Details

### Client Authentication Flow

```
CLIENT1                          DC1 (172.16.0.1)
   │                                   │
   │── DNS query: mydomain.com ────────►│  DNS resolves DC SRV records
   │◄─ 172.16.0.1 ─────────────────────│
   │                                   │
   │── Kerberos AS-REQ (port 88) ──────►│  Request TGT
   │◄─ Kerberos AS-REP (TGT) ──────────│  Issue Ticket-Granting Ticket
   │                                   │
   │── Kerberos TGS-REQ ───────────────►│  Request service ticket
   │◄─ Kerberos TGS-REP ───────────────│  Issue service ticket
   │                                   │
   │── LDAP bind (port 389) ───────────►│  Retrieve group memberships
   │◄─ LDAP response ──────────────────│  Group Policy Objects applied
   │                                   │
   [User desktop loads]
```

### Internet Traffic Flow (NAT)

```
CLIENT1 (172.16.0.100)    DC1 (172.16.0.1 / DHCP)    Internet
         │                          │                      │
         │── packet dst: 8.8.8.8 ──►│                      │
         │   src: 172.16.0.100      │  NAT: rewrite src    │
         │                          │── src: <ext IP> ────►│
         │                          │                      │
         │                          │◄─ reply to <ext IP> ─│
         │                          │  NAT: restore dst    │
         │◄─ packet dst: 172.16.0.100│                     │
```

### DHCP Lease Flow

```
CLIENT1                              DC1 DHCP (172.16.0.1)
   │── DHCPDISCOVER (broadcast) ────────────────────────►│
   │◄─ DHCPOFFER (172.16.0.100) ────────────────────────│
   │── DHCPREQUEST (accept offer) ──────────────────────►│
   │◄─ DHCPACK (lease confirmed) ───────────────────────│
   │
   [Client configures:
    IP:      172.16.0.100
    Mask:    255.255.255.0
    Gateway: 172.16.0.1
    DNS:     172.16.0.1]
```

---

## Active Directory Structure

```
mydomain.com
├── Builtin
│   ├── Administrators
│   ├── Users
│   └── [default built-in groups]
├── Computers
│   └── CLIENT1
├── Domain Controllers
│   └── DC1
├── Users
│   ├── Administrator
│   ├── Guest
│   ├── krbtgt
│   └── [default domain users]
└── _USERS                          ← created by Generate-ADUsers.ps1
    ├── aadams
    ├── bbaker
    ├── cchavez
    └── [...997 more generated accounts]
```

---

## Port Reference

| Port | Protocol | Service | Purpose |
|---|---|---|---|
| 53 | TCP/UDP | DNS | Name resolution |
| 67/68 | UDP | DHCP | IP address assignment |
| 88 | TCP/UDP | Kerberos | Authentication |
| 135 | TCP | RPC | Remote Procedure Call (AD replication, WMI) |
| 389 | TCP/UDP | LDAP | Directory queries |
| 445 | TCP | SMB | File sharing, Group Policy, SYSVOL |
| 636 | TCP | LDAPS | LDAP over SSL (encrypted) |
| 3268 | TCP | Global Catalog | Cross-domain queries |
| 3389 | TCP | RDP | Remote Desktop (administration) |
