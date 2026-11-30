output "virtual_network_id" {
  value = azurerm_virtual_network.this.id
}

output "workload_subnet_id" {
  value = azurerm_subnet.workload.id
}

output "management_subnet_id" {
  value = azurerm_subnet.management.id
}
