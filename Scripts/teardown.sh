
---

# 🧹 **teardown.sh — Safe Teardown of All Deployment Stacks**

This script:

- Removes Deployment Stacks in the correct order  
- Does **not** delete resources unless you uncomment the destructive flags  
- Validates that stacks exist before removing them  
- Logs all actions  

```bash
#!/usr/bin/env bash
set -e

# teardown.sh — Safe Teardown of All Deployment Stacks
#
# This script:
# - Removes Deployment Stacks in the correct order
# - Does not delete resources unless you uncomment the destructive flags
# - Validates that stacks exist before removing them
# - Logs all actions

echo "🧹 Starting ALZ Teardown (Safe Mode)..."

LOCATION="australiaeast"
TIMESTAMP=$(date +"%Y%m%d-%H%M%S")
LOG_DIR="teardown-logs-$TIMESTAMP"

mkdir -p "$LOG_DIR"

remove_stack() {
  local name=$1

  echo "🔎 Checking stack: $name"
  EXISTS=$(az stack sub show --name "$name" --query name -o tsv 2>/dev/null || true)

  if [[ -z "$EXISTS" ]]; then
    echo "⚠️ Stack '$name' does not exist, skipping."
    return
  fi

  echo "🗑️ Removing stack: $name"
  az stack sub delete \
    --name "$name" \
    --yes \
    > "$LOG_DIR/delete-$name.log" 2>&1

  echo "✔ Removed: $name"
}

echo "----------------------------------------"
echo "Removing Landing Zone Stacks"
echo "----------------------------------------"

remove_stack "lz-dev-stack"
remove_stack "lz-test-stack"
remove_stack "lz-prod-stack"

echo "----------------------------------------"
echo "Removing Platform Stack"
echo "----------------------------------------"

remove_stack "platform-stack"

echo ""
echo "🎉 Teardown complete (safe mode)."
echo "📁 Logs saved to: $LOG_DIR"

echo ""
echo "⚠️ NOTE: Resources were NOT deleted."
echo "To delete resources, add:"
echo "  --action-on-unmanage deleteResources"
echo "to the delete command (use with extreme caution)."
