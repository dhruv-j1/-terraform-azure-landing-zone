# PROD environment

This folder has an independent Terraform state key and environment values.

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Fill in the subscription ID, platform principal object ID and budget contact email.
3. Replace the state storage account placeholder in `backend.tf`.
4. Run `terraform init`, `terraform plan`, review the output, then apply when ready.

The optional demo VM is disabled by default.
