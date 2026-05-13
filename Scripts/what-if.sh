#!/usr/bin/env bash
set -e

# -----------------------------------------
# Azure ALZ + Landing Zone CI/CD Bootstrap
# Correct WHAT-IF + Logging + Bicep Validation
# -----------------------------------------

SUBSCRIPTION_ID="<YOUR-SUBSCRIPTION-ID>"
LOCATION="australiaeast"

TIMESTAMP=$(date +"%Y%m%d-%H%M%S")
LOG_DIR="bootstrap-logs-$TIMESTAMP"

mkdir -p "$LOG_DIR"

echo "🔐 Logging into Azure..."
az login --use-device-code > "$LOG_DIR/login.log" 2>&1

echo "📌 Setting subscription..."
az account set --subscription "$SUBSCRIPTION_ID"

# -----------------------------------------
# Function: Validate Bicep
# -----------------------------------------
validate_bicep() {
  local file=$1
  local name
  name=$(basename "$file")

  echo "🔎 Validating Bicep: $file"
  az bicep build --file "$file" \
    > "$LOG_DIR/validate-$name.log" 2>&1
}

# -----------------------------------------
# Function: Run WHAT-IF (ARM Deployment)
# -----------------------------------------
run_whatif() {
  local name=$1
  local template=$2
  local params=$3

  echo ""
  echo "========================================"
  echo "🔮 WHAT-IF (ARM Deployment): $name"
  echo "========================================"

  if [ -z "$params" ]; then
    az deployment sub what-if \
      --location "$LOCATION" \
      --template-file "$template" \
      > "$LOG_DIR/whatif-$name.log" 2>&1
  else
    az deployment sub what-if \
      --location "$LOCATION" \
      --template-file "$template" \
      --parameters @"$params" \
      > "$LOG_DIR/whatif-$name.log" 2>&1
  fi
}

# -----------------------------------------
# Function: Deploy Stack
# -----------------------------------------
deploy_stack() {
  local name=$1
  local template=$2
  local params=$3

  echo "🚀 Deploying Deployment Stack: $name"

  if [ -z "$params" ]; then
    az stack sub create \
      --name "$name" \
      --location "$LOCATION" \
      --template-file "$template" \
      --deny-settings-mode none \
      --action-on-unmanage deleteResources \
      > "$LOG_DIR/deploy-$name.log" 2>&1
  else
    az stack sub create \
      --name "$name" \
      --location "$LOCATION" \
      --template-file "$template" \
      --parameters @"$params" \
      --deny-settings-mode none \
      --action-on-unmanage deleteResources \
      > "$LOG_DIR/deploy-$name.log" 2>&1
  fi
}

# -----------------------------------------
# Validate all Bicep files
# -----------------------------------------
validate_bicep infra/platform/main.bicep
validate_bicep infra/landingzones/prod.bicep
validate_bicep infra/landingzones/test.bicep
validate_bicep infra/landingzones/dev.bicep

# -----------------------------------------
# 1. Platform Stack
# -----------------------------------------
run_whatif "platform-stack" \
  "infra/platform/main.bicep"

deploy_stack "platform-stack" \
  "infra/platform/main.bicep"

# -----------------------------------------
# 2. Prod Landing Zone
# -----------------------------------------
run_whatif "lz-prod-stack" \
  "infra/landingzones/prod.bicep" \
  "infra/landingzones/prod.parameters.json"

deploy_stack "lz-prod-stack" \
  "infra/landingzones/prod.bicep" \
  "infra/landingzones/prod.parameters.json"

# -----------------------------------------
# 3. Test Landing Zone
# -----------------------------------------
run_whatif "lz-test-stack" \
  "infra/landingzones/test.bicep" \
  "infra/landingzones/test.parameters.json"

deploy_stack "lz-test-stack" \
  "infra/landingzones/test.bicep" \
  "infra/landingzones/test.parameters.json"

# -----------------------------------------
# 4. Dev Landing Zone
# -----------------------------------------
run_whatif "lz-dev-stack" \
  "infra/landingzones/dev.bicep" \
  "infra/landingzones/dev.parameters.json"

deploy_stack "lz-dev-stack" \
  "infra/landingzones/dev.bicep" \
  "infra/landingzones/dev.parameters.json"

echo ""
echo "🎉 Bootstrap complete!"
echo "📁 Logs saved to: $LOG_DIR"
echo "Your CI/CD pipeline is now ready to take over."
