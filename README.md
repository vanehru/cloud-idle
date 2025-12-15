# Azure Cloud Development Environment

Production-grade Cloud9-like development environment in Azure using Terraform.

## Architecture Overview

This infrastructure implements a secure, enterprise-grade development environment with:

- **Identity & Access**: Entra ID integration with RBAC
- **Networking**: Hub-spoke topology with Azure Bastion
- **Compute**: Development VMs in private subnets
- **Storage**: Azure Files for persistent home directories
- **Security**: Network isolation, JIT access, Defender for Cloud

## Prerequisites

- Azure CLI installed and authenticated
- Terraform >= 1.5.0
- Appropriate Azure subscription permissions
- Entra ID admin access for group management

## Quick Start

1. **Initialize Terraform**:
   ```bash
   terraform init
   ```

2. **Configure Variables**:
   Copy `terraform.tfvars.example` to `terraform.tfvars` and update values:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

3. **Plan Deployment**:
   ```bash
   terraform plan
   ```

4. **Deploy Infrastructure**:
   ```bash
   terraform apply
   ```

## Project Structure

```
.
├── main.tf                 # Root module configuration
├── variables.tf            # Input variables
├── outputs.tf              # Output values
├── terraform.tfvars.example # Example variables file
├── modules/
│   ├── network/           # Hub-spoke networking
│   ├── compute/           # Development VMs
│   ├── storage/           # Azure Files storage
│   ├── identity/          # Entra ID groups and RBAC
│   └── security/          # Security policies and monitoring
└── ansible/               # Configuration management (future)
    └── roles/
        ├── dev_base/
        ├── dev_users/
        └── dev_vscode_tunnel/

```

## Module Documentation

### Network Module
Creates hub-spoke vNet topology with:
- Hub vNet with Azure Bastion
- Dev spoke vNet with private subnets
- NSGs and security rules
- Private DNS zones

### Compute Module
Provisions development VMs with:
- Ubuntu/RHEL base images
- Managed identities
- No public IPs
- Auto-shutdown schedules

### Storage Module
Sets up persistent storage:
- Azure Files Premium shares
- Private endpoints
- Backup policies

### Identity Module
Manages access control:
- Entra ID security groups
- RBAC role assignments
- VM login permissions

### Security Module
Implements security controls:
- Azure Policy assignments
- Defender for Cloud
- Log Analytics workspace
- Diagnostic settings

## Post-Deployment

After Terraform completes:

1. **Add users to Entra ID groups**:
   - `sg-dev-environment-users` for standard access
   - `sg-dev-environment-admins` for elevated access

2. **Configure Ansible** (optional):
   ```bash
   cd ansible
   ansible-playbook -i inventory site.yml
   ```

3. **Connect to Dev Environment**:
   - Via Azure Bastion (SSH)
   - Via VS Code Remote Tunnels

## Cost Optimization

- VMs auto-shutdown at 7 PM daily (configurable)
- Use B-series or D-series VMs based on workload
- Consider Azure Reserved Instances for long-term use

## Security Considerations

- All VMs in private subnets (no public IPs)
- Access via Azure Bastion only
- Entra ID authentication required
- Network traffic logged and monitored
- Defender for Cloud enabled

## Maintenance

- Review and update NSG rules quarterly
- Rotate storage account keys annually
- Update VM images monthly
- Review RBAC assignments quarterly

## Support

For issues or questions, contact your infrastructure team.
