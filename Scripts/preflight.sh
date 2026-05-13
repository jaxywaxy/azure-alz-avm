#!/usr/bin/env bash
set -e

echo "🔍 Running ALZ Pre‑Flight Validation..."

# -------------------------------
# Check Azure CLI
# -------------------------------
echo "📌 Checking Azure CLI..."
az version > /dev/null || { echo "❌ Azure CLI not installed"; exit 1; }

# -------------------------------
# Check Bicep
# -------------------------------
echo "📌 Checking Bicep installation..."
az bicep version > /dev/null || { echo "❌ Bicep not installed"; exit 1; }

# -------------------------------
# Check login
# -------------------------------
echo "🔐 Checking Azure login..."
az account show > /dev/null || { echo "❌ Not logged into Azure"; exit 1; }

SUB=$(az account show --query id -o tsv)
echo "✔ Logged into subscription: $SUB"

# -------------------------------
# Check required resource providers
# -------------------------------
echo "📌 Checking resource providers..."
REQUIRED_RPS=(
  "Microsoft.Management"
  "Microsoft.Authorization"
  "Microsoft.Resources"
  "Microsoft.PolicyInsights"
)

for rp in "${REQUIRED_RPS[@]}"; do
  state=$(az provider show -n "$rp" --query registrationState -o tsv)
  if [[ "$state" != "Registered" ]]; then
    echo "⚠️  Registering $rp..."
    az provider register -n "$rp" --wait
  else
    echo "✔ $rp registered"
  fi
done

# -------------------------------
# Check Management Group structure
# -------------------------------
echo "📌 Checking Management Groups..."

MG_ROOT=$(az account management-group list --query "[?name=='alz-root']" -o tsv || true)

if [[ -z "$MG_ROOT" ]]; then
  echo "⚠️ Management group 'alz-root' not found (expected for fresh bootstrap)"
else
  echo "✔ Found management group: alz-root"
fi

# -------------------------------
# Check OIDC federated credential
# -------------------------------
echo "📌 Checking OIDC federated credential..."

APP_ID="${AZURE_CLIENT_ID_BOOTSTRAP:-}"

if [[ -z "$APP_ID" ]]; then
  echo "❌ AZURE_CLIENT_ID_BOOTSTRAP not set"
  exit 1
fi

FED=$(az ad app federated-credential list --id "$APP_ID" --query "[?subject=='repo:${GITHUB_REPOSITORY}:environment:bootstrap']" -o tsv || true)

if [[ -z "$FED" ]]; then
  echo "❌ Missing federated credential for bootstrap"
  exit 1
else
  echo "✔ Federated credential found"
fi

# -------------------------------
# Check permissions
# -------------------------------
echo "📌 Checking permissions..."

ROLES=$(az role assignment list --assignee "$APP_ID" --query "[].roleDefinitionName" -o tsv)

if [[ "$ROLES" == *"Owner"* ]] && [[ "$ROLES" == *"User Access Administrator"* ]]; then
  echo "✔ Required roles assigned"
else
  echo "❌ Missing required roles: Owner + User Access Administrator"
  exit 1
fi

echo ""
echo "🎉 Pre‑flight validation complete — environment is ready for bootstrap."
