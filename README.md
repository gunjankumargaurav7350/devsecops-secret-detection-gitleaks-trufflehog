# DevSecOps Secret Detection — Gitleaks & TruffleHog

Dual-engine **Shift-Left Secret Detection** framework combining **Gitleaks** (regex + entropy + custom Azure/Terraform rules) and **TruffleHog** (verified credential scanning across PR diffs & full Git history).

## Included Controls
- **`.gitleaks.toml`**: Extends built-in rules with custom Azure SAS token, Azure Storage Connection String, and Terraform variable secret rules.
- **`.pre-commit-config.yaml`**: Blocks commits containing credentials on developer workstations before pushing.
- **GitHub Actions (`.github/workflows/secret-scan.yml`)**: Dual scan on every push & PR using `gitleaks` and `trufflehog`.
- **Azure DevOps (`azure-pipelines.yml`)**: Multi-gate pipeline executing both scanners and failing builds on findings.

---

## Architecture Documentation (HLD, LLD & Pipeline Design)

> Full specifications: [**High-Level Design (HLD)**](./docs/HLD.md) · [**Low-Level Design (LLD)**](./docs/LLD.md)

<p align="center">
  <img src="./docs/architecture-pipeline-flow.svg" alt="DevSecOps Secret Detection (Gitleaks & TruffleHog) Architecture &amp; Pipeline Flow" width="100%" />
</p>

### High-Level Design (HLD)
Prevent accidental credential leaks in source code, Terraform `.tfvars`, and Git commit history using dual-engine shift-left scanning (Gitleaks + TruffleHog).

```mermaid
flowchart LR
    DEV["Developer Commit"] --> PC["Pre-Commit Hook: Gitleaks + TruffleHog"]
    PC --> PR["Pull Request / Push to main"]
    PR --> J1["Job 1: Rule & Script Self-Tests"]
    PR --> J2["Job 2: Gitleaks Full-History Scan (.gitleaks.toml)"]
    PR --> J3["Job 3: TruffleHog --only-verified Scan"]
    J2 & J3 --> GATE{"Zero Secrets?"}
    GATE -- "Yes" --> PASS["Allow PR Merge"]
    GATE -- "No" --> BLOCK["Block Merge & Rotate Credential"]
```

### CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR"] --> J1["validate_rules: validate-config.js + bash -n + PS1 -DryRun"]
    T --> J2["gitleaks: checkout depth=0 -> gitleaks-action@v2"]
    T --> J3["trufflehog: checkout depth=0 -> trufflehog@main --only-verified"]
```

### Low-Level Design (LLD)
| Component / File | Technical Responsibility |
| :--- | :--- |
| `.gitleaks.toml` | Extends default Gitleaks rules with `azure-storage-connection-string`, `azure-sas-signature`, and `terraform-hardcoded-client-secret`. |
| `.pre-commit-config.yaml` | Client-side Git hooks pinning Gitleaks `v8.21.2` and TruffleHog `v3.84.0`. |
| `scripts/Scan-Secrets.ps1` & `scripts/scan-secrets.sh` | Cross-platform wrappers generating redacted local reports and supporting `-DryRun`. |
| `scripts/validate-config.js` | Automated Node.js verification asserting custom Azure rules and pre-commit hooks remain intact. |

```mermaid
sequenceDiagram
    autonumber
    participant DEV as Developer
    participant CI as GitHub Actions
    participant GL as Gitleaks Action
    participant TH as TruffleHog Action
    DEV->>CI: Push branch / Open PR (fetch-depth: 0)
    par Rule Validation
        CI->>CI: node scripts/validate-config.js + Scan-Secrets.ps1 -DryRun
    and Gitleaks Scan
        CI->>GL: Run gitleaks detect --config=.gitleaks.toml --redact
        GL-->>CI: Exit 0 if clean, non-zero if leak found
    and TruffleHog Scan
        CI->>TH: Run trufflehog --only-verified
        TH-->>CI: Exit 0 if no live verified secrets
    end
```
