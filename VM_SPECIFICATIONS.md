# VM Cores and Memory Specifications

## 📊 Current Configuration

### Default VM: Standard_B4ms (Burstable)

**Specifications:**
- **vCPUs:** 4 cores
- **Memory:** 16 GB RAM
- **Storage:** 32 GB OS disk (Premium SSD)
- **Network:** Moderate bandwidth
- **Type:** Burstable (B-series)

**Cost:** ¥8,000/month (full-time) or ¥1,780/month (160 hours)

---

## 💻 VM Size Options & Specifications

### Budget-Friendly Options (Burstable B-Series)

#### 1. Standard_B2s
- **vCPUs:** 2 cores
- **Memory:** 4 GB RAM
- **Cost:** ¥3,000/month (full-time)
- **Best for:** 1-2 users, light workloads
- **⚠️ Not recommended** for 5 users

#### 2. Standard_B2ms
- **vCPUs:** 2 cores
- **Memory:** 8 GB RAM
- **Cost:** ¥5,000/month (full-time)
- **Best for:** 2-3 users, light workloads
- **⚠️ May be slow** for 5 users

#### 3. Standard_B4ms (CURRENT - RECOMMENDED)
 **vCPUs:** 4 cores
 **Memory:** 16 GB RAM
 > **Note:** You can use a Spot (Azure Spot VM) instance for this configuration, since the VM is mainly used for compute and all important data is stored on Azure storage (mounted volume). Spot VMs are cost-effective but can be evicted at any time, so they are best for stateless workloads that can tolerate interruptions.

#### 4. Standard_B8ms
- **vCPUs:** 8 cores
- **Memory:** 32 GB RAM
- **Cost:** ¥16,000/month (full-time)
- **Best for:** 10-15 users, heavy workloads
- **💡 Upgrade option** if B4ms is slow

---

### Performance Options (D-Series AMD)

#### 5. Standard_D2as_v5
- **vCPUs:** 2 cores
- **Memory:** 8 GB RAM
- **Cost:** ¥10,000/month (full-time)
- **Best for:** 2-3 users, consistent performance
- **Note:** Better sustained performance than B-series

#### 6. Standard_D4as_v5
- **vCPUs:** 4 cores
- **Memory:** 16 GB RAM
- **Cost:** ¥15,000/month (full-time)
- **Best for:** 5-7 users, consistent performance
- **💡 Alternative** to B4ms for sustained workloads

#### 7. Standard_D8as_v5
- **vCPUs:** 8 cores
- **Memory:** 32 GB RAM
- **Cost:** ¥30,000/month (full-time)
- **Best for:** 10-15 users, heavy workloads
- **💡 Upgrade option** for larger teams

#### 8. Standard_D16as_v5
- **vCPUs:** 16 cores
- **Memory:** 64 GB RAM
- **Cost:** ¥60,000/month (full-time)
- **Best for:** 20+ users, very heavy workloads
- **Note:** Expensive but powerful

---

## 📊 Detailed Comparison Table

| VM Size | vCPUs | RAM | Cost (Full) | Cost (160h) | Users | Workload |
|---------|-------|-----|-------------|-------------|-------|----------|
| **B2s** | 2 | 4 GB | ¥3,000 | ¥660 | 1-2 | Light |
| **B2ms** | 2 | 8 GB | ¥5,000 | ¥1,100 | 2-3 | Light |
| **B4ms** ⭐ | **4** | **16 GB** | **¥8,000** | **¥1,780** | **5-7** | **Dev** |
| **B8ms** | 8 | 32 GB | ¥16,000 | ¥3,520 | 10-15 | Heavy |
| **D2as_v5** | 2 | 8 GB | ¥10,000 | ¥2,200 | 2-3 | Sustained |
| **D4as_v5** | 4 | 16 GB | ¥15,000 | ¥3,300 | 5-7 | Sustained |
| **D8as_v5** | 8 | 32 GB | ¥30,000 | ¥6,600 | 10-15 | Heavy |
| **D16as_v5** | 16 | 64 GB | ¥60,000 | ¥13,200 | 20+ | Very Heavy |

⭐ = Current/Recommended configuration

---

## 🎯 Recommended Configuration for Your Team

### Current: 5 Users, 160 Hours Each

**VM:** Standard_B4ms
- **vCPUs:** 4 cores
- **Memory:** 16 GB RAM
- **Cost:** ¥1,780/month (160 hours)

**Why this is optimal:**
- ✅ **4 cores** = ~0.8 cores per user (sufficient for development)
- ✅ **16 GB RAM** = ~3.2 GB per user (good for VS Code, terminals, small builds)
- ✅ **Burstable** = Can handle peak loads with CPU credits
- ✅ **Cost-effective** = Only ¥1,780/month for 160 hours
- ✅ **Proven** = Works well for 5-7 concurrent developers

---

## 💡 Resource Allocation Per User

### With Standard_B4ms (4 cores, 16 GB)

**For 5 concurrent users:**

| Resource | Total | Per User | Usage |
|----------|-------|----------|-------|
| **vCPUs** | 4 cores | 0.8 cores | Light: 20%, Medium: 50%, Heavy: 80% |
| **Memory** | 16 GB | 3.2 GB | VS Code: 1 GB, Terminal: 0.5 GB, Apps: 1.7 GB |
| **Storage** | 256 GB | 51 GB | Code: 10 GB, Tools: 5 GB, Data: 36 GB |

**Typical Usage Patterns:**

**Light Development (0.2-0.4 cores per user):**
- Code editing
- Git operations
- Terminal commands
- Small scripts

**Medium Development (0.5-0.8 cores per user):**
- Code compilation
- Running dev servers
- Docker containers
- Database queries

**Heavy Development (0.8-1.5 cores per user):**
- Large builds
- Multiple containers
- Heavy testing
- Parallel processing

---

## 🔄 When to Upgrade VM Size

### Signs You Need More Resources:

**CPU Issues:**
- ❌ Slow compilation times
- ❌ Laggy IDE performance
- ❌ CPU credits depleted (B-series)
- ❌ High CPU usage (>80% sustained)

**Memory Issues:**
- ❌ Out of memory errors
- ❌ Swap usage high
- ❌ Applications crashing
- ❌ Slow performance

**User Issues:**
- ❌ More than 7 concurrent users
- ❌ Users complaining about speed
- ❌ Frequent timeouts

### Upgrade Path:

**Current:** Standard_B4ms (4 cores, 16 GB)
↓
**Option 1:** Standard_B8ms (8 cores, 32 GB) - +¥1,740/month
↓
**Option 2:** Standard_D8as_v5 (8 cores, 32 GB) - +¥4,820/month
↓
**Option 3:** Standard_D16as_v5 (16 cores, 64 GB) - +¥11,420/month

---

## 📊 Cost Impact of Different VM Sizes

### For 5 Users, 160 Hours Each (21.9% usage)

| VM Size | vCPUs | RAM | VM Cost | Total Cost | vs Current |
|---------|-------|-----|---------|------------|------------|
| B2ms | 2 | 8 GB | ¥1,100 | ¥23,960 | -¥1,400 ⚠️ Too small |
| **B4ms** ⭐ | **4** | **16 GB** | **¥1,780** | **¥25,360** | **Baseline** |
| B8ms | 8 | 32 GB | ¥3,520 | ¥27,100 | +¥1,740 |
| D4as_v5 | 4 | 16 GB | ¥3,300 | ¥26,880 | +¥1,520 |
| D8as_v5 | 8 | 32 GB | ¥6,600 | ¥30,180 | +¥4,820 |
| D16as_v5 | 16 | 64 GB | ¥13,200 | ¥36,780 | +¥11,420 |

**All options are well under your ¥250,000 budget!**

---

## 🎯 Scaling Scenarios

### Scenario 1: Current Team (5 users)
**VM:** 1× Standard_B4ms
- **Total vCPUs:** 4 cores
- **Total RAM:** 16 GB
- **Cost:** ¥25,360/month
- **Per user:** 0.8 cores, 3.2 GB RAM

### Scenario 2: Growing Team (10 users)
**Option A:** 2× Standard_B4ms
- **Total vCPUs:** 8 cores
- **Total RAM:** 32 GB
- **Cost:** ¥40,720/month
- **Per user:** 0.8 cores, 3.2 GB RAM

**Option B:** 1× Standard_D8as_v5
- **Total vCPUs:** 8 cores
- **Total RAM:** 32 GB
- **Cost:** ¥30,180/month
- **Per user:** 0.8 cores, 3.2 GB RAM
- **💡 Better value** for 10 users

### Scenario 3: Large Team (20 users)
**Option A:** 4× Standard_B4ms
- **Total vCPUs:** 16 cores
- **Total RAM:** 64 GB
- **Cost:** ¥71,440/month
- **Per user:** 0.8 cores, 3.2 GB RAM

**Option B:** 2× Standard_D8as_v5
- **Total vCPUs:** 16 cores
- **Total RAM:** 64 GB
- **Cost:** ¥60,360/month
- **Per user:** 0.8 cores, 3.2 GB RAM
- **💡 Better value** for 20 users

---

## 🔧 How to Change VM Size

### In Terraform:

```hcl
# In terraform.tfvars
dev_vm_size = "Standard_B8ms"  # Change from B4ms to B8ms
```

### Apply Changes:

```bash
terraform apply
```

**Note:** VM will be recreated with new size (brief downtime)

---

## 💡 Performance Tips

### Maximize B4ms Performance:

1. **Monitor CPU Credits:**
   ```bash
   # Check CPU credits in Azure Portal
   VM > Metrics > "CPU Credits Remaining"
   ```

2. **Optimize Workloads:**
   - Schedule heavy builds during off-hours
   - Use Docker efficiently
   - Close unused applications

3. **Distribute Load:**
   - Stagger user login times
   - Use async operations
   - Cache frequently used data

4. **Upgrade When Needed:**
   - If CPU credits consistently low
   - If users report slowness
   - If team grows beyond 7 users

---

## 📊 Summary

### Current Configuration: Standard_B4ms

**Specifications:**
- ✅ **4 vCPU cores**
- ✅ **16 GB RAM**
- ✅ **32 GB OS disk**
- ✅ **Burstable performance**

**Capacity:**
- ✅ **5-7 concurrent users**
- ✅ **~0.8 cores per user**
- ✅ **~3.2 GB RAM per user**

**Cost:**
- ✅ **¥1,780/month** (160 hours)
- ✅ **¥25,360/month** (total with security)
- ✅ **90% under budget**

**Performance:**
- ✅ **Good for development workloads**
- ✅ **Handles code editing, compilation, containers**
- ✅ **Burstable for peak loads**

**Upgrade Options:**
- 💡 **B8ms:** 8 cores, 32 GB (+¥1,740/month)
- 💡 **D8as_v5:** 8 cores, 32 GB, sustained (+¥4,820/month)

---

**Your current VM configuration (4 cores, 16 GB) is optimal for 5 users with 160 hours each!** 🚀
