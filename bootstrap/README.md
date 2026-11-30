# Remote state bootstrap

Run this stack once before initializing an environment. It creates a private Blob container for Terraform state. Azure Blob state locking uses a Blob lease, so no separate lock table is needed.

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set the subscription ID and a globally unique lowercase storage account name.
3. Run `terraform init`, `terraform plan`, and `terraform apply`.
4. Copy the storage account name from the output into the environment backend configuration.

The bootstrap identity needs Storage Account Contributor to create the account and Storage Blob Data Contributor to create the container with Azure AD authentication. The bootstrap state is local by design. Keep a secure copy until it has been moved to a separately managed backend. Do not commit state files.
