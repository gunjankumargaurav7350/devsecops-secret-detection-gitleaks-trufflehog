output "key_vault_ids" {
  description = "Map of Key Vault IDs."
  value       = { for k, m in module.key_vaults : k => m.id }
}
