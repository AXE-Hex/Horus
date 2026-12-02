# AFM-DRAFT-FOLDERS-001 — Private course draft folders

The existing Course Materials screen opens a real draft folder browser with breadcrumbs and paged listing. The typed Riverpod repository calls two bounded RPCs to list children and create folders. The owner’s live session, course upload eligibility and current college constrain every operation. Folder data stays in a private RLS-enabled schema. A composite parent key keeps children in the same course and owner scope. Creation is atomic, rejects unsafe names and reuses a duplicate sibling name without overwriting or writing another audit receipt. The receipt records scope and folder ID.

Chromium at 768×950 in English/light created a root and child and reopened the same child after reloading the application. A fresh TA session read the exact parent. Two simultaneous requests from independent TA sessions received the same folder ID. An authorized professor saw none of the TA’s drafts and an enrolled student received HTTP 403. There is no student-facing draft publication.

The academic regression suite passed 241 tests before adding the final compact folder case. The 320px Arabic 200% folder navigation and creation check passed in the 30-test workspace suite. The final 67-test focused run passed. A clean replay applied 96 migrations. `supabase test db` passed 44 suites with 1,623 assertions, including 14 draft-folder assertions. Schema lint, Flutter analysis, custom lint, design checks, and Web/Android/Linux builds passed. A prior local draft migration test caught an invalid audit enum value and the corrected migration passed the clean replay.

**VERIFIED_DONE** for creating, browsing and persisting private nested folders. Upload into a folder, file placement and management, rename/move/copy, archive and publication are pending. No Storage path or existing resource visibility changed. No hosted migration or institutional grant was applied.

Flutter Widget Testing informed narrow RTL interactions and account scope coverage. Clean Code Guard informed repository reuse and the shared message action. The Supabase and PostgreSQL skills informed direct local Auth/API checks, private grants, transactional receipt handling and folder integrity.

[Draft folder screen](../evidence/2026-11-25/academic_draft_nested_768_en_light_created.png) · [After reload](../evidence/2026-11-25/academic_draft_nested_768_en_light_reloaded.png) · [Migration](../../../../supabase/migrations/20261125155853_academic_private_draft_folders.sql) · [SQL tests](../../../../supabase/tests/academic_draft_folders.test.sql)

The next case’s read-only preflight verified that the existing synthetic PNG’s Storage owner and object byte count match its course-file row. Storage also recorded a MIME type. A byte-inspection receipt is still required before using that metadata to finalize a draft upload.
