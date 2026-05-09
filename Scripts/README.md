# Azure Landing Zone (ALZ) Bootstrap

This repository uses **Azure Deployment Stacks** and **GitHub Actions** to deploy:

- The **Platform** (management groups, policies, RBAC, logging)
- The **Landing Zones** (dev, test, prod)

Before the CI/CD pipeline can run automatically, the Azure environment must be **bootstrapped once**.  
Bootstrap ensures:

- The platform foundation exists  
- Deployment Stacks are created  
- Management groups are in place  
- Policies and RBAC are assigned  
- Landing zones exist and can be updated by GitHub Actions  

After bootstrap, the automated pipeline takes over.

---

## 📦 Bootstrap Components

### `bootstrap.sh`
A CI/CD‑safe script that:

- Validates all Bicep files  
- Runs ARM `what-if` previews  
- Deploys Platform → Prod → Test → Dev  
- Logs all output to timestamped folders  

### `.github/workflows/bootstrap.yml`
A GitHub Actions workflow that:

- Runs the bootstrap script  
- Uses OIDC authentication  
- Uploads logs as artifacts  

### `preflight.sh`
A validation script that checks:

- Azure CLI version  
- Bicep installation  
- OIDC federated credentials  
- Management group structure  
- Subscription placement  
- Required resource providers  
- Permissions  

---

## 🚀 When to Run Bootstrap

Run bootstrap **once** when:

- Setting up a new Azure environment  
- Rebuilding ALZ from scratch  
- Migrating to Deployment Stacks  
- Recreating management groups  

Do **not** run bootstrap on every deployment — only the first time.

---

## 🔐 Required Azure Setup

Before running bootstrap:

1. Create an **App Registration** for bootstrap  
2. Add a **federated credential** with subject:  
repo:<org>/<repo>:environment:bootstrap
3. Assign the app these roles at the subscription root:
- Owner  
- User Access Administrator  

4. Add secrets to GitHub:
AZURE_CLIENT_ID_BOOTSTRAP
AZURE_TENANT_ID
AZURE_SUBSCRIPTION_ID


---

## ▶️ Running Bootstrap

### Option A — Run via GitHub Actions  
Go to:
Actions → ALZ Bootstrap → Run workflow


### Option B — Run locally  
Ensure you have:

- Azure CLI  
- Bicep CLI  
- Logged in with `az login`  

Then run:

```bash
chmod +x bootstrap.sh
./bootstrap.sh

Logs are stored in bootstrap-logs-YYYYMMDD-HHMMSS/ and uploaded as Github artifacts 


