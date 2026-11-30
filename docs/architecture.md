# Architecture

The landing zone keeps `dev`, `test`, and `prod` in separate Terraform state files. Each environment gets its own resource group and VNet. Shared network and compute modules keep the layout consistent.

## How it works

1. A platform engineer runs Terraform locally or starts a GitHub Actions workflow.
2. GitHub Actions signs in to Azure with OpenID Connect. No client secret is stored in the repository.
3. Terraform stores each environment state in a private Azure Blob container. Blob leases provide state locking.
4. The environment stack creates a resource group, VNet, subnets and a baseline NSG.
5. Policy assignments check approved locations and required tags.
6. Activity Log diagnostics go to Log Analytics. A monthly budget sends threshold notifications.

The optional Linux VM is private-only and disabled by default.

## Address plan

| Environment | VNet | Workload subnet | Management subnet |
|---|---|---|---|
| dev | `10.41.0.0/16` | `10.41.1.0/24` | `10.41.2.0/24` |
| test | `10.42.0.0/16` | `10.42.1.0/24` | `10.42.2.0/24` |
| prod | `10.43.0.0/16` | `10.43.1.0/24` | `10.43.2.0/24` |

These are lab ranges. Check for overlap before connecting to an existing network.

## Scope

This is a practical subscription-level starter. It does not create management groups, hub-and-spoke networking, a private DNS resolver, or a full enterprise policy catalogue.
