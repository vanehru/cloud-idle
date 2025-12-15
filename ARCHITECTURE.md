# Azure Cloud Development Environment - Architecture

## High-Level Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           Azure Subscription                                 │
│                                                                              │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                        Hub Resource Group                           │    │
│  │                                                                      │    │
│  │  ┌──────────────────────────────────────────────────────────┐     │    │
│  │  │              Hub Virtual Network (10.0.0.0/16)           │     │    │
│  │  │                                                           │     │    │
│  │  │  ┌─────────────────────┐    ┌──────────────────────┐   │     │    │
│  │  │  │ AzureBastionSubnet  │    │ AzureFirewallSubnet  │   │     │    │
│  │  │  │   (10.0.1.0/26)     │    │   (10.0.2.0/26)      │   │     │    │
│  │  │  │                     │    │                      │   │     │    │
│  │  │  │  ┌──────────────┐  │    │  ┌───────────────┐  │   │     │    │
│  │  │  │  │ Azure Bastion│  │    │  │ Azure Firewall│  │   │     │    │
│  │  │  │  │  (Standard)  │  │    │  │   (Optional)  │  │   │     │    │
│  │  │  │  └──────────────┘  │    │  └───────────────┘  │   │     │    │
│  │  │  └─────────────────────┘    └──────────────────────┘   │     │    │
│  │  └──────────────────────────────────────────────────────────┘     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                    │                                         │
│                                    │ VNet Peering                           │
│                                    ▼                                         │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                        Dev Resource Group                           │    │
│  │                                                                      │    │
│  │  ┌──────────────────────────────────────────────────────────┐     │    │
│  │  │              Dev Virtual Network (10.1.0.0/16)           │     │    │
│  │  │                                                           │     │    │
│  │  │  ┌─────────────────────┐    ┌──────────────────────┐   │     │    │
│  │  │  │  Compute Subnet     │    │  Endpoints Subnet    │   │     │    │
│  │  │  │  (10.1.1.0/24)      │    │  (10.1.2.0/24)       │   │     │    │
│  │  │  │                     │    │                      │   │     │    │
│  │  │  │  ┌──────────────┐  │    │  ┌───────────────┐  │   │     │    │
│  │  │  │  │   Dev VM 1   │  │    │  │   Private     │  │   │     │    │
│  │  │  │  │  Ubuntu/RHEL │  │    │  │   Endpoint    │  │   │     │    │
│  │  │  │  │  D8as_v5     │  │    │  │  (Storage)    │  │   │     │    │
│  │  │  │  └──────────────┘  │    │  └───────────────┘  │   │     │    │
│  │  │  │  ┌──────────────┐  │    │                      │   │     │    │
│  │  │  │  │   Dev VM 2   │  │    │                      │   │     │    │
│  │  │  │  │  (Optional)  │  │    │                      │   │     │    │
│  │  │  │  └──────────────┘  │    │                      │   │     │    │
│  │  │  └─────────────────────┘    └──────────────────────┘   │     │    │
│  │  └──────────────────────────────────────────────────────────┘     │    │
│  │                                                                      │    │
│  │  ┌──────────────────────────────────────────────────────────┐     │    │
│  │  │              Storage Account (Premium Files)             │     │    │
│  │  │                                                           │     │    │
│  │  │  ┌─────────────────┐      ┌──────────────────────┐     │     │    │
│  │  │  │  File Share:    │      │  File Share:         │     │     │    │
│  │  │  │  homes          │      │  projects            │     │     │    │
│  │  │  │  (1TB)          │      │  (1TB)               │     │     │    │
│  │  │  └─────────────────┘      └──────────────────────┘     │     │    │
│  │  └──────────────────────────────────────────────────────────┘     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                              │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                     Security Resource Group                         │    │
│  │                                                                      │    │
│  │  ┌──────────────────────┐    ┌──────────────────────────────┐     │    │
│  │  │  Log Analytics       │    │  Recovery Services Vault     │     │    │
│  │  │  Workspace           │    │  (Backup)                    │     │    │
│  │  │                      │    │                              │     │    │
│  │  │  • VM Insights       │    │  • File Share Backups        │     │    │
│  │  │  • Security Logs     │    │  • 30-day retention          │     │    │
│  │  │  • Performance Data  │    │  • Weekly/Monthly snapshots  │     │    │
│  │  └──────────────────────┘    └──────────────────────────────┘     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
│                                                                              │
│  ┌────────────────────────────────────────────────────────────────────┐    │
│  │                      Entra ID (Azure AD)                            │    │
│  │                                                                      │    │
│  │  ┌──────────────────────┐    ┌──────────────────────────────┐     │    │
│  │  │  Security Group:     │    │  Security Group:             │     │    │
│  │  │  sg-dev-environment- │    │  sg-dev-environment-         │     │    │
│  │  │  users               │    │  admins                      │     │    │
│  │  │                      │    │                              │     │    │
│  │  │  • VM User Login     │    │  • VM Admin Login            │     │    │
│  │  │  • Reader Access     │    │  • Contributor Access        │     │    │
│  │  └──────────────────────┘    └──────────────────────────────┘     │    │
│  └────────────────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────────────────┘
```

## Network Flow Diagram

```
┌─────────────┐
│   Internet  │
└──────┬──────┘
       │
       │ HTTPS (443)
       ▼
┌─────────────────┐
│ Azure Bastion   │ ◄─── Public IP (Standard SKU)
│  (Hub VNet)     │
└────────┬────────┘
         │
         │ SSH (22) - Private
         │ VNet Peering
         ▼
┌─────────────────────────┐
│   Dev VM (Private IP)   │
│   No Public IP          │
│                         │
│   • Git, Docker         │
│   • Azure CLI           │
│   • VS Code Server      │
│   • Development Tools   │
└────────┬────────────────┘
         │
         │ SMB (445) - Private
         │ Private Endpoint
         ▼
┌─────────────────────────┐
│  Azure Files Storage    │
│  (Private Endpoint)     │
│                         │
│  • /mnt/homes           │
│  • /mnt/projects        │
└─────────────────────────┘
```

## Security Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Security Layers                          │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Layer 1: Identity & Access                                │
│  ┌───────────────────────────────────────────────────┐    │
│  │ • Entra ID Authentication                         │    │
│  │ • RBAC Role Assignments                           │    │
│  │ • Just-In-Time (JIT) Access via PIM              │    │
│  │ • SSH Key-based Authentication                    │    │
│  │ • No Password Authentication                      │    │
│  └───────────────────────────────────────────────────┘    │
│                                                             │
│  Layer 2: Network Security                                 │
│  ┌───────────────────────────────────────────────────┐    │
│  │ • No Public IPs on VMs                            │    │
│  │ • Network Security Groups (NSGs)                  │    │
│  │ • Private Endpoints for Storage                   │    │
│  │ • Hub-Spoke Network Isolation                     │    │
│  │ • Azure Bastion for Secure Access                 │    │
│  └───────────────────────────────────────────────────┘    │
│                                                             │
│  Layer 3: Data Protection                                  │
│  ┌───────────────────────────────────────────────────┐    │
│  │ • Encryption at Rest (Platform Keys)              │    │
│  │ • Encryption in Transit (TLS 1.2+)                │    │
│  │ • Automated Backups (30-day retention)            │    │
│  │ • Soft Delete Enabled                             │    │
│  └───────────────────────────────────────────────────┘    │
│                                                             │
│  Layer 4: Monitoring & Compliance                          │
│  ┌───────────────────────────────────────────────────┐    │
│  │ • Microsoft Defender for Cloud                    │    │
│  │ • Log Analytics & VM Insights                     │    │
│  │ • Azure Policy Enforcement                        │    │
│  │ • Security Alerts & Notifications                 │    │
│  │ • Audit Logging                                   │    │
│  └───────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
```

## Component Details

### Compute Layer

| Component | Specification | Purpose |
|-----------|--------------|---------|
| VM Size | Standard_D8as_v5 | 8 vCPU, 32GB RAM for development |
| OS | Ubuntu 22.04 LTS / RHEL 9 | Enterprise Linux distributions |
| Disk | 128GB Premium SSD | Fast OS disk performance |
| Identity | System + User Assigned | Managed identity for Azure services |
| Extensions | Azure Monitor, AAD Login | Monitoring and authentication |

### Storage Layer

| Component | Specification | Purpose |
|-----------|--------------|---------|
| Account Type | FileStorage (Premium) | High-performance file shares |
| Replication | ZRS (Zone-Redundant) | High availability within region |
| Protocol | SMB 3.0 | Secure file sharing protocol |
| Quota | 1TB per share | Scalable storage capacity |
| Backup | Daily with 30-day retention | Data protection |

### Network Layer

| Component | Specification | Purpose |
|-----------|--------------|---------|
| Hub VNet | 10.0.0.0/16 | Shared services network |
| Dev VNet | 10.1.0.0/16 | Development workload network |
| Bastion Subnet | 10.0.1.0/26 | Azure Bastion service |
| Compute Subnet | 10.1.1.0/24 | Development VMs |
| Endpoints Subnet | 10.1.2.0/24 | Private endpoints |

### Security Layer

| Component | Specification | Purpose |
|-----------|--------------|---------|
| NSG Rules | Deny all inbound by default | Network segmentation |
| Private DNS | privatelink.file.core.windows.net | Private endpoint resolution |
| Defender | Standard tier for VMs | Threat protection |
| Log Analytics | 90-day retention | Security monitoring |

## Data Flow Scenarios

### Scenario 1: Developer Connects via Bastion

```
Developer → Azure Portal → Bastion → Dev VM
    │            │            │         │
    │            │            │         └─→ Authenticated via Entra ID
    │            │            └─→ SSH over private network
    │            └─→ Bastion validates access
    └─→ Authenticates with Entra ID
```

### Scenario 2: Developer Uses VS Code Tunnel

```
Developer → VS Code → Tunnel Service → Dev VM
    │          │           │              │
    │          │           │              └─→ Outbound HTTPS connection
    │          │           └─→ Microsoft tunnel service
    │          └─→ Remote extension
    └─→ Authenticates with Microsoft account
```

### Scenario 3: VM Accesses Azure Files

```
Dev VM → Private Endpoint → Storage Account → File Share
   │            │                  │              │
   │            │                  │              └─→ /homes or /projects
   │            │                  └─→ Validates managed identity
   │            └─→ Private network (10.1.2.0/24)
   └─→ Uses managed identity for auth
```

### Scenario 4: Monitoring & Logging

```
Dev VM → Azure Monitor Agent → Log Analytics → Insights/Alerts
   │            │                     │              │
   │            │                     │              └─→ Dashboards & alerts
   │            │                     └─→ Stores logs & metrics
   │            └─→ Collects telemetry
   └─→ Generates logs & metrics
```

## Scalability Considerations

### Vertical Scaling (Per VM)

```
Small Team (1-3 devs):
├─ VM: Standard_D4as_v5 (4 vCPU, 16GB)
├─ Storage: 512GB
└─ Cost: ~$400/month

Medium Team (5-7 devs):
├─ VM: Standard_D8as_v5 (8 vCPU, 32GB)
├─ Storage: 1TB
└─ Cost: ~$740/month

Large Team (10+ devs):
├─ VM: Standard_D16as_v5 (16 vCPU, 64GB)
├─ Storage: 2TB
└─ Cost: ~$1,400/month
```

### Horizontal Scaling (Multiple VMs)

```
Option A: Shared VM
├─ 1 large VM for entire team
├─ Linux users for separation
├─ Lower cost, simpler management
└─ Suitable for: Small teams, similar workloads

Option B: Per-User VMs
├─ 1 VM per developer
├─ Complete isolation
├─ Higher cost, more management
└─ Suitable for: Large teams, diverse workloads
```

## High Availability Design

```
┌─────────────────────────────────────────┐
│         Availability Features           │
├─────────────────────────────────────────┤
│                                         │
│  Storage: Zone-Redundant (ZRS)         │
│  ├─ 3 copies across availability zones │
│  └─ 99.9% availability SLA             │
│                                         │
│  VMs: Single instance                   │
│  ├─ Premium SSD for 99.9% SLA          │
│  └─ Can add Availability Sets/Zones    │
│                                         │
│  Bastion: Standard SKU                  │
│  ├─ Built-in redundancy                │
│  └─ 99.95% availability SLA            │
│                                         │
│  Backup: Automated daily                │
│  ├─ 30-day retention                   │
│  └─ Point-in-time recovery             │
└─────────────────────────────────────────┘
```

## Disaster Recovery

```
┌─────────────────────────────────────────┐
│         DR Strategy                     │
├─────────────────────────────────────────┤
│                                         │
│  RTO (Recovery Time Objective): 4 hours │
│  RPO (Recovery Point Objective): 24 hrs │
│                                         │
│  Recovery Steps:                        │
│  1. Restore file shares from backup     │
│  2. Redeploy VMs via Terraform          │
│  3. Restore user data from Azure Files  │
│  4. Verify connectivity & access        │
│                                         │
│  Backup Locations:                      │
│  ├─ Azure Files: Same region            │
│  ├─ Terraform State: Azure Storage      │
│  └─ Code: Git repositories              │
└─────────────────────────────────────────┘
```

## Cost Breakdown

```
┌─────────────────────────────────────────────────────┐
│  Monthly Cost Estimate (East US, 1 VM)             │
├─────────────────────────────────────────────────────┤
│                                                     │
│  Compute:                                           │
│  ├─ D8as_v5 VM (730 hrs)           $280            │
│  ├─ Premium SSD (128GB)             $20            │
│  └─ Managed Identity                 $0            │
│                                                     │
│  Networking:                                        │
│  ├─ Azure Bastion (Standard)       $140            │
│  ├─ VNet Peering                     $5            │
│  └─ Private Endpoints                $7            │
│                                                     │
│  Storage:                                           │
│  ├─ Premium Files (1TB)            $200            │
│  ├─ Backup Storage (100GB)          $10            │
│  └─ Transactions                     $5            │
│                                                     │
│  Security & Monitoring:                             │
│  ├─ Log Analytics (50GB)           $120            │
│  ├─ Defender for Servers            $15            │
│  └─ Sentinel (Optional)              $0            │
│                                                     │
│  ─────────────────────────────────────────         │
│  Total:                            ~$740/month      │
│                                                     │
│  With Reserved Instances (1-year):                  │
│  Total:                            ~$520/month      │
│  Savings:                           30% ($220)      │
└─────────────────────────────────────────────────────┘
```

## Compliance & Governance

```
┌─────────────────────────────────────────┐
│         Compliance Features             │
├─────────────────────────────────────────┤
│                                         │
│  Azure Policy:                          │
│  ├─ Require tags on all resources
