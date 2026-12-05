# Low-Level Design — Secret Detection (Gitleaks & TruffleHog)

## Custom Gitleaks Rules (`.gitleaks.toml`)
| Rule ID | Target Pattern |
| :--- | :--- |
| `azure-storage-connection-string` | `DefaultEndpointsProtocol=https;AccountName=...;AccountKey=...` |
| `azure-sas-signature` | `[?&]sig=...` SAS query signatures |
| `terraform-hardcoded-client-secret` | `arm_client_secret` / `client_secret` string assignments |

## Pipeline & Script Breakdown
- **`.github/workflows/secret-scan.yml`** runs three parallel jobs: `validate_rules` (Node config assertions + PowerShell/Bash checks), `gitleaks` (`gitleaks/gitleaks-action@v2`), and `trufflehog` (`trufflesecurity/trufflehog@main` with `--only-verified`).
- **`scripts/Scan-Secrets.ps1`** writes redacted reports to `./reports/gitleaks.json` and `./reports/trufflehog.json` when both CLIs are installed locally.

```mermaid
sequenceDiagram
    autonumber
    participant DEV as Developer
    participant GH as GitHub Actions
    participant GL as Gitleaks v2
    participant TH as TruffleHog
    DEV->>GH: Push / Open PR
    par Config Self-Test
        GH->>GH: node scripts/validate-config.js
    and Regex Scan
        GH->>GL: gitleaks detect --config=.gitleaks.toml --redact
    and Verified History Scan
        GH->>TH: trufflehog --only-verified (fetch-depth: 0)
    end
```
