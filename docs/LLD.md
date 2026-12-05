# Low-Level Design (LLD) — DevSecOps Secret Detection (Gitleaks & TruffleHog)

## 1. Component & File Inventory
| File / Module | Responsibility & Implementation Details |
| :--- | :--- |
| `.gitleaks.toml` | Extends default Gitleaks rules with `azure-storage-connection-string`, `azure-sas-signature`, and `terraform-hardcoded-client-secret`. |
| `.pre-commit-config.yaml` | Client-side Git hooks pinning Gitleaks `v8.21.2` and TruffleHog `v3.84.0`. |
| `scripts/Scan-Secrets.ps1` & `scripts/scan-secrets.sh` | Cross-platform wrappers generating redacted local reports and supporting `-DryRun`. |
| `scripts/validate-config.js` | Automated Node.js verification asserting custom Azure rules and pre-commit hooks remain intact. |

## 2. Detailed Execution Sequence (LLD)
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

## 3. Pipeline Stage Specification
| Stage | Tooling / Script | Failure / Gate Behavior |
| :--- | :--- | :--- |
| Stage 1 | Checkout Full History | Fails build immediately on non-zero exit code |
| Stage 2 | validate-config.js | Fails build immediately on non-zero exit code |
| Stage 3 | Scan-Secrets -DryRun | Fails build immediately on non-zero exit code |
| Stage 4 | Gitleaks Action v2 | Fails build immediately on non-zero exit code |
| Stage 5 | TruffleHog Verified Scan | Fails build immediately on non-zero exit code |

## 4. Error Handling & Exit Codes
- `0` — Validation / policy check / execution succeeded cleanly.
- `1` — Configuration syntax error, missing required inputs, or policy threshold breach.
- `2` — Drift or operational alert condition detected (where applicable, e.g., `terraform plan -detailed-exitcode` or failed job audit).

## 5. Dual CI/CD Implementation Files
- **GitHub Actions:** `.github/workflows/secret-scan.yml`
- **Azure DevOps Pipelines:** `azure-pipelines.yml`
