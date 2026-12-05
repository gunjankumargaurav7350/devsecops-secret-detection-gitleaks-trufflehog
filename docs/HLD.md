# High-Level Design — Secret Detection (Gitleaks & TruffleHog)

## Why Run Both Scanners?
Gitleaks catches organization-specific patterns immediately (such as Azure Storage connection strings, SAS `sig=` tokens, and hardcoded `arm_client_secret` variables in `.tfvars`), even if a secret has already expired or isn't recognized by generic detectors. TruffleHog complements it by verifying whether discovered credentials are live against provider APIs (`--only-verified`), dramatically cutting false-positive triage fatigue.

## Architecture Diagram
![Architecture & Pipeline Flow](./architecture-pipeline-flow.svg)

## Trust & Allowlist Boundaries
- CI checkouts intentionally set `fetch-depth: 0` so commits squashed or buried earlier in a feature branch are still scanned.
- The `.gitleaks.toml` `[allowlist]` only exempts `.gitleaks.toml` itself (which contains regex definitions) and `README.md`. Source code, Terraform files, and workflows have zero exemptions.
