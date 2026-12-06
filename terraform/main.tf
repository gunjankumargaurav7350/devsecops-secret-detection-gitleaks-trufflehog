data "azurerm_client_config" "current" {}

module "resource_groups" {
  source   = "./modules/resource_group"
  for_each = var.resource_groups

  name     = each.key
  location = coalesce(each.value.location, var.location)
  tags     = { Environment = "prod", ManagedBy = "Terraform" }
}

module "key_vaults" {
  source   = "./modules/key_vault"
  for_each = var.key_vaults

  name                = each.key
  location            = module.resource_groups[each.value.resource_group_key].location
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  tags                = { Environment = "prod", ManagedBy = "Terraform" }
}
