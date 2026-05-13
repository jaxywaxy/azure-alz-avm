## CI/CD Status

[![Dev Landing Zone](https://github.com/jaxywaxy/azure-alz-avm/actions/workflows/lz-dev.yml/badge.svg)](https://github.com/jaxywaxy/azure-alz-avm/actions/workflows/lz-dev.yml)
[![Test Landing Zone](https://github.com/jaxywaxy/azure-alz-avm/actions/workflows/lz-test.yml/badge.svg)](https://github.com/jaxywaxy/azure-alz-avm/actions/workflows/lz-test.yml)
[![Prod Landing Zone](https://github.com/jaxywaxy/azure-alz-avm/actions/workflows/lz-prod.yml/badge.svg)](https://github.com/jaxywaxy/azure-alz-avm/actions/workflows/lz-prod.yml)
[![Platform / Prod](https://github.com/jaxywaxy/azure-alz-avm/actions/workflows/platform.yml/badge.svg)](https://github.com/jaxywaxy/azure-alz-avm/actions/workflows/platform.yml)
[![Promotion Pipeline](https://github.com/jaxywaxy/azure-alz-avm/actions/workflows/promotion.yml/badge.svg)](https://github.com/jaxywaxy/azure-alz-avm/actions/workflows/promotion.yml)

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

   ┌──────────────────────────────────────────────────────────────────────────────┐
│                          Azure ALZ + AVM CI/CD Pipeline                      │
└──────────────────────────────────────────────────────────────────────────────┘

                          ┌──────────────┐
                          │   Developer  │
                          └──────┬───────┘
                                 │
                                 ▼
                         ┌──────────────┐
                         │   dev branch │
                         └──────┬───────┘
                                 │  Push
                                 ▼
                    ┌────────────────────────────┐
                    │ GitHub Action: lz-dev.yml   │
                    │ - OIDC login (dev)          │
                    │ - Deploy Dev Stack          │
                    └───────────┬────────────────┘
                                │  Success
                                ▼
                    ┌────────────────────────────┐
                    │ promotion.yml               │
                    │ Promote dev → test          │
                    └───────────┬────────────────┘
                                │  Merge to test
                                ▼
                         ┌──────────────┐
                         │  test branch │
                         └──────┬───────┘
                                 │  Push
                                 ▼
                    ┌────────────────────────────┐
                    │ GitHub Action: lz-test.yml  │
                    │ - OIDC login (test)         │
                    │ - Deploy Test Stack         │
                    └───────────┬────────────────┘
                                │  Success
                                ▼
                    ┌────────────────────────────┐
                    │ promotion.yml               │
                    │ Promote test → main         │
                    └───────────┬────────────────┘
                                │  Merge to main
                                ▼
                         ┌──────────────┐
                         │  main branch │
                         └──────┬───────┘
                                 │  Push
                                 ▼
                    ┌────────────────────────────┐
                    │ GitHub Action: platform.yml │
                    │ - OIDC login (prod)         │
                    │ - Deploy Platform Stack     │
                    │ - Deploy Prod LZ Stack      │
                    └────────────────────────────┘


