# W04 composer catalog ownership — 2026-11-04

## Reproduction and implementation

The existing composer stored colleges/departments in widget fields and loaded them through imperative callbacks. A controlled real-repository widget test selected college A, held its department response, selected college B and its department, then released A. The old response removed the chosen B department (`/tmp/horus-v4-w04-composer-catalog-red.log`).

Catalog server state now belongs to feature-owned auto-disposed Riverpod providers using the existing injected public InstitutionalRepository and typed models. Department requests are keyed by college; auth changes invalidate the providers; lists are immutable snapshots. The widget retains only transient selection, renders current family data, clears invalidated selection, and reports current errors with the existing localized message. Re-selecting a college invalidates that family to preserve the existing retry behavior. Obsolete success/error responses no longer replace current options or show unrelated error toasts.

Exact composer submission, upload and discard source was compared with its protected pre-edit snapshot and is byte-identical. Existing account-switch, announcement, media and navigation behavior is retained. No backend, database, authorization, route, visual design, dependency or localization resource changes were needed.

## Verification

- Red regression reproduced lost selection after the previous request completed.
- Repaired success and obsolete-error variants preserve selected Department B and do not display Department A or an unrelated error toast.
- `flutter test --no-pub --reporter expanded test/features/feed test/features/enrollment/registration_identity_test.dart`: **61 passed**, exit 0 (`/tmp/horus-v4-w04-feed-regressions.log`).
- Initial composer plus actor/isolation/responsive subset: **7 passed**.
- Previous source snapshot (before composer change): **959 full Flutter tests passed**. The final full-suite rerun including the new tests passed **961 tests**, exit 0 (`/tmp/horus-v4-w04-final-full-flutter.log`).
- Final analysis initially found a missing brace in the new test fixture; brace fixed without changing assertions and analysis rerun. Final analysis and custom lint: no issues, exit 0. Formatting check: 551 Dart files unchanged before this brace-only fixture fix.

## Skills and preservation

The exact pre-edit dirty composer and regression fixture are archived privately in `v4-staged/composer-catalog-before-2026-11-04.tar.gz`. Codebase-design informed moving actual shared lifecycle complexity into a provider family rather than adding another widget request counter. Clean-code-guard reviewed reuse, immutable lists and unchanged submission paths. Test-guard reviewed real repository/state use, HTTP-only delay control and data-driven success/error variants. Flutter widget-test workflow informed actual dropdown selection and retained rendered-state assertions. No skill/dependency installation.

## Remaining scope

This closes only the bounded catalog ownership/selection race. Other composer workflows, selection-preview races in registration, mixed DTO ownership, the messaging import cycle, and repository-wide A01–A24/T01–T11 reviews remain open. Hosted RLS, device or deployment behavior is not certified here.

## Source fingerprints

- `lib/features/feed/presentation/providers/post_mentions_provider.dart`: `aa9da00695ed9459f897e5660305601df17475e8f24a755149c00a36f28f6a40`
- `lib/features/feed/presentation/screens/create_post_screen.dart`: `1ffd67f696c375041792b904f4cc222367c7434323cba60e0d9331521e55984a`
- `test/features/feed/presentation/create_post_mentions_test.dart`: `4d827f1c41591e40c4e3cb63e775bbef722355c8ec871b43a981659dac9a2c8d`
