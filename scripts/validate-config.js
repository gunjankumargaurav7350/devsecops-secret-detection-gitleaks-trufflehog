const fs = require('fs');
const assert = require('assert');

const toml = fs.readFileSync('.gitleaks.toml', 'utf8');
assert(toml.includes('useDefault = true'), 'Must extend default Gitleaks rules');
assert(toml.includes('azure-storage-connection-string'), 'Missing Azure Storage rule');
assert(toml.includes('azure-sas-signature'), 'Missing Azure SAS rule');

const precommit = fs.readFileSync('.pre-commit-config.yaml', 'utf8');
assert(precommit.includes('gitleaks'), 'Pre-commit must include gitleaks');
assert(precommit.includes('trufflehog'), 'Pre-commit must include trufflehog');
console.log('[PASS] Secret detection configuration checks passed.');
