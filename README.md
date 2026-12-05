# DevSecOps Secret Detection — Gitleaks & TruffleHog

Two-layer credential scanning setup for Azure & Terraform repositories, pairing **Gitleaks** (fast regex/entropy matching with custom Azure rules) with **TruffleHog** (live credential verification across Git history).

## Repository Layout

```text
.
├── .github/workflows/secret-scan.yml
├── .gitleaks.toml
├── .pre-commit-config.yaml
├── azure-pipelines.yml
├── docs/
│   ├── HLD.md
│   ├── LLD.md
│   └── architecture-pipeline-flow.svg
└── scripts/
    ├── Scan-Secrets.ps1
    ├── scan-secrets.sh
    └── validate-config.js
```

## Architecture & Pipeline Flow

![Architecture & Pipeline Flow](./docs/architecture-pipeline-flow.svg)

```mermaid
flowchart LR
    DEV["Developer Commit"] --> HOOK["pre-commit (Gitleaks + TruffleHog)"]
    HOOK --> PR["PR / Push (fetch-depth: 0)"]
    PR --> R["Rule Self-Test (validate-config.js)"]
    PR --> GL["Gitleaks (.gitleaks.toml)"]
    PR --> TH["TruffleHog (--only-verified)"]
    GL & TH --> GATE{"Clean?"}
    GATE -- "Yes" --> MERGE["Allow Merge"]
    GATE -- "No" --> ROT["Block PR & Revoke Secret"]
```

## Local Setup & Validation

```powershell
# Validate custom rules and pre-commit config
node scripts/validate-config.js
./scripts/Scan-Secrets.ps1 -DryRun

# Install pre-commit hooks locally
pre-commit install
```

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
