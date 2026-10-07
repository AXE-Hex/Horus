# Contributing to Horus

Horus is proprietary, closed-source software owned under GT and developed and led by Axe.

Access to the repository does not grant permission to redistribute, reuse, sublicense, publish, or create derivative works outside the authorization granted by the project owner. All work remains subject to the repository `LICENSE`.

## Sources of truth

Before making changes, use these references in this order:

1. `AGENTS.md` — engineering constitution and execution rules.
2. `docs/PROJECT_GOALS.md` — product scope, implementation truth, and approved direction.
3. Domain contracts under `docs/` — database, RLS, storage, CI/CD, design, and other specialized references.
4. Existing code and migrations — implementation truth.

Do not treat archived audits, historical reports, TODO comments, or speculative ideas as active requirements unless the current task explicitly adopts them.

## Working model

Use a focused branch for non-trivial work.

Recommended naming:

```text
feature/<short-name>
fix/<short-name>
refactor/<short-name>
docs/<short-name>
security/<short-name>
```

Keep changes scoped. Do not combine unrelated cleanup, product work, database changes, and UI redesign into one pull request unless they are inseparable.

## Architecture

Horus follows this dependency direction:

```text
UI
↓
Riverpod state / controller
↓
Application / domain logic
↓
Repository
↓
Supabase / API / Storage
```

The backend is authoritative for identity, authorization, institutional state, financial state, and data integrity.

Client-side visibility, route guards, and disabled buttons are UX controls; they are not security boundaries.

## State management

Riverpod is the approved application state-management system.

Do not introduce a competing application-wide state-management framework without an explicitly approved architectural decision.

## Database changes

For released or shared history:

- prefer forward migrations;
- do not rewrite previously applied migrations merely to make local history look cleaner;
- use constraints and indexes intentionally;
- update RLS/RBAC when data access changes;
- update contract documentation when the client/backend contract changes;
- validate locally before claiming correctness.

The ordered files under `supabase/migrations/` remain authoritative.

## Security

Follow `SECURITY.md`.

Never commit:

- Supabase `service_role` or secret keys;
- database passwords;
- access or refresh tokens;
- signing keys, certificates, or keystores;
- production credentials;
- payment provider secrets;
- private `.env` files;
- private user data.

Do not weaken RLS, RBAC, security scans, validation, or permission checks merely to make a test or workflow pass.

## Generated files

Do not edit generated Dart output by hand.

Regenerate from source using the repository-approved tooling, including:

```bash
dart run build_runner build
dart run slang
```

Commit deterministic generated output when the repository expects it to remain tracked.

## Validation

Use the repository verification entry point when practical:

```bash
bash tool/verify.sh
```

For focused changes, run the smallest relevant set and report exactly what was executed.

Typical checks include:

```bash
flutter pub get --enforce-lockfile
dart run build_runner build
dart run slang
dart format --output=none --set-exit-if-changed lib test
flutter analyze
dart run custom_lint
flutter test
flutter test --coverage
flutter build apk --debug
flutter build web --release
npx --yes supabase@2.118.0 db reset --local
npx --yes supabase@2.118.0 test db --local
npx --yes supabase@2.118.0 db lint --local
```

Do not state that validation passed unless it actually ran successfully.

## Pull requests

Every pull request should:

- explain what changed and why;
- remain limited to a coherent scope;
- identify security and database impact;
- list validation actually performed;
- include UI evidence when presentation changed;
- update durable documentation when contracts or architecture changed;
- avoid secrets and private data;
- comply with `AGENTS.md`.

Use the repository pull request template.

## Issues

Use the structured issue forms for bugs and feature requests.

Security vulnerabilities must not be filed as public issues. Follow `SECURITY.md`.

## Commit quality

Prefer small, reviewable commits with messages that describe the intent of the change.

Examples:

```text
fix: enforce advisor scope in registration query
feat: add typed course workspace controller
refactor: centralize storage access checks
docs: update database contract for enrollment RPC
security: harden course file storage policy
```

Do not use misleading commit messages that hide security-sensitive or schema changes.

## Definition of done

A task is complete only when the requested behavior is implemented and the relevant surrounding contract remains correct.

Depending on scope, this can include:

- implementation;
- tests;
- migration and policy validation;
- generated output;
- documentation;
- accessibility/localization review;
- build verification;
- removal of temporary debugging code;
- explicit reporting of anything not verified.

## Ownership

**Developed and led by Axe under GT.**

Code review, merge authority, release authority, and repository governance remain with the project owner or explicitly authorized collaborators.
