```
 █████╗  ██████╗████████╗██╗██╗   ██╗███████╗
██╔══██╗██╔════╝╚══██╔══╝██║██║   ██║██╔════╝
███████║██║        ██║   ██║╚██╗ ██╔╝█████╗  
██╔══██║██║        ██║   ██║ ╚████╔╝ ██╔══╝  
██║  ██║╚██████╗   ██║   ██║  ╚██╔╝  ███████╗
╚═╝  ╚═╝ ╚═════╝   ╚═╝   ╚═╝   ╚═╝   ╚══════╝

██████╗ ██╗██████╗ ███████╗ ██████╗████████╗ ██████╗ ██████╗ ██╗   ██╗
██╔══██╗██║██╔══██╗██╔════╝██╔════╝╚══██╔══╝██╔═══██╗██╔══██╗╚██╗ ██╔╝
██║  ██║██║██████╔╝█████╗  ██║        ██║   ██║   ██║██████╔╝ ╚████╔╝ 
██║  ██║██║██╔══██╗██╔══╝  ██║        ██║   ██║   ██║██╔══██╗  ╚██╔╝  
██████╔╝██║██║  ██║███████╗╚██████╗   ██║   ╚██████╔╝██║  ██║   ██║   
╚═════╝ ╚═╝╚═╝  ╚═╝╚══════╝ ╚═════╝   ╚═╝    ╚═════╝ ╚═╝  ╚═╝   ╚═╝  

██╗  ██╗ ██████╗ ███╗   ███╗███████╗    ██╗      █████╗ ██████╗
██║  ██║██╔═══██╗████╗ ████║██╔════╝    ██║     ██╔══██╗██╔══██╗
███████║██║   ██║██╔████╔██║█████╗      ██║     ███████║██████╔╝
██╔══██║██║   ██║██║╚██╔╝██║██╔══╝      ██║     ██╔══██║██╔══██╗
██║  ██║╚██████╔╝██║ ╚═╝ ██║███████╗    ███████╗██║  ██║██████╔╝
╚═╝  ╚═╝ ╚═════╝ ╚═╝     ╚═╝╚══════╝    ╚══════╝╚═╝  ╚═╝╚═════╝
```

<div align="center">

[![Windows Server](https://img.shields.io/badge/Windows_Server-2019-0078D6?style=flat-square&logo=windows&logoColor=white)](https://www.microsoft.com/en-us/windows-server)
[![Windows 10](https://img.shields.io/badge/Windows-10-0078D6?style=flat-square&logo=windows&logoColor=white)](https://www.microsoft.com/en-us/windows/windows-10)
[![VirtualBox](https://img.shields.io/badge/VirtualBox-7.0-183A61?style=flat-square&logo=virtualbox&logoColor=white)](https://www.virtualbox.org/)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1-5391FE?style=flat-square&logo=powershell&logoColor=white)](https://docs.microsoft.com/en-us/powershell/)
[![Active Directory](https://img.shields.io/badge/Active_Directory-AD_DS-0078D6?style=flat-square&logo=microsoft&logoColor=white)](https://docs.microsoft.com/en-us/windows-server/identity/ad-ds/get-started/virtual-dc/active-directory-domain-services-overview)

**A fully configured enterprise-grade Active Directory environment built from scratch on VirtualBox — 1,000 users, dual-NIC domain controller, DHCP, NAT, and PowerShell automation.**

</div>

---

## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Network Configuration](#network-configuration)
- [Technologies](#technologies)
- [What Was Built](#what-was-built)
- [Key Skills Demonstrated](#key-skills-demonstrated)
- [Screenshots](#screenshots)
- [What I Learned](#what-i-learned)
- [How to Replicate](#how-to-replicate)
- [Author](#author)

---

## Overview

**Active Directory (AD)** is the backbone of enterprise IT. It's how every major corporation manages who you are, what you're allowed to do, and what systems you can access. When you swipe your badge, log into a work laptop, or access a shared drive, Active Directory is making that happen behind the scenes. Every Fortune 500 company runs it. Every cybersecurity professional needs to understand it.

This lab builds that environment from the ground up — on a personal computer, at zero cost, using the same technologies found in corporate networks worldwide.

### Why this matters for cybersecurity

| Without this lab | With this lab |
|---|---|
| Active Directory is abstract | AD is something I've built and broken |
| "Domain" means little | I've watched packets traverse my own domain |
| PowerShell is a tool | I've automated 1,000 real user accounts with it |
| Security concepts are theoretical | I understand exactly what attackers target and why |

Active Directory is involved in the vast majority of enterprise breaches. Pass-the-hash, Kerberoasting, Golden Ticket attacks, lateral movement — none of those make sense without hands-on familiarity with how AD actually works. This lab provides that foundation.

---

## Architecture

```
                        ┌─────────────────────────────────────────────┐
                        │          ORACLE VIRTUALBOX HOST              │
                        │                                              │
   ┌──────────┐         │  ┌───────────────────────────────────────┐  │
   │          │         │  │        DOMAIN CONTROLLER              │  │
   │ INTERNET │◄────────┼──►  Windows Server 2019                  │  │
   │          │  NAT    │  │  Hostname: DC1                        │  │
   └──────────┘         │  │                                       │  │
                        │  │  ┌─────────────┐  ┌────────────────┐ │  │
                        │  │  │  NIC 1      │  │    NIC 2       │ │  │
                        │  │  │  EXTERNAL   │  │   INTERNAL     │ │  │
                        │  │  │  (NAT)      │  │ 172.16.0.1/24  │ │  │
                        │  │  │  DHCP from  │  │   Static IP    │ │  │
                        │  │  │  home router│  │                │ │  │
                        │  │  └─────────────┘  └───────┬────────┘ │  │
                        │  │                           │          │  │
                        │  │  Services:                │          │  │
                        │  │  ► AD DS (mydomain.com)   │          │  │
                        │  │  ► DNS Server             │          │  │
                        │  │  ► DHCP Server            │          │  │
                        │  │  ► RAS / NAT Routing      │          │  │
                        │  └───────────────────────────┼──────────┘  │
                        │                              │              │
                        │              INTERNAL NETWORK│              │
                        │              172.16.0.0/24   │              │
                        │                              │              │
                        │  ┌───────────────────────────▼──────────┐  │
                        │  │           CLIENT MACHINE              │  │
                        │  │  Windows 10                           │  │
                        │  │  Hostname: CLIENT1                    │  │
                        │  │  IP: 172.16.0.100 (DHCP)             │  │
                        │  │  DNS: 172.16.0.1                      │  │
                        │  │  Gateway: 172.16.0.1                  │  │
                        │  │  Domain: mydomain.com                 │  │
                        │  └───────────────────────────────────────┘  │
                        │                                              │
                        └─────────────────────────────────────────────┘
```

### Traffic Flow

1. **Client → Internet:** Client sends traffic → DC's internal NIC receives it → DC NATs the packet → DC's external NIC forwards to internet
2. **Internet → Client:** Response arrives at DC's external NIC → DC un-NATs → forwards to client via internal NIC
3. **Authentication:** Client contacts DC on 172.16.0.1 for DNS resolution and Kerberos authentication
4. **DHCP:** Client broadcasts on internal network → DC assigns IP from scope 172.16.0.100–200

---

## Network Configuration

### IP Addressing

| Device | Interface | Address | Assignment |
|---|---|---|---|
| Domain Controller | NIC 1 (External) | DHCP from home router | Dynamic |
| Domain Controller | NIC 2 (Internal) | `172.16.0.1` | Static |
| Client VM | NIC (Internal only) | `172.16.0.100` | DHCP from DC |
| DHCP Scope | — | `172.16.0.100 – 172.16.0.200` | Pool |
| Subnet Mask | — | `255.255.255.0` | `/24` |
| Default Gateway (clients) | — | `172.16.0.1` | DC's internal NIC |
| DNS Server (clients) | — | `172.16.0.1` | DC's internal NIC |

### Domain Configuration

| Setting | Value |
|---|---|
| Domain Name | `mydomain.com` |
| Domain Controller Hostname | `DC1` |
| Client Hostname | `CLIENT1` |
| Admin Account | `a-jfrank` (dedicated admin account) |
| User OU | `OU=_USERS,DC=mydomain,DC=com` |
| Total Lab Users | 1,000 |

---

## Technologies

### Oracle VirtualBox
Free, open-source hypervisor for running multiple operating systems on a single host machine. Used here to simulate two networked Windows machines with isolated network segments.

### Windows Server 2019
Microsoft's enterprise server operating system. Hosts all domain services. Real-world equivalent: the servers in every corporate data center.

### Active Directory Domain Services (AD DS)
The directory service that stores information about users, computers, and resources on the network. Handles authentication, authorization, and group policy. The core of enterprise Windows networking.

### DHCP Server
Automatically assigns IP addresses to clients joining the internal network. Configured with a scope of 101 addresses, proper lease duration, and correct gateway/DNS options.

### DNS Server
Active Directory depends entirely on DNS for service location. The DC runs Windows DNS, which allows client machines to find the domain controller, authenticate, and resolve names.

### RAS / RRAS (NAT Routing)
Remote Access Service configured as a Network Address Translation router. Allows the internal-only client VM to reach the internet through the domain controller — exactly how corporate networks route traffic through gateways.

### PowerShell
Used to automate the creation of 1,000 Active Directory user accounts. A single script generates random name combinations, creates usernames, sets passwords, and places every account in the correct Organizational Unit — demonstrating the automation capabilities used by real sysadmins.

---

## What Was Built

### 1. Hypervisor Setup
Installed and configured Oracle VirtualBox on the host machine. Created two VMs with proper resource allocation — the domain controller with enough RAM to run Server 2019 services, and the client with a lighter footprint.

### 2. Dual-NIC Domain Controller
Created the DC VM with two network adapters: one attached to VirtualBox NAT (internet-facing) and one on an internal-only VirtualBox network. Named and configured each adapter clearly to avoid confusion — a discipline that matters when managing real servers.

### 3. Windows Server 2019 Installation
Installed Server 2019 on the DC VM. Set a static IP (`172.16.0.1/24`) on the internal NIC after installation, with the DC's loopback (`127.0.0.1`) as its own DNS server — required for AD DS promotion.

### 4. Active Directory Domain Services
Installed the AD DS role through Server Manager, promoted the server to a domain controller, and created a new forest: `mydomain.com`. Watched the server reboot into a functioning domain.

### 5. NAT and Routing
Installed the Remote Access role and configured RRAS as a NAT router. Mapped the correct interfaces: external NIC for the public-facing side, internal NIC for the private network. Verified that the DC could forward traffic on behalf of internal clients.

### 6. DHCP Server
Installed and configured the DHCP Server role. Created a scope covering `172.16.0.100–172.16.0.200`, set the default gateway and DNS options to point to `172.16.0.1` (the DC), and activated the scope. Authorized the DHCP server in Active Directory.

### 7. PowerShell User Automation
Wrote `Generate-ADUsers.ps1` — a script that reads from arrays of 200+ first and last names, randomly combines them to generate 1,000 user accounts, builds a `firstInitialLastName` username format, assigns a default password, creates a dedicated `_USERS` Organizational Unit, and places every account there. Watched 1,000 accounts populate Active Directory Users and Computers in real time.

### 8. Windows 10 Client VM
Created a second VM running Windows 10. Attached it only to the internal VirtualBox network. Booted it up and confirmed it received a DHCP lease from the DC (`172.16.0.100`), with the correct gateway and DNS server.

### 9. Domain Join
Joined `CLIENT1` to `mydomain.com` through System Properties. Provided domain admin credentials when prompted. Rebooted.

### 10. Domain Authentication
Logged into the Windows 10 client using a domain account generated by the PowerShell script — an account that had never been manually created, on a machine that had never been individually configured. It just worked. That's what Active Directory does.

---

## Key Skills Demonstrated

### Windows Server Administration
- Installing and configuring Windows Server 2019 roles and features
- Static IP configuration, DNS configuration, server promotion
- Real-world equivalents: sysadmin, infrastructure engineer, IT support roles

### Networking Fundamentals
- Subnetting, static vs dynamic IP assignment, default gateway configuration
- NAT and routing between network segments
- DNS as the foundation of name resolution in Windows environments
- Directly maps to: **CompTIA Network+**, **CCNA**

### Identity and Access Management
- Creating and managing AD objects: users, OUs, groups
- Understanding the authentication flow from client login to Kerberos ticket
- Why AD is the primary target in enterprise breaches
- Directly maps to: **CompTIA Security+**, **Microsoft SC-900**

### PowerShell Automation
- Writing production-quality scripts with headers, error handling, and progress output
- Bulk user provisioning: a task performed daily by enterprise sysadmins
- Looping, conditionals, module imports, cmdlet parameters
- Directly maps to: enterprise IT roles, SOC analysts, system administrators

### Network Segmentation
- Separating internal from external traffic at the hypervisor level
- Understanding why clients should not have direct internet access
- Applying the principle of least privilege to network architecture
- Directly maps to: **CompTIA Security+**, network security roles

### Virtualization
- Hypervisor configuration, virtual network adapter management
- VM resource allocation, snapshot strategy, network isolation
- Directly maps to: **VMware VCP**, **Microsoft AZ-900**, cloud roles

---

## Screenshots

> Screenshots from the completed lab. Each step documented.

### VirtualBox Setup
<p align="center">
<img src="docs/screenshots/virtualbox_setup.png" width="600" alt="VirtualBox VM configuration"/>
</p>
<p align="center"><em>Both VMs configured in VirtualBox — DC1 with dual NICs, CLIENT1 on internal network only</em></p>

---

### Active Directory Users and Computers
<p align="center">
<img src="docs/screenshots/ad_users_computers.png" width="600" alt="Active Directory Users and Computers"/>
</p>
<p align="center"><em>AD Users and Computers showing the domain structure and _USERS OU</em></p>

---

### DHCP Scope Configuration
<p align="center">
<img src="docs/screenshots/dhcp_scope.png" width="600" alt="DHCP scope configuration"/>
</p>
<p align="center"><em>DHCP scope 172.16.0.100–200 active on the domain controller</em></p>

---

### PowerShell Script Running
<p align="center">
<img src="docs/screenshots/powershell_running.png" width="600" alt="PowerShell script creating users"/>
</p>
<p align="center"><em>Generate-ADUsers.ps1 running — live progress counter as accounts are created</em></p>

---

### 1,000 Users Created
<p align="center">
<img src="docs/screenshots/1000_users.png" width="600" alt="1000 users in Active Directory"/>
</p>
<p align="center"><em>All 1,000 generated accounts visible in the _USERS Organizational Unit</em></p>

---

### Client Joined to Domain
<p align="center">
<img src="docs/screenshots/domain_join.png" width="600" alt="Client machine joined to domain"/>
</p>
<p align="center"><em>CLIENT1 successfully joined to mydomain.com — domain login working with generated credentials</em></p>

---

## What I Learned

Building this lab taught me things no textbook or video course could — because I had to make it actually work.

**Active Directory isn't magic.** It's DNS, Kerberos, LDAP, and a database. Once you build it yourself, you understand exactly what the moving parts are and why each one matters. DNS breaks and the whole domain stops. That's not an abstraction anymore after you've watched it happen.

**Networks have physical (virtual) shape.** Running two VMs with different network adapters forced me to think about traffic paths concretely. When the client couldn't reach the internet, I had to reason about where the packet was going and where it was dying — internal NIC to NAT, NAT to external NIC, external NIC to router. That kind of thinking doesn't come from diagrams.

**PowerShell is a superpower.** Creating one user account through the GUI taught me the fields. Creating 1,000 with a script taught me how enterprise IT actually works. One script, run once, populated an entire directory. I now understand why attackers who compromise a domain controller with PowerShell access have essentially won.

**Security assumptions live here.** Every attack I'd read about — pass-the-hash, Kerberoasting, DCSync — makes immediate, concrete sense now. Active Directory is powerful because it centralizes everything. That's also exactly why it's the target. This lab is where I stopped taking that on faith.

---

## How to Replicate

Full technical details are in [ARCHITECTURE.md](ARCHITECTURE.md). High-level steps:

1. **Install Oracle VirtualBox** — free download from virtualbox.org
2. **Create Domain Controller VM** — Windows Server 2019, 2 vCPUs, 2GB RAM minimum, two network adapters (NAT + Internal Network)
3. **Install Windows Server 2019** — set static IP `172.16.0.1/24` on the internal NIC
4. **Install AD DS role** — promote to domain controller, create new forest (`mydomain.com`)
5. **Configure RAS/NAT** — install Remote Access role, configure RRAS as NAT router
6. **Configure DHCP** — install DHCP role, create scope `172.16.0.100–172.16.0.200`, set gateway/DNS options
7. **Run `Generate-ADUsers.ps1`** — see [POWERSHELL.md](POWERSHELL.md) for details
8. **Create Windows 10 VM** — internal network adapter only, verify DHCP lease from DC
9. **Join client to domain** — System Properties → Change → Domain → `mydomain.com`
10. **Log in with a domain account** — any account from the generated 1,000 works

---

## Author

**Built by Jenna Frank — Cybersecurity Student**

WGU B.S. Cybersecurity | CompTIA A+, Network+, Security+ *(in progress)*

GitHub: [@jennafrank](https://github.com/jennafrank)

---

> **Also check out:** [**Sable Saint-Claire & The Honeypots**](https://github.com/jennafrank/the-honeypots) — a live SSH honeypot deployed on Azure with 17 Easter eggs, real-time SSE analytics dashboard, MITRE ATT&CK mapping, and GeoIP threat intelligence. Attackers connect thinking they've found a Solana validator node. They haven't.
