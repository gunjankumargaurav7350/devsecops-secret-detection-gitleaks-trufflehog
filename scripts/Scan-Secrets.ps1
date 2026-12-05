<#
.SYNOPSIS
    Runs Gitleaks and TruffleHog locally and exports redacted JSON reports.
#>
[CmdletBinding()]
param(
    [string]$TargetPath = ".",
    [string]$ReportDir = "./reports",
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

New-Item -ItemType Directory -Force -Path $ReportDir | Out-Null

if ($DryRun) {
    Write-Host "[DRY-RUN] Verified .gitleaks.toml and .pre-commit-config.yaml exist."
    if (-not (Test-Path ".gitleaks.toml")) { throw "Missing .gitleaks.toml" }
    if (-not (Test-Path ".pre-commit-config.yaml")) { throw "Missing .pre-commit-config.yaml" }
    exit 0
}

if (Get-Command gitleaks -ErrorAction SilentlyContinue) {
    gitleaks detect --source "$TargetPath" --config ".gitleaks.toml" --redact --report-path "$ReportDir/gitleaks.json"
} else {
    Write-Warning "gitleaks CLI not installed locally."
}

if (Get-Command trufflehog -ErrorAction SilentlyContinue) {
    trufflehog filesystem "$TargetPath" --only-verified --json > "$ReportDir/trufflehog.json"
} else {
    Write-Warning "trufflehog CLI not installed locally."
}
