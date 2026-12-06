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
├── scripts/
│   ├── Scan-Secrets.ps1
│   ├── scan-secrets.sh
│   └── validate-config.js
└── terraform/
    ├── modules/              # Child modules (called via for_each + map)
    │   ├── key_vault/
    │   └── resource_group/
    ├── main.tf
    ├── outputs.tf
    ├── variables.tf
    └── versions.tf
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

## Step-by-Step Execution Guide

### Prerequisites
- **Node.js** `20+`
- **Terraform** `>= 1.6.0`
- **Gitleaks**, **TruffleHog**, and **pre-commit** (for full local git history scans)
- **PowerShell** `7+` / `5.1` or **Bash** `4+`

### Execution Steps

1. **Clone the repository with full commit history**
   ```bash
   git clone https://github.com/gunjankumargaurav7350/devsecops-secret-detection-gitleaks-trufflehog.git
   cd devsecops-secret-detection-gitleaks-trufflehog
   ```

2. **Validate Gitleaks custom Azure rules and pre-commit hooks**
   ```bash
   node --check scripts/validate-config.js
   node scripts/validate-config.js
   ```

3. **Format and validate the Parent + Child Terraform security stack**
   ```bash
   terraform -chdir=terraform fmt -check -recursive
   terraform -chdir=terraform init -backend=false
   terraform -chdir=terraform validate
   ```

4. **Run the secret scanning wrapper in Dry-Run mode**
   ```powershell
   ./scripts/Scan-Secrets.ps1 -TargetPath "." -ReportDir "./reports" -DryRun
   ```
   *(Bash syntax check: `bash -n scripts/scan-secrets.sh`)*

5. **Run Live Gitleaks + TruffleHog scans across Git history**
   ```powershell
   ./scripts/Scan-Secrets.ps1 -TargetPath "." -ReportDir "./reports"
   ```
   Or invoke directly:
   ```bash
   gitleaks detect --source . --config .gitleaks.toml --verbose
   trufflehog git file://. --only-verified
   ```

6. **Install pre-commit hooks to block secrets before commits leave your workstation**
   ```bash
   pre-commit install
   pre-commit run --all-files
   ```

7. **CI/CD Enforcement**
   - [.github/workflows/secret-scan.yml](./.github/workflows/secret-scan.yml) runs config self-tests, Terraform validation, Gitleaks, and TruffleHog on every push/PR; [azure-pipelines.yml](./azure-pipelines.yml) runs the Azure DevOps equivalent.

### Module Layout

`terraform/` acts as the **Parent module**, wiring `map(object(...))` inputs via `for_each` to child modules under `terraform/modules/` (`key_vault`, `resource_group`).

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
