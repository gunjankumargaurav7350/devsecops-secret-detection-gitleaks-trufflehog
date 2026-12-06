# Low-Level Design — DevSecOps Secret Detection (Gitleaks & TruffleHog)

## Parent Input Maps (`terraform/variables.tf`)
- `var.resource_groups`, `var.key_vaults` (`map(object(...))`)

## Child Module Inventory (`terraform/modules/`)
| Child Module | Resources Provisioned | Key Outputs |
| :--- | :--- | :--- |
| `modules/resource_group` | `azurerm_resource_group` | `id`, `name`, `location` |
| `modules/key_vault` | `azurerm_key_vault` (RBAC, purge protection) | `id`, `vault_uri` |

## Execution & Provisioning Sequence
```mermaid
sequenceDiagram
    autonumber
    participant PR as Pull Request
    participant GL as Gitleaks Action
    participant TH as TruffleHog Action
    participant P as Parent & Child Modules
    PR->>GL: Scan commits & .tf files
    PR->>TH: Verify zero active secrets
    PR->>P: Validate RBAC Key Vault modules
```
