#!/bin/bash

set -e

echo "🚀 Deploy PRE environment"

terraform init \
  -reconfigure \
  -backend-config="environments/pre/backend.hcl"

terraform validate

terraform plan \
  -var-file="environments/pre/terraform.tfvars" \
  -out=tfplan-pre

terraform apply tfplan-pre

echo "✅ PRE deployed"