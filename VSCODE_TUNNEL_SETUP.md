# VS Code Tunnel Setup Guide - GitHub Authentication

## 🌐 Browser-Based Access Without SSH

This guide shows how to set up VS Code tunnels with GitHub authentication for browser-based access.

## 📋 Prerequisites

- Azure VM deployed (via Terraform)
- GitHub account for each team member
- One-time SSH access for initial setup (can be done via Azure Portal Serial Console)

## 🚀 Initial Setup (One-Time)

### Step 1: Access VM for Setup

Since SSH is disabled on company PCs, use **Azure Portal Serial Console** for initial setup:

1. Go to [Azure Portal](https://portal.azure.com)
2. Navigate to **Virtual Machines**
3. Select your VM (e.g., `cloudide-vm1-dev`)
4. In left menu, click **Help** → **Serial Console**
5. Login with VM credentials

### Step 2: Install VS Code CLI

In the Serial Console, run:

```bash
# Download VS Code CLI
curl -Lk 'https://code.visualstudio.com/sha/download?build=stable&os=cli-alpine-x64' --output vscode_cli.tar.gz

# Extract
tar -xzf vscode_cli.tar.gz

# Move to system path
sudo mv code /usr/local/bin/

# Verify installation
code --version

# Clean up
rm vscode_cli.tar.gz
```

### Step 3: Start VS Code Tunnel

```bash
# Start tunnel service
code tunnel

# You'll see output like:
# *
# * Visual Studio Code Server
# *
# * By using the software, you agree to
# * the Visual Studio Code Server License Terms (https://aka.ms/vscode-server-license)
# *
# * To grant access to the server, please log into https://github.com/login/device
# * and use code: XXXX-XXXX
```

### Step 4: Authenticate with GitHub

1. **On your company PC browser**, go to: https://github.com/login/device
2. Enter the code shown in the terminal (e.g., `XXXX-XXXX`)
3. Click **Continue**
4. **Authorize** VS Code to access your GitHub account
5. Back in the terminal, you'll see: `Tunnel successfully created!`

### Step 5: Name Your Tunnel

```bash
# The CLI will ask for a tunnel name
# Enter something like: dev-team-vm1

# Output will show:
# Open this link in your browser: https://vscode.dev/tunnel/dev-team-vm1
```

### Step 6: Make Tunnel Persistent (Run as Service)

```bash
# Install as systemd service
code tunnel service install

# Start the service
sudo systemctl start code-tunnel

# Enable on boot
sudo systemctl enable code-tunnel

# Check status
sudo systemctl status code-tunnel
```

## 👥 Team Member Access (Daily Use)

### For Each Team Member:

#### Step 1: Get GitHub Access

Each team member needs:
- A GitHub account
- To be added to your organization (if using GitHub org)

#### Step 2: Access from Browser

1. Go to: **https://vscode.dev**
2. Click the **Remote Explorer** icon (left sidebar)
3. Click **Sign in to sync tunnels**
4. Sign in with **GitHub account**
5. You'll see the tunnel: `dev-team-vm1`
6. Click on it to connect
7. Full VS Code IDE opens in browser!

#### Alternative Direct Link:

Share this link with team: `https://vscode.dev/tunnel/dev-team-vm1`

## 🔒 Access Control via GitHub

### Option 1: GitHub Organization (Recommended)

**Setup:**
1. Create a GitHub Organization
2. Add all team members to the organization
3. When setting up tunnel, use organization account

**Benefits:**
- Centralized access control
- Easy to add/remove members
- Audit trail of access

**Cost:** Free for public repos, $4/user/month for private

### Option 2: GitHub Team

**Setup:**
1. Create a GitHub Team in your organization
2. Add team members to the team
3. Grant team access to tunnel

**Benefits:**
- Fine-grained access control
- Multiple teams possible
- Role-based access

### Option 3: Individual GitHub Accounts

**Setup:**
- Each user authenticates with their own GitHub account
- Tunnel creator can see who's connected

**Benefits:**
- Free
- Simple setup
- No organization needed

**Limitations:**
- Less centralized control
- Manual user management

## 🔐 Security Best Practices

### 1. GitHub Authentication

```bash
# When starting tunnel, you can specify allowed users
code tunnel --accept-server-license-terms --name dev-team-vm1
```

### 2. Monitor Connected Users

```bash
# Check who's connected
sudo journalctl -u code-tunnel -f

# View tunnel status
code tunnel status
```

### 3. Revoke Access

**To remove a user:**
1. Go to GitHub Settings
2. Applications → Authorized OAuth Apps
3. Find "Visual Studio Code"
4. Click "Revoke"

**To restart tunnel:**
```bash
sudo systemctl restart code-tunnel
```

### 4. Rotate Tunnel

```bash
# Stop current tunnel
sudo systemctl stop code-tunnel

# Unregister tunnel
code tunnel unregister

# Create new tunnel with new name
code tunnel --name dev-team-vm2

# Reinstall service
code tunnel service install
sudo systemctl start code-tunnel
```

## 📊 Access Control Matrix

| Method | Cost | Setup | Control | Best For |
|--------|------|-------|---------|----------|
| **GitHub Org** | $4/user/month | Medium | High | Companies |
| **GitHub Team** | $4/user/month | Medium | High | Departments |
| **Individual** | Free | Easy | Medium | Small teams |

## 🎯 Recommended Setup for Your Team (5 Members)

### Option A: Free (Individual Accounts)

**Cost:** ¥0/month
**Setup:**
1. Each member creates free GitHub account
2. Share tunnel link: `https://vscode.dev/tunnel/dev-team-vm1`
3. Each member authenticates with their GitHub

**Access Control:**
- Manual monitoring
- Trust-based

### Option B: GitHub Organization

**Cost:** ¥3,000/month ($20/month for 5 users)
**Total Infrastructure Cost:** ¥10,360 + ¥3,000 = **¥13,360/month**

**Setup:**
1. Create GitHub Organization
2. Add 5 members
3. Set up tunnel with org account
4. Members access via org authentication

**Access Control:**
- Centralized user management
- Easy to add/remove users
- Audit logs
- SSO possible

## 🚀 Quick Start Commands

### Initial Setup (One-Time)
```bash
# Install VS Code CLI
curl -Lk 'https://code.visualstudio.com/sha/download?build=stable&os=cli-alpine-x64' -o vscode_cli.tar.gz
tar -xzf vscode_cli.tar.gz
sudo mv code /usr/local/bin/

# Start tunnel
code tunnel

# Follow GitHub authentication prompts

# Install as service
code tunnel service install
sudo systemctl enable --now code-tunnel
```

### Daily Use (Team Members)
```
1. Go to: https://vscode.dev
2. Sign in with GitHub
3. Select tunnel: dev-team-vm1
4. Start coding!
```

## 🔧 Troubleshooting

### Issue: Can't see tunnel in vscode.dev

**Solution:**
1. Ensure you're signed in with correct GitHub account
2. Check tunnel is running: `sudo systemctl status code-tunnel`
3. Restart tunnel: `sudo systemctl restart code-tunnel`

### Issue: Authentication fails

**Solution:**
1. Go to https://github.com/settings/applications
2. Revoke VS Code access
3. Try authenticating again

### Issue: Tunnel disconnects

**Solution:**
1. Check VM is running in Azure Portal
2. Restart service: `sudo systemctl restart code-tunnel`
3. Check logs: `sudo journalctl -u code-tunnel -n 50`

### Issue: Multiple users can't connect

**Solution:**
- VS Code tunnels support multiple concurrent users
- Check VM has enough resources (CPU/RAM)
- Consider upgrading VM size if slow

## 📱 Access from Different Devices

### Desktop Browser
- Go to https://vscode.dev
- Full IDE experience

### Tablet/iPad
- Go to https://vscode.dev
- Touch-optimized interface

### Mobile Phone
- Go to https://vscode.dev
- Limited but functional

### VS Code Desktop App
1. Install VS Code on local machine
2. Install "Remote - Tunnels" extension
3. Sign in with GitHub
4. Connect to tunnel
5. Better performance than browser

## 💰 Total Cost Comparison

| Solution | Infrastructure | GitHub | Total/Month |
|----------|---------------|--------|-------------|
| **VS Code Tunnel (Free)** | ¥10,360 | ¥0 | **¥10,360** |
| **VS Code Tunnel (Org)** | ¥10,360 | ¥3,000 | **¥13,360** |
| **Azure Bastion** | ¥31,360 | ¥0 | **¥31,360** |

## ✅ What You Get

✅ **Full VS Code IDE in browser**
- IntelliSense, debugging, extensions
- Git integration
- Terminal access
- File explorer

✅ **No SSH needed**
- Works from any browser
- No client software required
- Bypasses company firewall restrictions

✅ **GitHub Authentication**
- Secure access control
- Audit trail
- Easy user management

✅ **Multi-user support**
- All 5 members can connect simultaneously
- Separate workspaces
- Shared VM resources

✅ **Works everywhere**
- Company PC (browser only)
- Home computer
- Tablet/mobile
- Any device with browser

## 📝 Post-Deployment Checklist

- [ ] VS Code CLI installed on VM
- [ ] Tunnel created and named
- [ ] Service installed and running
- [ ] Tested access from vscode.dev
- [ ] All team members have GitHub accounts
- [ ] Team members can connect successfully
- [ ] Documented tunnel name and access URL
- [ ] Set up monitoring/alerts

## 🆘 Support

### Common Questions

**Q: Do we need to pay for GitHub?**
A: No, free GitHub accounts work fine. Organization is optional for better control.

**Q: Can multiple people use the same tunnel?**
A: Yes! VS Code tunnels support multiple concurrent users.

**Q: What if the VM stops?**
A: Tunnel will reconnect automatically when VM starts. Service is configured to auto-start.

**Q: Is this secure?**
A: Yes! All traffic is encrypted, authenticated via GitHub, and no public ports are exposed.

**Q: Can we use this for production?**
A: This is designed for development. For production, consider Azure Bastion or VPN.

---

**Setup Time:** 15 minutes (one-time)
**Monthly Cost:** ¥10,360 (infrastructure) + ¥0-3,000 (GitHub)
**Access Method:** Browser-based (https://vscode.dev)
**Authentication:** GitHub
**Concurrent Users:** Unlimited
