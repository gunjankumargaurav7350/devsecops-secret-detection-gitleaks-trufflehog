#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:-.}"
if command -v gitleaks >/dev/null 2>&1; then
  gitleaks detect --source "$TARGET" --config .gitleaks.toml --redact
else
  echo "[INFO] gitleaks not installed locally; skipping binary execution."
fi

if command -v trufflehog >/dev/null 2>&1; then
  trufflehog filesystem "$TARGET" --only-verified --fail
else
  echo "[INFO] trufflehog not installed locally; skipping binary execution."
fi
