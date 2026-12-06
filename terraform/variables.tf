variable "location" {
  type        = string
  description = "Azure region."
  default     = "centralindia"
}

variable "resource_groups" {
  type = map(object({
    location = optional(string)
  }))
  description = "Map of Resource Groups."
  default = {
    "rg-secret-scan-prod" = {}
  }
}

variable "key_vaults" {
  type = map(object({
    resource_group_key = string
  }))
  description = "Map of Key Vaults used instead of hardcoded Terraform secrets."
  default = {
    "kvsecretscanprod01" = {
      resource_group_key = "rg-secret-scan-prod"
    }
  }
}
