# Skills Demonstrated — Active Directory Home Lab

A career-focused breakdown of what this lab proves, framed in the language of job descriptions and certification objectives.

---

## Summary

This lab demonstrates hands-on competency in the technologies that form the backbone of enterprise IT infrastructure. Active Directory environments are present in the overwhelming majority of corporate networks. The ability to build, configure, and reason about one from scratch signals direct readiness for:

- **IT Support / Sysadmin roles** — this is the environment you'll be managing
- **Help Desk / Desktop Support** — domain join, user accounts, and authentication are daily tasks
- **Security Operations (SOC)** — AD is the primary attack surface in enterprise breaches
- **Penetration Testing** — you cannot test what you don't understand; this lab builds the foundation
- **Cloud Identity (Azure AD / Entra ID)** — on-prem AD concepts map directly to cloud identity management

---

## Skill Map

### 1. Windows Server Administration

| What I did | Enterprise equivalent |
|---|---|
| Installed and configured Windows Server 2019 with Desktop Experience | Server provisioning and initial hardening |
| Set static IP on internal NIC, configured NIC naming | Network interface management on production servers |
| Promoted server to domain controller via Server Manager | AD DS deployment in enterprise environments |
| Managed server roles and features | Server role lifecycle management |
| Configured DNS forwarders | Hybrid DNS architecture |

**Relevant certifications:** Microsoft AZ-800, AZ-801, MCSA

---

### 2. Active Directory Domain Services

| What I did | Enterprise equivalent |
|---|---|
| Created a new forest and domain (`mydomain.com`) | Forest/domain design and deployment |
| Created and managed Organizational Units | OU hierarchy design for Group Policy application |
| Managed user accounts — create, configure, enable | User lifecycle management (joiners/movers/leavers) |
| Assigned UPNs and SamAccountNames | Identity naming conventions at scale |
| Understood FSMO role placement | AD single-DC vs. multi-DC architecture |
| Understood Kerberos authentication flow | Diagnosing auth failures, understanding attack paths |

**Relevant certifications:** CompTIA Security+, Microsoft SC-900, AZ-500

---

### 3. Network Services — DHCP

| What I did | Enterprise equivalent |
|---|---|
| Installed DHCP Server role | DHCP infrastructure deployment |
| Created and activated a scope with correct pool | Scope design, exclusion ranges, lease planning |
| Configured DHCP options (003 Router, 006 DNS, 015 Domain) | Production DHCP option configuration |
| Authorized DHCP server in Active Directory | Understanding AD-authorized DHCP (prevents rogue servers) |
| Verified client received correct lease | DHCP troubleshooting methodology |

**Relevant certifications:** CompTIA Network+, CCNA

---

### 4. Network Services — DNS

| What I did | Enterprise equivalent |
|---|---|
| Understood Windows DNS as the foundation of AD | DNS as a dependency for domain authentication |
| Configured DC's DNS to point to itself (`127.0.0.1`) | Best-practice DNS configuration for domain controllers |
| Observed automatic SRV record registration | AD DNS SRV record architecture |
| Set DNS forwarder for public resolution | Split-brain DNS / forwarder configuration |
| Diagnosed DNS failures and their AD impact | DNS-first troubleshooting methodology |

**Relevant certifications:** CompTIA Network+, CompTIA Security+

---

### 5. Network Routing & NAT

| What I did | Enterprise equivalent |
|---|---|
| Installed and configured RRAS as a NAT router | Perimeter routing configuration |
| Configured public and private interfaces for NAT | Understanding of NAT translation tables |
| Verified internal clients can reach internet through DC | End-to-end network path validation |
| Understood traffic segmentation between networks | Network segmentation for security and compliance |

**Relevant certifications:** CompTIA Network+, CCNA, CompTIA Security+

---

### 6. PowerShell Automation

| What I did | Enterprise equivalent |
|---|---|
| Wrote a 200+ line documented script from scratch | Production script authoring |
| Used `Import-Module ActiveDirectory` and AD cmdlets | PowerShell AD administration |
| Bulk-created 1,000 user objects with `New-ADUser` | Enterprise onboarding automation |
| Implemented try/catch error handling | Production-quality error management |
| Used `ConvertTo-SecureString` for credential handling | Secure credential handling in scripts |
| Built progress reporting and summary output | Operational visibility in automation |

**Relevant certifications:** Microsoft AZ-104 (PowerShell management objective), CompTIA Security+

---

### 7. Virtualization & Lab Infrastructure

| What I did | Enterprise equivalent |
|---|---|
| Configured VirtualBox VMs with specific resource allocations | VM provisioning (VMware, Hyper-V, Azure VMs) |
| Managed virtual network adapters (NAT, Internal) | Virtual network configuration |
| Isolated VMs on private networks | Network segmentation in virtualized environments |
| Built a multi-machine lab on personal hardware | Home lab engineering as a learning discipline |

**Relevant certifications:** VMware VCP, Microsoft AZ-900, AZ-104

---

### 8. Domain Join & Authentication

| What I did | Enterprise equivalent |
|---|---|
| Joined a Windows 10 client to a domain | Workstation provisioning and domain enrollment |
| Logged in with domain credentials on a fresh machine | Understanding roaming profiles and domain authentication |
| Verified DHCP lease and DNS resolution from client | Client-side network verification |
| Understood why any domain user can log into any domain machine | Core AD authentication model — central to SOC investigations |

**Relevant certifications:** CompTIA A+, CompTIA Network+, Microsoft MD-100

---

## Certification Alignment

### CompTIA A+ (220-1102)
- Windows OS installation and configuration ✓
- Domain vs. workgroup environments ✓
- User accounts and permissions ✓
- Network connectivity troubleshooting ✓

### CompTIA Network+ (N10-009)
- IP addressing, subnetting, DHCP, DNS ✓
- NAT and network address translation ✓
- Network segmentation and VLANs (conceptually) ✓
- Client-server network architecture ✓

### CompTIA Security+ (SY0-701)
- Identity and access management ✓
- Authentication protocols (Kerberos) ✓
- Network security architecture ✓
- Implementation of secure network segments ✓
- Directory services security ✓

### Microsoft AZ-900 (Azure Fundamentals)
- Understanding of identity and access concepts ✓
- Azure Active Directory maps directly from on-prem AD ✓
- Cloud vs. on-premises infrastructure trade-offs ✓

### Microsoft SC-900 (Security, Compliance, and Identity)
- Identity as the primary security control plane ✓
- Active Directory concepts and Azure AD alignment ✓
- Authentication and authorization fundamentals ✓

---

## Why This Lab on a Resume

> "Built and administered an Active Directory environment from scratch" means nothing.
> "Built a domain controller, configured NAT routing, DHCP, and DNS, automated 1,000 user accounts with PowerShell, and domain-joined a client VM" is something a hiring manager can evaluate.

This lab represents:

- **Real hands-on time** with systems found in 90%+ of enterprise environments
- **End-to-end thinking** — not just clicking through wizards, but understanding why each configuration step matters
- **Automation mindset** — the PowerShell script shows the ability to think in scale, not just click-by-click
- **Security-aware foundation** — understanding how AD works is prerequisite to understanding how it's attacked
