# Quick runbook

| Situation | First checks |
|---|---|
| `terraform init` cannot access state | Check storage account name, container, subscription and Blob data permissions. |
| Role assignment fails | Check that the deployment identity can create role assignments at the selected scope. |
| Policy assignment fails | Check subscription policy permissions and existing policy names. |
| Budget email does not arrive | Check the billing scope, contact email and evaluation timing. |
| Drift workflow reports changes | Download the plan artifact and review it. Reconcile through a normal Terraform plan. |
| Demo VM has no access | It has no public IP. Use Azure Run Command or an approved private management path. |

Do not edit state files to fix drift. Update the Terraform configuration or intentionally reconcile the Azure resource, then run a fresh plan.
