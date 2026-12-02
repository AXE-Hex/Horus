# W04 HTTP transport error contract — 2026-11-04

The existing `http` transport's `ClientException` reached the shared error mapper as `unknown`, unlike socket/timeout failures. A focused regression reproduced this (`/tmp/horus-v4-w04-http-error-red.log`). The mapper now includes this existing dependency's transport exception in the existing network category. The technical cause is retained for diagnostics while user-visible messages and `toString` omit private transport diagnostics/URLs; existing Slang resources are reused. No dependencies, backend requests or policy changed.

Verification: **30 passed**, exit 0 using `flutter test --no-pub --reporter expanded test/core/error test/features/enrollment/data test/features/academic/student_schedule_repository_test.dart test/features/academic/department_projects_repository_test.dart test/features/academic/professor_repository_compatibility_test.dart test/features/academic/course_file_repository_test.dart` (`/tmp/horus-v4-w04-errors-green-corrected.log`). Initial combined command used a nonexistent `test/features/academic/data` path: 17 passed/one load failure; corrected command above passed. Analysis: no issues, exit 0. Source/test formatting complete.

Preservation: original dirty source and tests archived privately as `v4-staged/http-error-before-2026-11-04.tar.gz`. Clean-code-guard review confirmed reuse of the current category, dependencies and localized messages; test-guard review confirmed the regression asserts actionable classification and private diagnostic redaction using a real exception. This is bounded A19/A21 evidence, not global error architecture or backend authorization completion.

Source fingerprints:

- `lib/core/error/app_error_mapper.dart`: `896750baca0936f8e51c72377500b41415b460f60513dd274b4e6476bd90954a`
- `test/core/error/app_error_mapper_test.dart`: `968e2037d0d78ff3dc875b5a87d0f806a8702d70657757518a38bbe7f06bbb3a`
