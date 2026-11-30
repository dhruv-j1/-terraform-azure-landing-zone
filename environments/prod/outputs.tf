output "resource_group_name" {
  description = "Environment resource group."
  value       = azurerm_resource_group.platform.name
}

output "virtual_network_id" {
  description = "Environment virtual network ID."
  value       = module.network.virtual_network_id
}

output "workload_subnet_id" {
  description = "Subnet ID for private workloads."
  value       = module.network.workload_subnet_id
}

output "log_analytics_workspace_id" {
  description = "Central workspace for platform diagnostics."
  value       = azurerm_log_analytics_workspace.platform.id
}

output "demo_vm_private_ip" {
  description = "Private IP of the optional demo VM, when enabled."
  value       = var.deploy_demo_vm ? module.compute[0].private_ip_address : null
}
