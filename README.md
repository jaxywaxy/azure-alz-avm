# Azure ELZ Hub-and-Spoke with AVM + Deployment Stacks

This repo implements a single-subscription Enterprise Landing Zone with:

- Hub-and-spoke networking (hub in `rg-connectivity`, spokes per env)
- Management groups (`mg-platform`, `mg-landingzones`)
- Policy assignment (enforce `env` tag)
- Platform resource groups:
  - `rg-identity`, `rg-connectivity`, `rg-management`, `rg-security`
- Landing zones:
  - `rg-app-dev`, `rg-app-test`, `rg-app-prod`
- AVM resource modules (only published ones):
  - `storage-account`, `virtual-network`, `virtual-network-peering`
- GitHub Actions using OIDC
- Azure Deployment Stacks for lifecycle

## Deploy

1. Create stack RG:

   ```bash
   az group create -n rg-stacks -l australiaeast
