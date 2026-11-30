# Operations notes

## First deployment

- Create the state account with `bootstrap/`.
- Copy the storage account name into the selected environment's `backend.tf`.
- Create `terraform.tfvars` from the example and fill in the subscription, principal object ID and budget contact email.
- Run `terraform init`, `terraform fmt -check -recursive`, `terraform validate`, and `terraform plan`.
- Read the plan before applying it.

## GitHub Actions

Create a federated credential in Microsoft Entra ID for this repository's `landing-zone-approval` GitHub Environment. Give that identity the permissions needed for resource deployment, policy assignment and role assignment. Add repository variables `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `TF_STATE_STORAGE_ACCOUNT`, `PLATFORM_PRINCIPAL_OBJECT_ID`, and `BUDGET_CONTACT_EMAIL`.

Create a GitHub Environment named `landing-zone-approval` and add required reviewers. The manual deployment workflow waits at that environment before it can continue. The identity also needs Storage Blob Data Contributor on the state account.

## Drift check

The weekly workflow runs a plan against `dev`. A plan with changes is uploaded as an artifact. The workflow does not apply drift automatically.

## Budget and policy behaviour

The budget sends email notifications at its configured thresholds. It does not shut down resources or cap spending.

Location and tag policies start in `Audit` mode. Review the compliance results before switching either assignment to `Deny`.

## Clean-up

Run `terraform destroy` from the environment directory first. Keep the state account until all environment states are no longer needed. Destroying the bootstrap stack removes the state storage account and its recovery point.
