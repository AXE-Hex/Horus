# Inventory sensitive-path boundary — 2026-11-04

A real Git/filesystem fixture reproduced four cases in which generated-directory classification took precedence over sensitive filename classification: a build environment file, platform build signing file, tool-cache credentials file and vendor-directory key configuration. The existing fingerprint branch could then hash content that the sensitive-path contract promises not to ingest. Evidence: `/tmp/horus-v4-w04-inventory-secret-red.log` (four failing subcases).

Sensitive filename/suffix classification now runs before generated-directory exclusions. No secret values are read, reported or changed by the repair. Sensitive records remain metadata-only with no content hash or technology-content scan. Existing symlink/path boundaries and source/build exclusions remain intact. This is a fixture-proven tooling defect; no actual production secret exposure is alleged.

Verification: **24 Python tests passed**, exit 0, using `python3 -W error::ResourceWarning -m unittest discover -s .github/scripts -p 'test_*.py' -v` (`/tmp/horus-v4-w04-inventory-secret-green.log`). Existing architecture guard passed. All prior path/symlink, semantic evidence preservation and generated-source checks remain active. No unrelated application checks rerun for this Python-only correction.

Exact pre-edit tooling snapshot preserved privately as `v4-staged/inventory-secret-boundary-before-2026-11-04.tar.gz`. Test-guard informed real Git/filesystem fixtures and data-driven boundary cases. Code-security rules informed sensitive-path precedence and non-ingestion. Existing user source and hosted services were untouched.

Source fingerprints:

- `.github/scripts/architecture_inventory.py`: `53be8d6a0de9633f3a40727b372c170dad61ddd1cd48e646dc8908638985091d`
- `.github/scripts/test_architecture_inventory.py`: `8eb5e6c5c59197854f30f821fd828f0456aff3056b75ba7ee438e77a0355e59f`
