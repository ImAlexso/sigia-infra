#!/bin/bash

set -e

echo "🚀 Deploy DEV environment"

terraform init \
  -reconfigure \
  -backend-config="environments/dev/backend.hcl"

terraform validate

terraform plan \
  -var-file="environments/dev/terraform.tfvars" \
  -out=tfplan-dev

terraform apply tfplan-dev

echo "✅ DEV deployed"