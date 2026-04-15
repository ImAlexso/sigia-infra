#!/bin/bash

set -e

echo "🚀 Deploy PRO environment"

terraform init \
  -reconfigure \
  -backend-config="environments/pro/backend.hcl"

terraform validate

terraform plan \
  -var-file="environments/pro/terraform.tfvars" \
  -out=tfplan-pro

terraform apply tfplan-pro

echo "✅ PRO deployed"