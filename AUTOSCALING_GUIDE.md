# Auto-Scaling Configuration Guide

## 🔄 Automatic VM Scaling Based on Users

This guide explains how to configure automatic scaling of VMs based on the number of active users.

## 📊 Scaling Strategy

### Current Setup (Manual Scaling)
- **Default:** 1 VM for 5 users
- **Manual:** Change `dev_vm_count` in terraform.tfvars
- **Cost:** ¥10,360 per VM

### Auto-Scaling Options

## Option 1: Per-User VM Scaling (Recommended)

### Configuration

**Rule:** 1 VM per 5 users (or customize ratio)

Edit `terraform.tfvars`:
```hcl
# Number of users in your team
team_size = 5

# Users per VM (adjust based on workload)
users_per_vm = 5

# Calculated automatically: team_size / users_per_vm
# 5 users / 5 per VM = 1 VM
# 10 users / 5 per VM = 2 VMs
# 15 users / 5 per VM = 3 VMs
```

### Scaling Examples

| Team Size | Users per VM | VMs Created | Monthly Cost |
|-----------|--------------|-------------|--------------|
| 5 users | 5 | 1 VM | ¥10,360 |
| 10 users | 5 | 2 VMs | ¥20,720 |
| 15 users | 5 | 3 VMs | ¥31,080 |
| 20 users | 5 | 4 VMs | ¥41,440 |
| 25 users | 5 | 5 VMs | ¥51,800 |

**Adjust ratio for different workloads:**
```hcl
# Heavy workloads: 3 users per VM
users_per_vm = 3

# Light workloads: 10 users per VM
users_per_vm = 10
```

## Option 2: Azure Virtual Machine Scale Sets (VMSS)

### Features
- ✅ Automatic scaling based on CPU/memory
- ✅ Scale out when busy, scale in when idle
- ✅ Load balancing across VMs
- ✅ Health monitoring

### Configuration

Create `modules/compute-vmss/main.tf`:

```hcl
resource "azurerm_linux_virtual_machine_scale_set" "dev" {
  name                = "${var.resource_prefix}-vmss-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.vm_size
  instances           = var.min_instances
  
  admin_username = var.admin_username
  
  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_keys[0]
  }
  
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
  
  os_disk {
    storage_account_type = "Premium_LRS"
    caching              = "ReadWrite"
  }
  
  network_interface {
    name    = "dev-nic"
    primary = true
    
    ip_configuration {
      name      = "internal"
      primary   = true
      subnet_id = var.subnet_id
    }
  }
  
  # Auto-scaling configuration
  automatic_instance_repair {
    enabled      = true
    grace_period = "PT30M"
  }
}

# Auto-scale settings
resource "azurerm_monitor_autoscale_setting" "dev" {
  name                = "${var.resource_prefix}-autoscale-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  target_resource_id  = azurerm_linux_virtual_machine_scale_set.dev.id
  
  profile {
    name = "defaultProfile"
    
    capacity {
      default = var.min_instances
      minimum = var.min_instances
      maximum = var.max_instances
    }
    
    # Scale out rule (add VMs)
    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_linux_virtual_machine_scale_set.dev.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "GreaterThan"
        threshold          = 75
      }
      
      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }
    
    # Scale in rule (remove VMs)
    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_linux_virtual_machine_scale_set.dev.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "LessThan"
        threshold          = 25
      }
      
      scale_action {
        direction = "Decrease"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }
  }
  
  # Schedule-based scaling (9 AM - 7 PM)
  profile {
    name = "workingHours"
    
    capacity {
      default = var.working_hours_instances
      minimum = var.working_hours_instances
      maximum = var.max_instances
    }
    
    recurrence {
      timezone = "Tokyo Standard Time"
      days     = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]
      hours    = [9]
      minutes  = [0]
    }
  }
  
  # Off-hours scaling (scale to 0 or minimum)
  profile {
    name = "offHours"
    
    capacity {
      default = 0
      minimum = 0
      maximum = 1
    }
    
    recurrence {
      timezone = "Tokyo Standard Time"
      days     = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]
      hours    = [19]
      minutes  = [0]
    }
  }
}
```

### VMSS Configuration Variables

```hcl
# In terraform.tfvars
min_instances = 1              # Minimum VMs (always running)
max_instances = 5              # Maximum VMs (scale limit)
working_hours_instances = 2    # VMs during 9-7 hours

# Scaling thresholds
cpu_scale_out_threshold = 75   # Add VM when CPU > 75%
cpu_scale_in_threshold = 25    # Remove VM when CPU < 25%
```

### VMSS Cost Example

**Scenario: 5 users, variable workload**

| Time | Load | VMs Running | Hourly Cost | Daily Cost |
|------|------|-------------|-------------|------------|
| 9 AM - 12 PM | Low | 1 VM | ¥11/hr | ¥33 |
| 12 PM - 3 PM | High | 3 VMs | ¥33/hr | ¥99 |
| 3 PM - 7 PM | Medium | 2 VMs | ¥22/hr | ¥88 |
| 7 PM - 9 AM | Off | 0 VMs | ¥0/hr | ¥0 |

**Monthly Cost:** ~¥12,000-15,000 (vs ¥10,360 fixed)

## Option 3: User-Based Auto-Provisioning

### Concept
Automatically create/destroy VMs based on active users in Entra ID group.

### Implementation

Create `scripts/auto-scale-users.sh`:

```bash
#!/bin/bash

# Get number of users in Entra ID group
USER_COUNT=$(az ad group member list \
  --group "sg-dev-environment-users" \
  --query "length(@)" -o tsv)

# Calculate required VMs (5 users per VM)
USERS_PER_VM=5
REQUIRED_VMS=$(( (USER_COUNT + USERS_PER_VM - 1) / USERS_PER_VM ))

# Get current VM count
CURRENT_VMS=$(terraform output -json vm_ids | jq 'length')

echo "Users: $USER_COUNT"
echo "Required VMs: $REQUIRED_VMS"
echo "Current VMs: $CURRENT_VMS"

# Scale if needed
if [ $REQUIRED_VMS -ne $CURRENT_VMS ]; then
  echo "Scaling from $CURRENT_VMS to $REQUIRED_VMS VMs..."
  
  # Update terraform.tfvars
  sed -i "s/dev_vm_count = .*/dev_vm_count = $REQUIRED_VMS/" terraform.tfvars
  
  # Apply changes
  terraform apply -auto-approve
  
  echo "Scaling complete!"
else
  echo "No scaling needed."
fi
```

### Schedule with Azure Automation

```powershell
# Azure Automation Runbook
param(
    [string]$ResourceGroupName = "cloudide-dev-dev",
    [string]$GroupName = "sg-dev-environment-users"
)

# Get user count
$users = Get-AzADGroupMember -GroupDisplayName $GroupName
$userCount = $users.Count

# Calculate VMs needed
$usersPerVM = 5
$requiredVMs = [Math]::Ceiling($userCount / $usersPerVM)

# Get current VMs
$currentVMs = (Get-AzVM -ResourceGroupName $ResourceGroupName | Where-Object {$_.Name -like "cloudide-vm*"}).Count

Write-Output "Users: $userCount"
Write-Output "Required VMs: $requiredVMs"
Write-Output "Current VMs: $currentVMs"

if ($requiredVMs -ne $currentVMs) {
    Write-Output "Scaling required!"
    # Trigger Terraform via webhook or Azure DevOps pipeline
}
```

## Option 4: Simple Manual Scaling

### Quick Scale Commands

**Scale Up (Add VMs):**
```bash
# Edit terraform.tfvars
dev_vm_count = 2  # Change from 1 to 2

# Apply
terraform apply
```

**Scale Down (Remove VMs):**
```bash
# Edit terraform.tfvars
dev_vm_count = 1  # Change from 2 to 1

# Apply
terraform apply
```

**Zero-Downtime Scaling:**
```bash
# Terraform will:
# 1. Create new VMs first
# 2. Wait for them to be ready
# 3. Then remove old VMs (if scaling down)
```

## 📊 Scaling Decision Matrix

| Scenario | Recommended Solution | Cost | Complexity |
|----------|---------------------|------|------------|
| **Fixed team (5 users)** | Manual (1 VM) | ¥10,360 | Low |
| **Growing team (5-20 users)** | Per-user scaling | ¥10k-40k | Low |
| **Variable workload** | VMSS with CPU scaling | ¥12k-20k | Medium |
| **Unpredictable usage** | VMSS with schedule | ¥15k-25k | Medium |
| **Large team (20+ users)** | VMSS + user-based | ¥40k+ | High |

## 🎯 Recommended Setup for Your Team

### Current: 5 Users

**Option A: Start Simple (Recommended)**
```hcl
# terraform.tfvars
dev_vm_count = 1  # Manual scaling
```

**Cost:** ¥10,360/month
**When to scale:** Manually add VMs when team grows

### Future: 10+ Users

**Option B: Per-User Auto-Scaling**
```hcl
# terraform.tfvars
team_size = 10
users_per_vm = 5
# Automatically creates 2 VMs
```

**Cost:** ¥20,720/month (2 VMs)
**Scales automatically** when you update team_size

### Advanced: Variable Workload

**Option C: VMSS with Auto-Scaling**
```hcl
# terraform.tfvars
min_instances = 1
max_instances = 5
working_hours_instances = 2
```

**Cost:** ¥12,000-25,000/month (variable)
**Scales based on CPU usage**

## 🔧 Implementation Steps

### Step 1: Choose Scaling Method

For your current needs (5 users), I recommend:
- **Now:** Manual scaling (1 VM)
- **Future:** Per-user scaling when team grows

### Step 2: Update Configuration

**For per-user scaling, add to `variables.tf`:**

```hcl
variable "team_size" {
  description = "Number of users in the team"
  type        = number
  default     = 5
}

variable "users_per_vm" {
  description = "Number of users per VM"
  type        = number
  default     = 5
}

locals {
  calculated_vm_count = ceil(var.team_size / var.users_per_vm)
}
```

**Update `main.tf`:**

```hcl
module "compute" {
  source = "./modules/compute"
  
  # Use calculated count instead of fixed
  vm_count = local.calculated_vm_count
  
  # ... other variables
}
```

### Step 3: Deploy

```bash
# Update team size in terraform.tfvars
team_size = 10  # Will create 2 VMs

# Apply
terraform apply
```

## 💰 Cost Comparison

### Fixed vs Auto-Scaling

| Users | Fixed (1 VM) | Per-User (5/VM) | VMSS (Auto) |
|-------|--------------|-----------------|-------------|
| 5 | ¥10,360 | ¥10,360 (1 VM) | ¥12,000 |
| 10 | ¥10,360 | ¥20,720 (2 VMs) | ¥18,000 |
| 15 | ¥10,360 | ¥31,080 (3 VMs) | ¥24,000 |
| 20 | ¥10,360 | ¥41,440 (4 VMs) | ¥30,000 |

**Note:** Fixed 1 VM becomes slow with 10+ users

## ✅ Summary

**Current Setup (5 users):**
- 1 VM (manual)
- ¥10,360/month
- Simple and cost-effective

**When to Scale:**
- **6-10 users:** Add 1 more VM manually
- **10+ users:** Implement per-user auto-scaling
- **Variable load:** Consider VMSS

**Scaling is Easy:**
```bash
# Just change one number
dev_vm_count = 2

# And apply
terraform apply
```

---

**Your infrastructure is designed to scale!** Start with 1 VM, and easily add more as your team grows. 🚀
