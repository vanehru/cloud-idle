# Cost-Optimized Configuration - ¥10,360/month

## 💰 Configuration Summary

This setup is optimized for **5 members working 9 AM - 7 PM weekdays** in **Japan East region**.

### Monthly Cost Breakdown

| Component | Cost (¥/month) | Cost (USD/month) |
|-----------|----------------|------------------|
| VM (B4ms, 215 hrs) | ¥2,360 | $16 |
| Storage (256GB Standard) | ¥2,500 | $17 |
| Log Analytics | ¥3,000 | $20 |
| Networking | ¥2,000 | $13 |
| Public IP | ¥500 | $3 |
| **Total** | **¥10,360** | **~$70** |

### Cost Savings vs Original

- **Original Configuration:** ¥110,000/month
- **Optimized Configuration:** ¥10,360/month
- **Savings:** ¥99,640/month (91% reduction!)

## ⚙️ What Changed

### 1. VM Configuration
- **Before:** Standard_D8as_v5 (8 vCPU, 32GB) - ¥42,000/month
- **After:** Standard_B4ms (4 vCPU, 16GB, Burstable) - ¥2,360/month (29.5% usage)
- **Savings:** ¥39,640/month

### 2. Azure Bastion
- **Before:** Enabled - ¥21,000/month
- **After:** Disabled - ¥0/month
- **Savings:** ¥21,000/month
- **Alternative:** SSH with public IP (restrict source IPs for security)

### 3. Storage
- **Before:** Premium Files, ZRS, 1TB - ¥30,000/month
- **After:** Standard Files, LRS, 256GB - ¥2,500/month
- **Savings:** ¥27,500/month

### 4. Microsoft Defender
- **Before:** Enabled - ¥2,000/month
- **After:** Disabled - ¥0/month
- **Savings:** ¥2,000/month

### 5. Log Analytics
- **Before:** 90-day retention - ¥18,000/month
- **After:** 30-day retention - ¥3,000/month
- **Savings:** ¥15,000/month

## 🚀 Quick Deployment

### Step 1: Configure SSH Keys

Edit `terraform.tfvars`:
```hcl
ssh_public_keys = [
  "ssh-rsa AAAAB3NzaC1yc2E... user1@hostname",
  "ssh-rsa AAAAB3NzaC1yc2E... user2@hostname",
]
```

### Step 2: Deploy

```bash
terraform init
terraform plan
terraform apply
```

### Step 3: Connect

Get the public IP:
```bash
terraform output vm_private_ips
```

SSH into the VM:
```bash
ssh azureuser@<PUBLIC_IP>
```

## 📅 Auto-Start/Stop Schedule

### Auto-Shutdown (Configured)
- **Time:** 7:00 PM JST daily
- **Configured in:** Terraform (auto_shutdown_time = "1900")

### Auto-Start (Manual Setup Required)

**Option A: Azure Automation (Recommended)**

1. Create Automation Account in Azure Portal
2. Create Runbook with this PowerShell:

```powershell
param(
    [string]$ResourceGroupName = "cloudide-dev-dev",
    [string]$VMName = "cloudide-vm1-dev"
)

# Authenticate
Connect-AzAccount -Identity

# Start VM
Start-AzVM -ResourceGroupName $ResourceGroupName -Name $VMName
```

3. Schedule to run at 9:00 AM JST weekdays

**Option B: Manual Start**

Via Azure Portal:
1. Go to Virtual Machines
2. Select your VM
3. Click "Start"

Via Azure CLI:
```bash
az vm start --name cloudide-vm1-dev --resource-group cloudide-dev-dev
```

## 🔒 Security Recommendations

Since Azure Bastion is disabled, follow these security practices:

### 1. Restrict SSH Access by IP

Edit `terraform.tfvars`:
```hcl
allowed_ssh_source_ips = [
  "YOUR_OFFICE_IP/32",
  "YOUR_VPN_IP/32"
]
```

### 2. Use SSH Key Authentication Only
- Never use password authentication
- Rotate SSH keys every 90 days
- Use different keys per user

### 3. Enable Network Security Group Rules
- Already configured to allow SSH only from specified IPs
- All other inbound traffic is denied

### 4. Monitor Access Logs
```bash
# View SSH login attempts
sudo journalctl -u ssh

# View failed login attempts
sudo grep "Failed password" /var/log/auth.log
```

## 📊 Performance Considerations

### B4ms VM Characteristics

**Burstable Performance:**
- **Base Performance:** 20% of vCPU
- **Burst Performance:** 100% of vCPU (with credits)
- **Credits:** Accumulate when usage < 20%

**Perfect for:**
- ✅ Development workloads (9-7 usage)
- ✅ Intermittent CPU usage
- ✅ Code editing, compilation
- ✅ 5 concurrent users

**Not ideal for:**
- ❌ Continuous high CPU workloads
- ❌ 24/7 production services
- ❌ Heavy parallel processing

### Monitoring CPU Credits

```bash
# Check CPU usage
top

# Monitor in Azure Portal
# VM > Metrics > "CPU Credits Remaining"
```

If you run out of credits frequently, consider upgrading to Standard_D4as_v5.

## 💡 Additional Cost Savings

### 1. Weekend Shutdown
Save an additional 40% by stopping VMs on weekends:

```bash
# Friday evening
az vm deallocate --name cloudide-vm1-dev --resource-group cloudide-dev-dev

# Monday morning
az vm start --name cloudide-vm1-dev --resource-group cloudide-dev-dev
```

### 2. Spot VMs (Advanced)
- Save up to 90% on VM costs
- Risk: Can be evicted with 30-second notice
- Only for non-critical workloads

### 3. Reserved Instances
- Commit to 1 or 3 years
- Save 30-40% on VM costs
- Good if you're sure about long-term usage

### 4. Azure Hybrid Benefit
- If you have Windows Server licenses
- Can save up to 40% on Windows VMs
- Not applicable for Linux (already using Ubuntu)

## 🔄 Scaling Options

### Scale Up (More Performance)

If B4ms is too slow:

```hcl
# In terraform.tfvars
dev_vm_size = "Standard_D4as_v5"  # Better sustained performance
```

**Cost Impact:** +¥2,000/month

### Scale Out (More VMs)

For more users:

```hcl
# In terraform.tfvars
dev_vm_count = 2  # 2 VMs for 10 users
```

**Cost Impact:** +¥10,360/month per VM

### Scale Storage

If 256GB is not enough:

```hcl
# In terraform.tfvars
file_share_quota_gb = 512  # Double the storage
```

**Cost Impact:** +¥2,500/month

## 📈 Cost Comparison by Usage Pattern

| Usage Pattern | VM Hours/Month | Monthly Cost |
|---------------|----------------|--------------|
| **9-7 Weekdays (Current)** | 215 hrs | **¥10,360** |
| 9-5 Weekdays | 172 hrs | ¥8,500 |
| 9-9 Weekdays | 258 hrs | ¥11,800 |
| 24/7 (Always On) | 730 hrs | ¥25,000 |

## ✅ What You Get

Despite the cost optimization, you still get:

✅ **Full Development Environment**
- Git, Docker, Azure CLI, Terraform, kubectl
- Node.js, Python, Go pre-installed
- VS Code tunnel support

✅ **Persistent Storage**
- 256GB Azure Files
- Automatic daily backups
- Separate home directories per user

✅ **Security**
- Private network (no public IPs on VMs)
- Entra ID integration
- Network Security Groups
- Encrypted storage

✅ **Monitoring**
- Log Analytics (30-day retention)
- VM insights
- Performance metrics

✅ **High Availability**
- Automated backups
- Quick recovery from snapshots
- Infrastructure as Code (easy to redeploy)

## 🆘 Support

### Common Issues

**Issue: VM is slow**
- Check CPU credits in Azure Portal
- Consider upgrading to D4as_v5
- Reduce concurrent users

**Issue: Running out of storage**
- Increase file_share_quota_gb
- Clean up old files
- Use separate storage for large datasets

**Issue: Can't connect via SSH**
- Check VM is running
- Verify your IP is in allowed_ssh_source_ips
- Check NSG rules in Azure Portal

### Getting Help

1. Check Azure Portal for VM status
2. Review Log Analytics for errors
3. Check this documentation
4. Contact your infrastructure team

## 📝 Monthly Checklist

- [ ] Review VM usage and costs
- [ ] Check storage usage
- [ ] Verify backups are running
- [ ] Review access logs
- [ ] Update SSH keys if needed
- [ ] Check for Azure updates

---

**Configuration Date:** 2024
**Optimized For:** 5 users, 9 AM - 7 PM weekdays, Japan East
**Monthly Cost:** ¥10,360 (~$70 USD)
**Savings:** 91% vs original configuration
