# Azure Cloud Development Environment - Deployment Guide

This guide provides step-by-step instructions for deploying the production-grade Cloud9-like development environment in Azure.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Pre-Deployment Setup](#pre-deployment-setup)
3. [Configuration](#configuration)
4. [Deployment Steps](#deployment-steps)
5. [Post-Deployment Configuration](#post-deployment-configuration)
6. [User Onboarding](#user-onboarding)
7. [Accessing the Environment](#accessing-the-environment)
8. [Troubleshooting](#troubleshooting)
9. [Maintenance](#maintenance)
10. [Cleanup](#cleanup)

---

## Prerequisites

### Required Tools

1. **Azure CLI** (version 2.50.0 or later)
   ```bash
   az --version
   ```
   Install: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli

2. **Terraform** (version 1.5.0 or later)
   ```bash
   terraform version
   ```
   Install: https://www.terraform.io/downloads

3. **Git**
   ```bash
   git --version
   ```

### Azure Permissions

You need the following permissions in your Azure subscription:

- **Owner** or **Contributor** role on the subscription
- **User Access Administrator** for RBAC assignments
- **Application Administrator** or **Global Administrator** in Entra ID for creating groups

### Azure Subscription

- Active Azure subscription
- Sufficient quota for:
  - Virtual Machines (D-series or B-series)
  - Public IP addresses (if using Bastion)
  - Storage accounts

---

## Pre-Deployment Setup

### 1. Authenticate to Azure

```bash
# Login to Azure
az login

# Set the subscription
az account set --subscription "YOUR_SUBSCRIPTION_ID"

# Verify the current subscription
az account show
```

### 2. Clone the Repository

```bash
git clone <repository-url>
cd cloud-idle
```

### 3. Generate SSH Keys (if needed)

```bash
# Generate SSH key pair
ssh-keygen -t rsa -b 4096 -f ~/.ssh/azure_dev_key -C "azure-dev-environment"

# Display public key
cat ~/.ssh/azure_dev_key.pub
```

---

## Configuration

### 1. Create terraform.tfvars

```bash
cp terraform.tfvars.example terraform.tfvars
```

### 2. Edit terraform.tfvars

Open `terraform.tfvars` and configure the following:

```hcl
# General Configuration
environment     = "dev"
resource_prefix = "cloudide"
location        = "eastus"

# Network Configuration
hub_vnet_address_space = ["10.0.0.0/16"]
dev_vnet_address_space = ["10.1.0.0/16"]

enable_bastion = true

# Compute Configuration
dev_vm_count = 1
dev_vm_size  = "Standard_D8as_v5"
dev_vm_os_type = "ubuntu"

# Add your SSH public keys
ssh_public_keys = [
  "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC... user1@hostname",
  "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQD... user2@hostname"
]

# Storage Configuration
storage_account_tier = "Premium"
file_share_quota_gb  = 1024

# Security Configuration
enable_defender_for_servers = true
log_retention_days = 90

# Tags
common_tags = {
  Environment = "dev"
  ManagedBy   = "Terraform"
  Project     = "Cloud-IDE"
  Owner       = "Infrastructure-Team"
  CostCenter  = "Engineering"
}
```

### 3. Review Variables

Review all variables in `variables.tf` to understand available options.

---

## Deployment Steps

### Step 1: Initialize Terraform

```bash
terraform init
```

This will:
- Download required providers (azurerm, azuread, random)
- Initialize the backend
- Prepare modules

### Step 2: Validate Configuration

```bash
terraform validate
```

### Step 3: Plan Deployment

```bash
terraform plan -out=tfplan
```

Review the plan carefully:
- Check resource counts
- Verify naming conventions
- Confirm network configurations
- Review security settings

### Step 4: Apply Configuration

```bash
terraform apply tfplan
```

**Deployment Time:** Approximately 15-25 minutes

The deployment will create:
- 3 Resource Groups (hub, dev, security)
- Hub and Dev Virtual Networks with peering
- Azure Bastion (if enabled)
- Development VM(s)
- Azure Files storage with private endpoints
- Log Analytics workspace
- Entra ID security groups
- RBAC role assignments
- Security policies

### Step 5: Save Outputs

```bash
terraform output > deployment-outputs.txt
```

---

## Post-Deployment Configuration

### 1. Add Users to Entra ID Groups

#### Via Azure Portal:

1. Navigate to **Azure Active Directory** > **Groups**
2. Find groups:
   - `sg-dev-environment-users`
   - `sg-dev-environment-admins`
3. Click on each group > **Members** > **Add members**
4. Search and add users

#### Via Azure CLI:

```bash
# Get group IDs
USER_GROUP_ID=$(az ad group show --group "sg-dev-environment-users" --query id -o tsv)
ADMIN_GROUP_ID=$(az ad group show --group "sg-dev-environment-admins" --query id -o tsv)

# Add user to users group
az ad group member add --group $USER_GROUP_ID --member-id <USER_OBJECT_ID>

# Add user to admins group
az ad group member add --group $ADMIN_GROUP_ID --member-id <USER_OBJECT_ID>
```

### 2. Configure Azure Files Mounting

SSH into the VM and configure Azure Files:

```bash
# Get storage account key
STORAGE_KEY=$(az storage account keys list \
  --resource-group <dev-rg-name> \
  --account-name <storage-account-name> \
  --query '[0].value' -o tsv)

# Create credentials file
sudo mkdir -p /etc/smbcredentials
echo "username=<storage-account-name>" | sudo tee /etc/smbcredentials/<storage-account-name>.cred
echo "password=$STORAGE_KEY" | sudo tee -a /etc/smbcredentials/<storage-account-name>.cred
sudo chmod 600 /etc/smbcredentials/<storage-account-name>.cred

# Mount Azure Files
sudo mount -t cifs //<storage-account-name>.file.core.windows.net/homes /mnt/homes \
  -o credentials=/etc/smbcredentials/<storage-account-name>.cred,dir_mode=0777,file_mode=0777
```

### 3. Set Up VS Code Tunnels

On each VM:

```bash
# Start VS Code tunnel
code tunnel

# Follow the authentication prompts
# Copy the URL and authenticate in browser
```

### 4. Configure User Home Directories

```bash
# Create user directories on Azure Files
sudo mkdir -p /mnt/homes/user1
sudo mkdir -p /mnt/homes/user2
sudo chown user1:user1 /mnt/homes/user1
sudo chown user2:user2 /mnt/homes/user2
```

---

## User Onboarding

### For Each New User:

1. **Add to Entra ID Group**
   ```bash
   az ad group member add --group sg-dev-environment-users --member-id <USER_OBJECT_ID>
   ```

2. **Create Home Directory**
   ```bash
   sudo mkdir -p /mnt/homes/<username>
   sudo chown <username>:<username> /mnt/homes/<username>
   ```

3. **Provide Access Instructions**
   - Share Bastion connection details
   - Provide VS Code tunnel setup guide
   - Share SSH key requirements

---

## Accessing the Environment

### Method 1: Azure Bastion (Recommended)

1. Navigate to Azure Portal
2. Go to **Virtual Machines**
3. Select your dev VM
4. Click **Connect** > **Bastion**
5. Enter credentials or use SSH key
6. Click **Connect**

### Method 2: VS Code Remote Tunnels

1. Open VS Code on local machine
2. Install "Remote - Tunnels" extension
3. Click Remote icon in bottom-left
4. Select "Connect to Tunnel"
5. Choose your dev VM tunnel
6. Start coding!

### Method 3: SSH via Bastion (CLI)

```bash
az network bastion ssh \
  --name <bastion-name> \
  --resource-group <hub-rg-name> \
  --target-resource-id <vm-resource-id> \
  --auth-type ssh-key \
  --username azureuser \
  --ssh-key ~/.ssh/azure_dev_key
```

---

## Troubleshooting

### Issue: Cannot connect to VM

**Solution:**
1. Check NSG rules
2. Verify Bastion is running
3. Confirm user is in correct Entra ID group
4. Check VM is running: `az vm get-instance-view`

### Issue: Azure Files not mounting

**Solution:**
1. Verify private endpoint is connected
2. Check storage account firewall rules
3. Verify credentials file permissions (600)
4. Test connectivity: `nslookup <storage-account>.file.core.windows.net`

### Issue: VS Code tunnel not working

**Solution:**
1. Ensure VS Code CLI is installed: `code --version`
2. Check internet connectivity from VM
3. Re-authenticate: `code tunnel user login`
4. Check firewall rules allow outbound HTTPS

### Issue: Terraform apply fails

**Solution:**
1. Check Azure CLI authentication: `az account show`
2. Verify subscription permissions
3. Check resource quotas
4. Review error messages in terraform output
5. Run `terraform plan` to identify issues

---

## Maintenance

### Regular Tasks

#### Weekly:
- Review VM utilization
- Check storage usage
- Review security alerts

#### Monthly:
- Update VM images
- Review and rotate access keys
- Audit user access
- Review cost reports

#### Quarterly:
- Review and update NSG rules
- Audit RBAC assignments
- Update Terraform modules
- Review backup policies

### Updating Infrastructure

```bash
# Pull latest changes
git pull

# Review changes
terraform plan

# Apply updates
terraform apply

# Verify
terraform output
```

### Scaling

#### Add More VMs:

```bash
# Edit terraform.tfvars
dev_vm_count = 2

# Apply changes
terraform apply
```

#### Increase Storage:

```bash
# Edit terraform.tfvars
file_share_quota_gb = 2048

# Apply changes
terraform apply
```

---

## Cleanup

### Destroy All Resources

**WARNING:** This will delete all resources and data!

```bash
# Review what will be destroyed
terraform plan -destroy

# Destroy resources
terraform destroy

# Confirm by typing 'yes'
```

### Partial Cleanup

To remove specific resources, use targeted destroy:

```bash
# Destroy specific VM
terraform destroy -target=module.compute.azurerm_linux_virtual_machine.main[0]

# Destroy storage
terraform destroy -target=module.storage
```

### Manual Cleanup

If Terraform destroy fails:

1. Delete resource groups via Portal or CLI:
   ```bash
   az group delete --name <rg-name> --yes --no-wait
   ```

2. Remove Entra ID groups:
   ```bash
   az ad group delete --group sg-dev-environment-users
   az ad group delete --group sg-dev-environment-admins
   ```

---

## Support and Documentation

### Additional Resources

- [Azure Bastion Documentation](https://docs.microsoft.com/en-us/azure/bastion/)
- [Azure Files Documentation](https://docs.microsoft.com/en-us/azure/storage/files/)
- [VS Code Remote Development](https://code.visualstudio.com/docs/remote/remote-overview)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

### Getting Help

For issues or questions:
1. Check this deployment guide
2. Review Terraform documentation
3. Check Azure service health
4. Contact your infrastructure team

---

## Security Best Practices

1. **Never commit terraform.tfvars** - Contains sensitive data
2. **Rotate SSH keys regularly** - Every 90 days
3. **Review NSG rules** - Ensure least privilege
4. **Enable MFA** - For all admin accounts
5. **Monitor logs** - Review Log Analytics regularly
6. **Keep Terraform updated** - Use latest stable versions
7. **Use remote state** - Store state in Azure Storage
8. **Tag all resources** - For cost tracking and management

---

## Cost Optimization

### Tips to Reduce Costs:

1. **Use auto-shutdown** - VMs stop at 7 PM by default
2. **Right-size VMs** - Start with smaller sizes
3. **Use Azure Reserved Instances** - For long-term workloads
4. **Monitor storage usage** - Delete unused data
5. **Review Log Analytics retention** - Adjust based on needs
6. **Disable Defender** - In non-production environments
7. **Use B-series VMs** - For development workloads

### Cost Estimation:

Approximate monthly costs (East US region):
- 1x D8as_v5 VM: ~$280/month
- Azure Bastion: ~$140/month
- 1TB Premium Files: ~$200/month
- Log Analytics (50GB): ~$120/month
- **Total: ~$740/month**

---

**Last Updated:** 2024
**Version:** 1.0
