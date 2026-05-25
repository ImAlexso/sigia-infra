# Terraform CI/CD Pipeline — Project sigia

This document describes the Terraform pipeline used to validate, plan, and deploy infrastructure in Azure using Azure DevOps.

The pipeline is designed to be **environment-aware**, **safe by default**, and **fully reproducible**, following best practices for Infrastructure as Code (IaC).

---

## Overview

The pipeline automates the full lifecycle of Terraform execution:

1. Resolve execution context (environment)
2. Validate Terraform configuration
3. Generate and analyze Terraform plan
4. Provide feedback in Pull Requests
5. Block unsafe changes
6. Apply changes only after merge and approval

---

## Pipeline Stages

### 1. Resolve Context

This stage determines the execution environment based on the branch.

| Branch  | Environment | Azure DevOps Environment |
| ------- | ----------- | ------------------------ |
| develop | dev         | sigia-dev                 |
| pre     | pre         | sigia-pre                 |
| main    | pro         | sigia-pro                 |

#### Key Behavior

- In Pull Requests → uses **target branch**
- In normal runs → uses **source branch**

#### Why this matters

Ensures that:

- PR validation runs against the **destination environment**
- Deployments happen in the correct environment automatically

---

### 2. Validate & Plan

This is the core stage of the pipeline.

#### Steps

- Install Terraform
- Run `terraform init` with environment-specific backend
- Run `terraform fmt -check`
- Run `terraform validate`
- Run `terraform plan`
- Generate:
  - Binary plan (`tfplan`)
  - JSON plan (`tfplan.json`)
  - Human-readable plan (`tfplan.txt`)

---

### Plan Analysis (Important Feature)

The pipeline parses the JSON plan using `jq` to detect:

- **Destroy operations**
- **Replace operations** (delete + create)

```bash
DESTROY_COUNT
REPLACE_COUNT
```

#### Why this matters

- Prevents accidental deletion of resources
- Detects risky infrastructure changes early
- Adds an automated safety layer before apply

---

### Artifacts Generated

The pipeline publishes:

- `tfplan` → used later in apply (immutable plan)
- `tfplan.txt` → human-readable plan
- `plan-summary.txt` → short summary (used in PR comments)

---

### PR Integration

When the pipeline runs in a Pull Request:

#### 1. Comment on PR

A script (`post_pr_comment.sh`) posts a summary:

- Environment
- Number of destructive changes

#### 2. Block unsafe PRs

If destructive changes are detected:

```bash
exit 1
```

The PR is blocked automatically.

#### Why this matters

- Reviewers see infrastructure impact directly in PR
- Dangerous changes cannot be merged silently

---

## 3. Apply Stage

The apply logic is implemented using a reusable template.

### Key Features

- Runs **only after merge**
- Runs **only on specific branches**
- Uses Azure DevOps **Environments** for approvals

---

### Apply Behavior

Each environment has its own stage:

- ApplyDev → develop
- ApplyPre → pre
- ApplyPro → main

---

### Important Design Decision

The pipeline applies **exactly the plan generated earlier**:

```bash
terraform apply tfplan
```

#### Why this matters

- Guarantees consistency between plan and apply
- Prevents drift between validation and deployment
- Avoids unexpected changes at apply time

---

### Re-initialization

Before apply, Terraform runs:

```bash
terraform init -reconfigure
```

Ensures correct backend per environment.

---

## Environment-Based Deployment

Each environment uses:

- Its own `backend.hcl`
- Its own `terraform.tfvars`
- Its own Azure DevOps Environment

This ensures:

- Isolation between environments
- Independent state management
- Controlled promotion (dev → pre → pro)

---

## Security & Safety Features

- No apply in Pull Requests
- Manual approval via Azure DevOps Environments
- Destructive change detection
- Immutable plan usage
- Service connection with controlled permissions

---

## Scripts

### `post_pr_comment.sh`

Responsible for posting PR comments.

#### Features

- Uses Azure DevOps REST API
- Authenticated via `System.AccessToken`
- Supports multiple comment types (terraform, backend)
- Reads artifacts generated in pipeline

---

## Design Decisions

### 1. Separate Context Resolution

Avoids duplicating logic across stages and ensures consistency.

---

### 2. Use of Templates for Apply

Avoids dynamic environment resolution issues and keeps pipeline maintainable.

---

### 3. JSON Plan Parsing

Provides programmatic control over infrastructure changes.

---

### 4. Artifact-Based Apply

Ensures reproducibility and consistency.

---

## Summary

This pipeline implements a **production-ready Terraform workflow** with:

- CI validation
- PR feedback
- Safety checks
- Controlled deployment
- Environment-aware execution

It follows best practices for:

- Infrastructure safety
- Deployment reproducibility
- DevOps automation
- Team collaboration

---

## Future Improvements (Optional)

- Enrich PR comments with add/change/delete counts
- Add cost estimation (Infracost)
- Add policy-as-code (OPA / Sentinel)
- Improve plan visualization

---
