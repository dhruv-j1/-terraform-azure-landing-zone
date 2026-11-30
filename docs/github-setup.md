# GitHub Actions setup

The workflows use workload identity federation (OIDC), not an Azure client secret.

1. Create an app registration or user-assigned managed identity for GitHub Actions.
2. Add a federated credential for the GitHub Environment `landing-zone-approval`. Its subject follows `repo:OWNER/REPO:environment:landing-zone-approval`.
3. Grant the identity the Azure permissions required to deploy this project. Role assignment and policy assignment need additional subscription-level permissions.
4. Add repository variables:
   - `AZURE_CLIENT_ID`
   - `AZURE_TENANT_ID`
   - `AZURE_SUBSCRIPTION_ID`
   - `TF_STATE_STORAGE_ACCOUNT`, `PLATFORM_PRINCIPAL_OBJECT_ID`, and `BUDGET_CONTACT_EMAIL`, `PLATFORM_PRINCIPAL_OBJECT_ID`, and `BUDGET_CONTACT_EMAIL`
5. Create a GitHub Environment called `landing-zone-approval` and add required reviewers.
6. Run **Plan and deploy environment** manually. Leave `apply_changes` false for a plan-only run. Set it true only after reviewing the plan.

The identity also needs Storage Blob Data Contributor on the state account. The state account must already exist. Each environment backend receives its storage account name from the workflow variable.
