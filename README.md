# Terraform Azure Landing Zone

A small, repeatable Azure foundation managed with Terraform. The project keeps environment configuration separate, stores Terraform state in Azure Blob Storage, applies a few baseline governance controls, and uses GitHub Actions for validation and controlled deployment.

## Project files

- [Architecture diagram](architecture.png)
- [Design and deployment guide](Azure-Landing-Zone-Design-Guide.pdf)

## What it sets up

- A separate resource group and virtual network for `dev`, `test`, or `prod`
- Reusable network and optional Linux VM modules
- Azure Storage remote state with Blob lease locking
- Least-privilege role assignment for a nominated platform principal
- Azure Policy assignments for an approved region and required resource tags
- Log Analytics and subscription Activity Log diagnostics
- A monthly Cost Management budget with an alert threshold
- GitHub Actions workflows for Terraform checks, plan, approval-gated apply, and scheduled drift checks

The optional demo VM is off by default. Enable it only when you want to test the compute module and have reviewed the expected cost.

## Repository layout

```text
bootstrap/                 Creates the remote-state storage account
modules/network/            Reusable VNet, subnets and NSG
modules/compute/            Optional private Linux VM
environments/dev/           Development environment
environments/test/          Test environment
environments/prod/          Production environment
.github/workflows/          Validation, deploy and drift workflows
docs/                       Architecture, operations and decisions
scripts/                    Small helper scripts
```

## Before you start

You need an Azure subscription, Azure CLI, Terraform, and permission to create resource groups, role assignments, policy assignments, a Log Analytics workspace, and a Storage Account. The deployment identity needs permission to create the environment resources, role assignments and policy assignments. It also needs Storage Blob Data Contributor on the state account.

Set your subscription and sign in:

```bash
az login
az account set --subscription "<subscription-id>"
```

## 1. Create the remote-state storage

The bootstrap stack is deliberately separate because the backend must exist before the main environment can use it.

```bash
cd bootstrap
terraform init
terraform plan -out bootstrap.tfplan
terraform apply bootstrap.tfplan
```

Copy the outputs for the storage account, resource group and container. Keep the storage account name; it is used in the backend configuration.

## 2. Configure an environment

Choose one environment and copy its example variables file:

```bash
cp environments/dev/terraform.tfvars.example environments/dev/terraform.tfvars
```

Set the subscription ID, administrator principal object ID, budget contact email, and any values you want to change. The principal object ID is the Entra ID object ID that should receive the environment Contributor role. Do not use a client secret or password here.

The backend block is in `environments/dev/backend.tf`. Replace `REPLACE_WITH_STATE_STORAGE_ACCOUNT` with the bootstrap output before initializing. Repeat for the selected environment.

## 3. Validate and deploy

```bash
terraform -chdir=. fmt -check -recursive
terraform -chdir=environments/dev init
terraform -chdir=environments/dev validate
terraform -chdir=environments/dev plan -out tfplan
terraform -chdir=environments/dev apply tfplan
```

Repeat with `environments/test` or `environments/prod` only when that environment is ready. Use a separate state key for each environment; the supplied backend files already do this.

## GitHub Actions

Add these repository variables:

- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`
- `TF_STATE_STORAGE_ACCOUNT`
- `PLATFORM_PRINCIPAL_OBJECT_ID`
- `BUDGET_CONTACT_EMAIL`

Configure a federated credential for this repository's `landing-zone-approval` GitHub Environment and grant the workflow identity the required Azure roles. The workflows use OIDC; no client secret is stored in GitHub.

`validate.yml` runs formatting and Terraform validation on pull requests and pushes. `deploy.yml` is started manually; it creates a plan and applies only when `apply_changes` is selected. Protect the GitHub Environment named `landing-zone-approval` with required reviewers. The scheduled `drift.yml` workflow runs a read-only plan for `dev` and uploads the result.

## A few practical notes

- The allowed-location policy and Activity Log diagnostics are subscription-scoped. The required-tags policy and budget are scoped to each environment resource group. Check that you have permission before running the deployment.
- The allowed-location policy is assigned in `Audit` mode by default so existing resources are reported rather than blocked. Change the parameter to `Deny` only after reviewing the impact.
- The required-tags policy is also assigned in `Audit` mode by default.
- Azure budgets send notifications; they do not stop resources or cap spending.
- The optional VM has no public IP. Use Azure Run Command or another approved private access path for administration.
- The project is a portfolio lab, not a fully hardened enterprise landing zone. Add management groups, central identity design, network hub/spoke, private DNS strategy and formal policy exemptions for a production rollout.

## Clean up

Destroy the selected environment first, then remove the bootstrap stack only after all environment states are no longer needed:

```bash
cd environments/dev
terraform destroy
```

Then, if you are finished with the project:

```bash
cd ../../bootstrap
terraform destroy
```

Review the plan carefully before either destroy operation. The bootstrap storage account contains state files; deleting it removes that recovery point.

## Validation status

Commit `.terraform.lock.hcl` after the first successful `terraform init` in each environment. The files are structured for Terraform CLI validation. Run `terraform fmt`, `terraform init`, `terraform validate`, and `terraform plan` in your own Azure environment before applying. No claim is made that a live Azure deployment has already been tested.
