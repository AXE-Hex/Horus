# AFM-IMAGE-PREVIEW-001 — Private academic image preview

The Course Materials and professor shared-resource rows reuse one image preview dialog. The preview re-reads the selected file and course through RLS, confirms both the stored image type and supported extension, and requests a fresh 60-second Storage URL. The UI supports zoom and retry, removes the image and title when the account scope changes, and evicts the image from Flutter’s cache when closing. The existing Open and Download actions remain available.

An assigned synthetic TA uploaded a PNG through the real picker. A fresh enrolled-student session found the metadata and opened the decoded PNG in the actual Flutter dialog on Chromium at 768×950 in English/light. An unrelated student received an empty metadata result and Storage denied signing. PNG is live verified. The existing JPEG and WebP paths are eligible for preview and await separate live checks. The viewer checks image decoding. An authoritative content scanner is still pending.

`flutter test --no-pub --reporter expanded test/features/academic/course_file_actions_test.dart test/features/academic/course_file_actions_scope_test.dart test/features/academic/course_file_repository_test.dart` passed 32 tests, including logout before a pending signed URL returns. Integrated analysis, lint and Web, Android and Linux builds passed. The image and folder changes were also covered by 67 focused academic and messaging tests. No migration was needed for this preview.

**VERIFIED_DONE** for in-app PNG preview and account-scope handling. PDF, video and other format previews remain separate tasks.

[Uploaded PNG](../evidence/2026-11-25/academic_private_image_768_en_light_uploaded.png) · [Rendered student preview](../evidence/2026-11-25/academic_private_image_768_en_light_after.png) · [Viewer](../../../../lib/features/academic/presentation/widgets/course_image_preview.dart)
