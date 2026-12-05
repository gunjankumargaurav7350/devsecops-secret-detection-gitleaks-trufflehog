# DevSecOps Secret Detection — Gitleaks & TruffleHog

Dual-engine **Shift-Left Secret Detection** framework combining **Gitleaks** (regex + entropy + custom Azure/Terraform rules) and **TruffleHog** (verified credential scanning across PR diffs & full Git history).

## Included Controls
- **`.gitleaks.toml`**: Extends built-in rules with custom Azure SAS token, Azure Storage Connection String, and Terraform variable secret rules.
- **`.pre-commit-config.yaml`**: Blocks commits containing credentials on developer workstations before pushing.
- **GitHub Actions (`.github/workflows/secret-scan.yml`)**: Dual scan on every push & PR using `gitleaks` and `trufflehog`.
- **Azure DevOps (`azure-pipelines.yml`)**: Multi-gate pipeline executing both scanners and failing builds on findings.
