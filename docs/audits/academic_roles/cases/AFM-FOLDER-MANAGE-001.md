# AFM-FOLDER-MANAGE-001 — Private draft organization

**VERIFIED_DONE.** Private folder and file rename, move, copy, multi-selection, archive and restore are verified.

Assigned teaching staff can rename their own selected private folder or a confirmed attachment in that folder. Each RPC checks the actor’s live session, current college and course capability, exact resource and owner. Row locks, an expected-name comparison, and the existing case-insensitive sibling constraint protect concurrent changes. The same requested final name can be retried safely. The file display title is separate from its immutable upload descriptor, so the original upload retry remains valid after a rename. Neither blob paths nor parent IDs change. The audit receipt records the operation and scope without including the private labels.

## Verification

- The isolated installation replayed 97 migrations from scratch and then applied the rename migration as an upgrade. The final regression run passed 46 SQL suites with 1,651 assertions, including 11 new rename checks. Schema lint passed.
- Real isolated Auth/API checks passed 27 scenarios across upload and rename. Two concurrent competing folder renames returned one success and one conflict. The winner retained its folder ID. A same-course professor and a caller using the wrong parent could not rename the file. Retrying the original uploaded image after rename retained its file ID. [Auth/API results](../evidence/2026-11-26/draft_rename_auth_api.log)
- Chromium restored a synthetic TA session, renamed a nested folder, uploaded an image with the browser file picker, renamed the image, and fetched the protected preview. The backend kept both IDs. [Tablet folder](../evidence/2026-11-26/draft_folder_renamed_768_en_dark.png) · [Phone file](../evidence/2026-11-26/draft_file_renamed_390_en_dark.png) · [Desktop preview](../evidence/2026-11-26/draft_renamed_preview_1440_en_dark.png) · [Browser result](../evidence/2026-11-26/draft_rename_browser.log)
- The 242-test academic suite passed, including folder and file rename at 320 px in Arabic with 200% text. Flutter analysis, custom lint, design checks and Web, Android debug, and Linux debug builds passed. Browser screenshot verification used English/dark at 390, 768 and 1440 px. Physical native interaction is unverified for this batch.

Institutional publication remains blocked. No hosted changes or institutional authority activation were performed.

[Rename migration](../../../../supabase/migrations/20261126053032_academic_draft_rename.sql) · [SQL checks](../../../../supabase/tests/academic_draft_rename.test.sql)

## Scoped moves

Assigned teaching staff can move an owned folder to another owned folder or to the draft root. Ready files can move between owned folders in the same course. Neither operation changes IDs, stored bytes, or the original upload receipt. File listings and rename commands follow the current placement.

Both commands require a live session, current course eligibility and exact owner scope. The folder move locks the affected tree and checks destination ancestry. The file move checks its expected current placement while holding the file row lock. An identical repeated move returns successfully. A stale request to a different destination is rejected. The browser uses a paged destination picker and excludes a folder being moved from the destinations it can open. The database independently rejects circular placements.

- A fresh disposable startup replayed all 99 migrations. Both the clean replay and upgrade passed 47 SQL suites and 1,668 assertions. The new move suite adds 17 assertions. Isolated schema lint passed.
- The live local Auth, PostgREST, Edge and Storage run passed 41 scenarios across upload, rename and move. Two simultaneous opposing folder moves produced exactly one success and one cycle rejection. Other owners and enrolled students were denied. A moved file retained its private bytes, ID, title and retry receipt. [Live API results](../evidence/2026-11-26/draft_move_auth_api.log)
- Flutter passed 242 academic tests, including selecting and moving a folder and a file in Arabic at 320 px and 200% text. Flutter analysis, custom lint, design checks, and Web, Android debug and Linux debug builds passed.
- Chromium moved the nested folder, uploaded a real synthetic PNG, moved it, and opened the protected preview. The database verified both placements. File actions share one menu so the phone layout leaves room for the title. [Destination picker at 768 px](../evidence/2026-11-26/draft_move_picker_768_en_dark.png) · [Moved folder at 768 px](../evidence/2026-11-26/draft_folder_moved_768_en_dark.png) · [Moved file at 390 px](../evidence/2026-11-26/draft_file_moved_390_en_dark.png) · [Preview at 1440 px](../evidence/2026-11-26/draft_moved_preview_1440_en_dark.png) · [Browser result](../evidence/2026-11-26/draft_move_browser.log)
- Applied the Supabase and PostgreSQL skill guidance to scoped grants, lock ordering, forward migrations and isolated SQL/API verification. Applied Flutter Widget Testing to the compact RTL interaction and checked visible screenshots in Chromium.

The case remains **IN_PROGRESS** for copy, selection and archive. Native device interaction and institutional publication remain outside the verified move slice.

[Moves migration](../../../../supabase/migrations/20261126054345_academic_draft_moves.sql) · [SQL checks](../../../../supabase/tests/academic_draft_moves.test.sql)

## Private file copies

Assigned teaching staff can copy a ready PNG or JPEG to an owned folder in the same course, including its current folder. The copy has a new file ID, title and placement. The original remains in place. A copy references the original verified Storage object, so copies can be renamed and moved independently without creating redundant objects or consuming the byte upload quota.

The server checks the live actor, current course and college, exact source placement and destination ownership. For a new copy the verified private object must still match its recorded MIME type and byte count. A repeated copy request returns the same ID and produces one audit receipt. A reused ID with different copy parameters is rejected. The Flutter dialog retains the request ID when retrying the same destination after a failed response. Preview resolves the private object only for the current owner and uses the existing short-lived Storage signature.

- A fresh isolated startup replayed 100 migrations. SQL passed 48 suites and 1,686 assertions, including 18 copy checks for privilege denial, scope, copy identity, audit material, Storage references and upload-quota compatibility. Schema lint passed.
- Live local Auth, PostgREST, Edge and Storage passed 51 scenarios across the draft workflow. Concurrent same-ID copy requests returned one new file ID. A different instructor could neither resolve the copy nor borrow the source owner’s access. The copy returned the exact original private bytes. [Local API evidence](../evidence/2026-11-26/draft_file_copy_auth_api.log)
- Chromium used the actual file picker and copy controls. It confirmed a new file ID, the original still present in the source, and the protected copy preview rendering. [Destination picker at 390 px](../evidence/2026-11-26/draft_copy_picker_390_en_dark.png) · [Copied file at 390 px](../evidence/2026-11-26/draft_file_copy_390_en_dark.png) · [Protected preview at 1440 px](../evidence/2026-11-26/draft_file_copy_preview_1440_en_dark.png)
- Flutter passed 242 academic tests. The 320 px Arabic 200% interaction tests a failed copy response followed by a retry with the same ID. Analysis, custom lint, design checks, and Web, Android debug and Linux debug builds passed. Native-device interaction remains unverified.
- Supabase and PostgreSQL guidance informed the same-owner constraints, authenticated resolution and transaction checks. Flutter widget-testing guidance informed the responsive retry check and its scrollable error state.

The case remains **IN_PROGRESS** for folder copy, multi-selection and archive. There were no hosted changes.

[Copy migration](../../../../supabase/migrations/20261126155412_academic_draft_file_copy.sql) · [SQL checks](../../../../supabase/tests/academic_draft_file_copy.test.sql) · [Browser result](../evidence/2026-11-26/draft_file_copy_browser.log)

## Private folder copies

Assigned teaching staff can copy a folder tree to a different folder they own in the same course or to the course draft root. The copied root uses the chosen name. Nested labels and structure, confirmed files and current file titles are preserved. Every copied entry gets an independent ID. Each copied file references the same verified private Storage object as the original.

The backend checks the actor’s live session and the source and destination’s owner and course. It takes one consistent snapshot of the source and serializes folder copies against moves in the same tree. The tree, file entries and copy receipt are committed together. Repeating a request ID with the same parameters returns the original result even after the copy is renamed. The command rejects copying into the source subtree, name collisions and inconsistent source Storage metadata. Each operation is bounded at 200 folders and 1,000 confirmed files. Pending uploads are excluded.

- Fresh isolated replay applied 101 migrations. The SQL suite passed 49 files and 1,706 assertions. The 20 new assertions cover nested hierarchy, independent IDs, bounded copy, privacy and rollback. Schema lint passed.
- The live isolated API passed 12 folder-copy scenarios using a real upload through Edge and private Storage. A concurrent retry yielded one root. The original stayed in place, and the copied file resolved to the exact verified bytes. Staff and learners outside the required owner scope were denied. [Live API results](../evidence/2026-11-26/draft_folder_copy_api.log)
- Chromium opened the actual HORUS course workspace, chose and named a destination, browsed both copied levels, confirmed that original and clone IDs differed, and opened the protected image. [Destination at 768 px](../evidence/2026-11-26/folder_tree_copy_destination_768_en_dark.png) · [Copied folder file at 390 px](../evidence/2026-11-26/folder_tree_copied_files_390_en_dark.png) · [Protected preview at 1440 px](../evidence/2026-11-26/folder_tree_copy_preview_1440_en_dark.png)
- Flutter passed 242 academic tests, including choosing the root and naming the copy in the 320 px Arabic flow at 200% text. Analysis, custom lint, design checks, and Web, Android debug and Linux debug builds passed. Physical Android and Linux desktop interaction were not run.
- PostgreSQL guidance informed scoped foreign keys, consistent snapshot and locking. Flutter widget-testing guidance informed the compact navigation check and menu that keeps the folder rows reachable at large text sizes.

The case remains **IN_PROGRESS** for multi-selection and archive. The work used isolated local services.

[Folder copy migration](../../../../supabase/migrations/20261126192409_academic_draft_folder_copy.sql) · [SQL suite](../../../../supabase/tests/academic_draft_folder_copy.test.sql) · [Browser result](../evidence/2026-11-26/draft_folder_copy_browser.log)

## Multi-selection, archive and restore

Assigned teaching staff can select up to 50 files or sibling folders on the current page. They can archive the selection and restore it from the same location’s archive. Folder archive hides the selected subtree from normal browsing without removing descendant records or files. Archive and restore preserve IDs, folder names, placements and private Storage objects. An item archived separately remains archived after its ancestor is restored. Folder names stay reserved for restoration.

The backend verifies the actor’s live session and exact owner, course and parent or folder scope for the whole batch before any change. One invalid ID rejects the entire request. Shared tree locking coordinates these transitions with creation, edits, copy, move and upload finalization. Consecutive identical requests create one audit event per actual transition. Archived-only files cannot receive new previews. A shared Storage object is still accessible when its owner has an active copy. Previously issued signed links remain valid until expiry.

- A fresh isolated startup replayed 102 migrations. The SQL suite passed 50 files and 1,732 assertions, including 26 new archive assertions. Isolated schema lint passed.
- Fifteen live local Auth, PostgREST and Storage checks passed. They included concurrent bulk archiving, scoped denial, blocked new signing, archive isolation and exact byte recovery through restore. [API results](../evidence/2026-11-26/draft_archive_api.log)
- Chromium selected and archived two folders and two files, restored them, and opened the original protected preview. [Folder selection](../evidence/2026-11-26/draft_archive_folder_selection_768_en_dark.png) · [Phone archive](../evidence/2026-11-26/draft_archive_file_selection_390_en_dark.png) · [Restored preview](../evidence/2026-11-26/draft_archive_restored_image_1440_en_dark.png)
- Flutter passed 243 academic tests, including bulk archive and restore in Arabic at 360 px and 200% text. Analysis, custom lint, design checks, and Web, Android debug and Linux debug builds passed. Native-device interaction was not run.
- PostgreSQL guidance informed the scoped batch transaction, indexes and signed-access rules. Flutter widget-testing guidance informed the active/archive interactions and compact selection checks.

**VERIFIED_DONE** for private draft organization and bulk archive and restore. The next tracked case is private PDF preview. Hosted Supabase, publication and institutional authority activation were excluded.

[Archive migration](../../../../supabase/migrations/20261126194629_academic_draft_archive.sql) · [SQL checks](../../../../supabase/tests/academic_draft_archive.test.sql) · [Browser results](../evidence/2026-11-26/draft_archive_browser.log)
