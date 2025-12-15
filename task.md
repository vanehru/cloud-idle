You’re asking exactly the right question: “Cloud9‑like, but actually production‑grade, in Azure.” Let’s design this as if you’re going to roll it out for a team and be able to defend every decision in a review.

---

### High-level architecture (overview)

| Layer | Choice | Purpose |
|------|--------|---------|
| Identity & access | Entra ID + PIM + AAD groups | Central auth, JIT elevation |
| Entry point | VS Code Tunnel / SSH over Azure Bastion | Dev UX, zero direct exposure |
| Compute | Azure VMs (VMSS optional) in private subnets | Per-user or shared dev hosts |
| Storage | Azure Files / Azure NetApp Files for home dirs | Persistent dev data, profiles |
| Networking | Hub-spoke vNets, Private DNS, no public IPs | Segregation from prod, zero ingress |
| Security | Defender for Cloud, Just-In-Time, Policy | Baseline enforcement & monitoring |
| Automation | Bicep/ Terraform + Ansible | Idempotent infra + golden images |

I’ll walk this top‑down.

---

## 1. Identity, access, and tenancy model

**Goal:** Strong boundaries + least privilege + traceability.

- **Identity provider:**
  - **Entra ID** as the single authority.
- **Access model:**
  - **Entra security groups** like:
    - `sg-dev-environment-users`
    - `sg-dev-environment-admins`
  - Tie these groups to:
    - VM local Linux users (via cloud-init/Ansible)
    - Azure role assignments (e.g., `Virtual Machine User Login`, `Virtual Machine Administrator Login`).
- **Privileged access:**
  - Use **PIM** for:
    - `Virtual Machine Administrator Login` role
    - Any role with “write” on dev resource group.
  - Enforce JIT elevation (e.g., 1–4 hrs).

**Direct answer:** All access to dev VMs is via Entra identities; no local shared accounts, no passwords, only SSH keys or Entra login.

---

## 2. Network and security boundaries

**Goal:** Zero ingress from the internet, clean separation from prod.

- **Topology:**
  - **Hub–spoke model**:
    - **Hub vNet**:
      - Shared services (firewall, Bastion, DNS, monitoring).
    - **Dev Spoke vNet**:
      - Subnet: `sn-dev-compute`
      - Optionally: `sn-dev-storage` for private endpoints.
  - Peer Dev Spoke to Hub vNet only (not directly to prod).
- **Inbound connectivity options (pick one or combine):**

  1. **Azure Bastion + SSH**
     - No public IP on VMs.
     - Users connect via portal or native client to SSH.
  2. **VS Code Tunnel (preferred for UX)**
     - VM initiates outbound connection to VS Code service.
     - Developer runs VS Code desktop and connects via “tunnel.”
     - Still, keep a Bastion/SSM-style break-glass path.

- **Private endpoints:**
  - **Azure Files** / **Key Vault** / container registry all via private endpoints inside Dev Spoke.
- **Network controls:**
  - NSGs attached to subnets:
    - Only allow outbound as needed (package repos, git, Azure).
    - Deny lateral movement to production vNets by default.

---

## 3. Compute design (per-user vs shared)

### 3.1 Options

**Option A – Per-user dev VM (strong isolation, higher cost)**  
- 1 VM per dev (`dev-{username}`) in dev subnet.
- Best for:
  - Heavy workloads
  - Custom toolchains
  - Experimentation without affecting others.

**Option B – Pooled dev VM / small cluster (cheaper, more management)**
- e.g., 2–3 beefy VMs as shared dev servers.
- Use **Linux users + groups** for separation.
- You might rely more on filesystem isolation and SELinux.

Given your style and Cloud9 replacement intent, I’d lean to:

- **Small team (≤7)**: start with **one powerful shared VM**, later evolve to **per-user** if needed.

### 3.2 VM specs and OS

- **OS:**  
  - **Ubuntu LTS** or **RHEL** depending on your enterprise preference.
  - Given your SELinux background, RHEL/Alma/Rocky is very natural.
- **Size example (for 7 devs, mixed workloads):**
  - `Standard D8as v5` (8 vCPU, 32 GB RAM) as starter.
  - If heavier builds: `D16as v5`.

- **Hardening:**
  - Disable password auth, use **SSH keys only**, optionally Entra SSH.
  - CIS baseline via Ansible.
  - SELinux enforcing (if RHEL-family).
  - Log shipping to **Log Analytics / Sentinel**.

---

## 4. Developer experience layer (Cloud9 replacement)

This is the heart of “Cloud9 but better.”

### 4.1 Core pattern

**On each dev VM or cluster node:**

- **VS Code Server / Tunnel**
  - Installed as a systemd service under each user or a shared system account.
  - Users connect from local VS Code to the remote environment.
- Optional: **Web-based editor**
  - You can install **code-server**, Coder, or similar if you want browser access.
  - Front behind:
    - Internal load balancer
    - Application Gateway + WAF
    - Auth via Entra Application (OIDC).

### 4.2 Workspace layout

- **Home directories on network storage**:
  - `/home/{user}` mounted from **Azure Files** (Premium) or **Azure NetApp Files**.
- **Project roots**:
  - `/srv/repos/{team}/{project}` for shared repos on NFS/AFS.
- **Tooling:**
  - Git, Docker/Podman (if needed), Azure CLI, kubectl, terraform, ansible preinstalled.
- **Versions:**
  - Use `asdf` or similar to standardize language runtimes.

### 4.3 User onboarding flow

1. Add user to `sg-dev-environment-users`.
2. Terraform / Ansible detects group membership and:
   - Creates Linux user
   - Sets SSH key from Entra or provided key
   - Mounts home from Azure Files
   - Adds them to relevant unix groups (docker, etc.)
3. User opens VS Code:
   - Clicks “Remote – Tunnels” and chooses the dev box.
   - Or uses SSH target via Bastion.

Result: Cloud9-like environment with **state tied to Azure storage and identity**.

---

## 5. Storage, backup, and data protection

**Goal:** Persistent, reliable dev data with backups and DR.

- **Home directories:**
  - **Azure Files Premium**:
    - Backed by ZRS if you want regional resiliency.
    - Mounted on VMs via SMB (Kerberos with Entra ID or storage key).
- **Shared project data:**
  - Could be another Azure Files share or ANF volume.
- **Backups:**
  - Use **Azure Backup** for:
    - VM snapshots (for full OS)
    - File share backups (for home dirs).
  - Define policy:
    - Daily backups, 30–60 day retention.
- **Encryption:**
  - Encryption at rest via platform key by default.
  - For stricter needs: customer-managed keys in Key Vault.

---

## 6. Automation and lifecycle

You’ll want this to be **infra as code + configuration as code**, no snowflakes.

- **Infrastructure provisioning:**
  - **Terraform** or **Bicep** to create:
    - Resource group: `rg-dev-environment`
    - vNets, subnets, NSGs, private endpoints
    - Storage accounts, file shares
    - VMs / VMSS, Managed Identities
    - Azure Bastion (in hub).
- **Configuration management:**
  - **Ansible** roles for:
    - Base OS hardening
    - User management (from Entra groups if you pull via Graph)
    - Package installation
    - VS Code Tunnel / server setup
    - Mounting Azure Files.
- **Golden images:**
  - Optional: Use **Azure Image Builder** or Packer to bake:
    - Preinstalled toolchain
    - Baseline hardening
  - Then your Terraform just instantiates from that image.

- **Scaling & lifecycle:**
  - Non-prod dev can be stopped at night via:
    - Automation Runbooks or Functions
    - Or use auto-shutdown in VM settings.
  - Cost tags:
    - `env=dev`, `service=cloud9-replacement`, `owner=infra`.

---

## 7. Security, monitoring, and compliance

- **Security monitoring:**
  - Enable **Defender for Cloud** for servers.
  - Forward logs to **Log Analytics** and optionally **Sentinel**.
  - Audit:
    - SSH logins
    - Sudo activities
    - Package changes.
- **Policy enforcement:**
  - **Azure Policy** assignments:
    - Disallow public IPs in dev RG.
    - Require tags.
    - Enforce Defender configuration.
- **Secrets and credentials:**
  - All secret material goes into **Key Vault**.
  - Devs access via:
    - Managed Identity
    - CLI and SDKs.
  - No long-lived PATs on disk if possible.

---

## 8. Concrete minimal design you can roll out

For a 7-person team, here’s a crisp, realistic baseline:

- **Networking:**
  - `vnet-hub` with Bastion, firewall, DNS.
  - `vnet-dev` with `sn-dev-compute`, `sn-dev-private-endpoints`.
- **Compute:**
  - `vm-dev-01`:
    - `Standard D8as v5`, RHEL or Ubuntu.
    - No public IP.
- **Access:**
  - Entra group `sg-dev-environment-users` → VM User Login role on RG.
  - Bastion for SSH fallback.
  - VS Code Tunnel installed on `vm-dev-01`.
- **Storage:**
  - `stdevfiles01` with `share-homes`.
  - Mounted at `/home/{user}` via Ansible.
- **Automation:**
  - Terraform for infra.
  - Ansible for config + user management.

This gives your team a **Cloud9-class experience** that is:

- More secure (no public IDE endpoint).
- More flexible (full Linux box + SELinux).
- Easier to standardize (Ansible roles, Terraform modules).
- Enterprise‑defensible (Entra + Defender + Policy).

---

If you’d like, next step I can:

- Sketch a **Terraform module layout** for `network`, `compute`, `storage`, `identity`.
- Or draft **Ansible role structure** for `dev_base`, `dev_users`, `dev_vscode_tunnel`, tuned to how you like to organize roles.
