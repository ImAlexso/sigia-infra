#!/usr/bin/env bash
set -e

terraform init -backend-config="env/dev/backend.hcl" -reconfigure
terraform plan -var-file="env/dev/dev.tfvars"
terraform apply -var-file="env/dev/dev.tfvars"