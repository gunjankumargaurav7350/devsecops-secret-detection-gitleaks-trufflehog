# High-Level Design — DevSecOps Secret Detection (Gitleaks & TruffleHog)

## Overview
Shift-left credential scanning across source code and a clean Parent-Child Terraform Key Vault architecture (`for_each`) with zero hardcoded secrets.

## Parent & Child Module Architecture
The root `terraform/` directory acts strictly as the **Parent (Composition) Layer**, iterating over typed `map(object(...))` input variables using `for_each` to invoke focused **Child Modules** under `terraform/modules/`.

```mermaid
flowchart LR
    DEV["Commit / PR"] --> GL["Gitleaks (.gitleaks.toml)"]
    DEV --> TH["TruffleHog (--only-verified)"]
    DEV --> P["Parent (terraform/) -> modules/key_vault (for_each)"]
```

## Why Parent/Child Modules with `for_each` + `map`?
1. **No Index-Shift Destruction:** Unlike `count`, removing a middle key from a `map(object(...))` only destroys that specific resource key without cascading replacements across sibling resources.
2. **Clear Ownership Boundaries:** Child modules own single-domain Azure resources and validation constraints, while the Parent layer wires cross-module dependencies (e.g., passing `module.resource_groups[each.value.rg_key].name` or `module.networks[each.value.vnet_key].subnet_ids`).
