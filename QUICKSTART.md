# Quick Start Guide

Get your Azure Cloud Development Environment up and running in 15 minutes!

## Prerequisites Checklist

- [ ] Azure CLI installed and authenticated
- [ ] Terraform >= 1.5.0 installed
- [ ] Azure subscription with Owner/Contributor access
- [ ] Entra ID permissions to create groups

## 5-Step Deployment

### Step 1: Configure (2 minutes)

```bash
# Copy example configuration
cp terraform.tfvars.example terraform.tfvars

# Edit with your settings
nano terraform.tfvars
```

**Minimum required changes:**
```hcl
location = "eastus"  # Your preferred region

# Add your SSH public key
ssh_public_keys = [
  "ssh-rsa AAAAB3NzaC... your-email@example.com"
]
```

### Step 2: Initialize (1 minute)

```bash
terraform init
```

### Step 3: Plan (2 minutes)

```bash
terraform plan -out=tfplan
```

Review the output - you should see ~40-50 resources to be created.

### Step 4: Deploy (15-20 minutes)

```bash
terraform apply tfplan
```

☕ Grab a coffee while Azure provisions your infrastructure!

### Step 5: Get Connection Info (1 minute)

```bash
terraform output connection_instructions
```

## What Gets Created?

✅ **3 Resource Groups**
- Hub (networking)
- Dev (compute & storage)
- Security (monitoring)

✅ **Networking**
- Hub-spoke VNet topology
- Azure Bastion for secure access
- Private DNS zones
- Network Security Groups

✅ **Compute**
- Development VM(s) with Ubuntu/RHEL
- Pre-installed tools (Git, Docker, Azure CLI, Terraform, etc.)
- Managed identities
- Auto-shutdown schedules

✅ **Storage**
- Azure Files Premium for home directories
- Private endpoints
- Automated backups

✅ **Security**
- Entra ID groups for access control
- RBAC role assignments
- Log Analytics workspace
- Microsoft Defender (optional)
- Security policies

✅ **Monitoring**
- VM insights
- Performance metrics
- Security alerts
- Cost tracking tags

## First Login

### Via Azure Portal (Easiest)

1. Go to [Azure Portal](https://portal.azure.com)
2. Navigate to **Virtual Machines**
3. Click on your dev VM (e.g., `cloudide-vm1-dev`)
4. Click **Connect** → **Bastion**
5. Enter username: `azureuser`
6. Select **SSH Private Key from Local File**
7. Upload your private key
8. Click **Connect**

### Via VS Code (Recommended for Development)

1. SSH into VM via Bastion first
2. Run: `code tunnel`
3. Follow authentication prompts
4. Open VS Code on your local machine
5. Install "Remote - Tunnels" extension
6. Connect to your tunnel
7. Start coding! 🚀

## Add Team Members

### Quick Method (Azure Portal)

1. Go to **Azure Active Directory** → **Groups**
2. Find `sg-dev-environment-users`
3. Click **Members** → **Add members**
4. Search and add users
5. Done! They can now access the environment

### CLI Method

```bash
# Get user's object ID
USER_ID=$(az ad user show --id user@example.com --query id -o tsv)

# Add to users group
az ad group member add \
  --group sg-dev-environment-users \
  --member-id $USER_ID
```

## Common First Tasks

### 1. Mount Azure Files

```bash
# Get storage account name from outputs
STORAGE_ACCOUNT=$(terraform output -raw storage_account_name)

# Create mount point
sudo mkdir -p /mnt/homes

# Mount (credentials configured via cloud-init)
sudo mount -t cifs //${STORAGE_ACCOUNT}.file.core.windows.net/homes /mnt/homes \
  -o credentials=/etc/smbcredentials/${STORAGE_ACCOUNT}.cred,dir_mode=0777,file_mode=0777
```

### 2. Create User Home Directories

```bash
# For each user
sudo mkdir -p /mnt/homes/username
sudo chown username:username /mnt/homes/username
```

### 3. Test Installed Tools

```bash
# Check versions
git --version
docker --version
az --version
terraform --version
kubectl version --client
node --version
python3 --version
go version
```

### 4. Clone Your First Project

```bash
cd /mnt/homes/$(whoami)
git clone https://github.com/your-org/your-project.git
cd your-project
```

## Verify Deployment

Run these checks to ensure everything is working:

```bash
# Check VM is running
az vm list --resource-group $(terraform output -raw dev_resource_group_name) --output table

# Check Bastion is provisioned
az network bastion list --output table

# Check storage account
az storage account show --name $(terraform output -raw storage_account_name)

# Check Entra ID groups
az ad group list --filter "startswith(displayName,'sg-dev-environment')" --output table

# Check Log Analytics
az monitor log-analytics workspace list --output table
```

## Troubleshooting

### Can't connect to VM?

```bash
# Check VM status
az vm get-instance-view \
  --name $(terraform output -json vm_names | jq -r '.[0]') \
  --resource-group $(terraform output -raw dev_resource_group_name)

# Start VM if stopped
az vm start \
  --name $(terraform output -json vm_names | jq -r '.[0]') \
  --resource-group $(terraform output -raw dev_resource_group_name)
```

### Terraform errors?

```bash
# Re-authenticate
az login
az account set --subscription "YOUR_SUBSCRIPTION_ID"

# Re-initialize
terraform init -upgrade

# Try again
terraform plan
```

### Need to start over?

```bash
# Destroy everything
terraform destroy

# Wait for completion, then redeploy
terraform apply
```

## Cost Management

### Current Spending

```bash
# View cost analysis in portal
az portal dashboard show
```

### Reduce Costs

```bash
# Stop VMs when not in use
az vm deallocate \
  --name $(terraform output -json vm_names | jq -r '.[0]') \
  --resource-group $(terraform output -raw dev_resource_group_name)

# Start when needed
az vm start \
  --name $(terraform output -json vm_names | jq -r '.[0]') \
  --resource-group $(terraform output -raw dev_resource_group_name)
```

**Auto-shutdown is enabled by default at 7 PM!**

## Next Steps

1. ✅ **Customize your environment**
   - Edit `terraform.tfvars` for your needs
   - Adjust VM sizes, storage quotas, etc.

2. ✅ **Set up CI/CD**
   - Configure GitHub Actions or Azure DevOps
   - Automate deployments

3. ✅ **Add monitoring**
   - Set up custom alerts
   - Configure dashboards

4. ✅ **Document for your team**
   - Create team-specific guides
   - Share access procedures

5. ✅ **Scale as needed**
   - Add more VMs: `dev_vm_count = 2`
   - Increase storage: `file_share_quota_gb = 2048`

## Getting Help

- 📖 Full documentation: See `DEPLOYMENT_GUIDE.md`
- 🏗️ Architecture details: See `task.md`
- 🔧 Terraform docs: See `README.md`
- 💬 Issues: Contact your infrastructure team

## Cleanup

When you're done testing:

```bash
# Destroy all resources
terraform destroy

# Confirm by typing 'yes'
```

---

**🎉 Congratulations!** You now have a production-grade cloud development environment!

**Estimated Setup Time:** 15-20 minutes  
**Estimated Monthly Cost:** ~$740 (can be optimized)  
**Team Capacity:** 5-10 developers per VM

---

**Pro Tips:**

💡 Use VS Code tunnels for the best development experience  
💡 Enable auto-shutdown to save costs  
💡 Use Azure Reserved Instances for 40% savings  
💡 Tag everything for cost tracking  
💡 Regular backups are enabled by default  
💡 Monitor Log Analytics for security insights  

Happy coding! 🚀
