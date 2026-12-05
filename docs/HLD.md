# High-Level Design (HLD) — DevSecOps Secret Detection (Gitleaks & TruffleHog)

## 1. Objective & Scope
Prevent accidental credential leaks in source code, Terraform `.tfvars`, and Git commit history using dual-engine shift-left scanning (Gitleaks + TruffleHog).

## 2. Architecture & Flow Diagram
<p align="center">
  <img src="./architecture-pipeline-flow.svg" alt="DevSecOps Secret Detection (Gitleaks & TruffleHog) HLD &amp; Pipeline Flow" width="100%" />
</p>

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

## 3. Actors & System Components
- **Developer Workstation (Pre-Commit)**
- **Gitleaks Engine (Regex + Entropy)**
- **TruffleHog Engine (Verified Secrets)**
- **GitHub Actions / Azure DevOps Gate**

## 4. Security, Identity & Trust Boundaries
- Scans run both pre-commit locally and on full Git history (`fetch-depth: 0`) in CI.
- Custom `.gitleaks.toml` rules specifically target Azure Storage Connection Strings, SAS tokens, and Terraform `client_secret` assignments.
- Allowlists are strictly scoped to rule definitions (`.gitleaks.toml`) and documentation (`README.md`).

## 5. CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR"] --> J1["validate_rules: validate-config.js + bash -n + PS1 -DryRun"]
    T --> J2["gitleaks: checkout depth=0 -> gitleaks-action@v2"]
    T --> J3["trufflehog: checkout depth=0 -> trufflehog@main --only-verified"]
```

## 6. Non-Functional Requirements & Reliability
- **Idempotency:** All Terraform modules and dry-run/validation scripts can be re-executed safely without side effects.
- **Auditability:** Every CI/CD execution logs exit codes, diff summaries, and policy checks in GitHub Actions (`.github/workflows/secret-scan.yml`) and Azure DevOps (`azure-pipelines.yml`).
- **Portability:** Validated across Linux CI runners (`ubuntu-latest`) and Windows workstations (`PowerShell` + `Git Bash`).
