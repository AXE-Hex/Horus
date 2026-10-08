# 01 — CI toolchain and lockfile

Date: 2026-10-04

STATUS: dependency failure reproduced and corrected locally; remote Actions verification NOT RUN.

## Scope and decision

- Domain: shared build infrastructure. No product domain, router, backend, permission, S1/S2/S3, UI, responsive, direction, or theme behavior changed.
- Impact: build configuration; validation targets dependency resolution, workflow configuration, and source analysis. No application source changed by this task.
- Branch: `feat/s1-student-registration`.
- HEAD before/after: `626b5fa67ade7a4510691f4d35a5ec3598c886d9`; no commit or push.
- Read `AGENTS.md`, relevant CI configuration, `pubspec.yaml`, `pubspec.lock`, CI documentation, and Design System context before editing. Existing unrelated changes preserved.
- Applied diagnosing-bugs to reproduce the exact dependency failure and docs-guard to verify the report and updated version documentation.

## Cause and correction

CI and release pinned Flutter `3.44.4`; the checked-in lockfile reflects SDK package pins from Flutter `3.47.6`. Running the old SDK against copies of the two dependency files produced exit 65:

```text
Would change 7 dependencies.
Unable to satisfy `pubspec.yaml` using `pubspec.lock`.
Failed to update packages.
```

The SDK conflict affected `intl`, `matcher`, `meta`, `test`, `test_api`, `test_core`, and `vector_math`. For example, Flutter 3.44.4 pins `meta` 1.18.0 and `vector_math` 2.2.0, while the existing lockfile contains 1.19.0 and 2.4.3.

Updated all three Flutter installation pins to `3.47.6` in `.github/workflows/ci.yml` and `.github/workflows/release.yml`. Updated the two matching version statements in `docs/CI_CD.md`. Kept the enforced lockfile gate and every existing validation/security step. `pubspec.lock` needed no regeneration: it already resolves without changes under the selected SDK.

The coordinating review also found the old `FLUTTER_VERSION` gate in `tool/verify.sh`.
It now requires the same `3.47.6`. `bash -n tool/verify.sh` passes; the full script
has not been run because its generated-output gate assumes a committed clean
source tree and its database phase creates/resets a local stack. The active
worktree contains preserved user changes and the fixes in progress.

Verified the official [Flutter Linux release index](https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json) contains version 3.47.6, channel stable, Dart 3.13.5, released 2026-10-01, framework hash `5fc346839b5d0eef006ed8404392afb4dfae428d`, matching the installed SDK. The first attempted index URL had an extra `/flutter/` segment and returned HTTP 404; the corrected official URL succeeded.

## Actual validation

| Command / check | Actual result |
|---|---|
| `git status --short`, `git branch --show-current`, `git rev-parse HEAD` | Inspected existing work and branch; no cleanup/reset/staging. |
| `flutter --version` | Flutter 3.47.6 stable, Dart 3.13.5. Initial sandbox attempt failed on SDK cache writes; authorized escalation succeeded. |
| `flutter pub get --enforce-lockfile` in repository | PASS, exit 0; lockfile unchanged. |
| `git clone --shared --branch 3.44.4 --single-branch /home/axe/.local/opt/flutter /tmp/horus-ci-flutter-3.44.4` | PASS; isolated old SDK, installed SDK unchanged. |
| `/tmp/horus-ci-flutter-3.44.4/bin/flutter --version` | Flutter 3.44.4, Dart 3.12.2. Initial sandbox network lookup failed; authorized download/bootstrap succeeded. |
| Old SDK `flutter pub get --enforce-lockfile` in `/tmp/horus-ci-repro` with copied pubspec files | EXPECTED FAIL, exit 65, exact lockfile incompatibility reproduced. |
| Installed SDK `flutter pub get --enforce-lockfile` in the same fixture | PASS, exit 0, same lockfile. |
| `flutter analyze` in repository | FAILED, exit 255: SDK analysis-server LSP `FormatException: Unexpected end of input` in initialization JSON containing the Arabic repository path. No source analyzer verdict from this attempt. |
| `dart analyze` in `/tmp/horus-ci-analysis` | PASS, exit 0, `No issues found!`; copied source/assets/test/config and package cache with an ASCII path. This was a worktree snapshot during parallel work, not final verification of subsequent changes. |
| Python `yaml.safe_load` of both changed workflows with assertions on all Flutter pins | PASS; two CI pins and one release pin equal 3.47.6. This verifies YAML parsing and pin consistency, not GitHub expression/runtime semantics. |
| `git diff --exit-code -- pubspec.lock` | PASS; no lockfile diff. |
| `git diff --check` | PASS at task completion. |

## Remaining validation and boundaries

- GitHub-hosted CI, security scanner, and release workflow: NOT RUN. This report does not claim all Actions are green.
- Code generation, generated-output drift, custom lint, Flutter tests/coverage, Android and Web builds: NOT RUN by this CI subtask; the coordinating agent may run them for the combined work. Existing unrelated generated-file work was not replaced or reverted.
- `actionlint`: unavailable; workflow validation used YAML parsing and inspection of the three minimal pin changes.
- Database: unchanged by this task; no database commands run. Production: not accessed.
- Architecture and Design System: no change. Security: no relaxed gates, permissions, or secret handling.
- Historical reports retain their historical SDK evidence; only the current CI guide's version statements were updated.

The reproduced dependency blocker is resolved locally. Full CI closure requires the remaining pipeline gates and a real GitHub Actions run.
