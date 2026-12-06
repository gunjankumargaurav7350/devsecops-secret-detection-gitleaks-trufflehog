variable "name" {
  type        = string
  description = "Globally unique Key Vault name."
}

variable "location" {
  type        = string
  description = "Azure region."
}

variable "resource_group_name" {
  type        = string
  description = "Resource Group hosting the Key Vault."
}

variable "tenant_id" {
  type        = string
  description = "Microsoft Entra ID Tenant GUID."
}

variable "sku_name" {
  type        = string
  description = "Key Vault SKU (standard or premium)."
  default     = "standard"
}

variable "tags" {
  type        = map(string)
  description = "Governance tags."
  default     = {}
}
