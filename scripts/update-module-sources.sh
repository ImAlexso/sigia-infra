#!/usr/bin/env bash
set -euo pipefail

OLD_URL="https://github.com/ImAlexso/terraform-modules.git"
NEW_URL="https://dev.azure.com/sigia-tfg/SIGIA/_git/sigia-modules"

echo "Replacing Terraform module sources..."
echo "OLD: $OLD_URL"
echo "NEW: $NEW_URL"
echo

MATCHES=$(git grep -l "$OLD_URL" -- '*.tf' '*.tfvars' '*.md' || true)

if [ -z "$MATCHES" ]; then
  echo "No matches found."
  exit 0
fi

echo "Files to update:"
echo "$MATCHES"
echo

echo "$MATCHES" | xargs sed -i "s|$OLD_URL|$NEW_URL|g"

echo "Done. Showing diff:"
git diff -- $MATCHES