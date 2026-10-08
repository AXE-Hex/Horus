# ARCH-5 Courses Performance Audit

- Course list uses `ListView.separated`; workspace sections use bounded `ListView` builders rather than materializing a widget `Column` for every record. Course catalog request is bounded to 100 records by the existing repository contract.
- Attendance reads page in blocks of 50 and passes course ID as part of the provider key.
- Course schedule and exam views read one current semester and a course filter. Student schedule derives from the existing bounded repository projection for the current semester.
- Course announcements and shared files use the existing repository pagination cap (100); the UI list is lazy.
- No per-post/course-item blur or repeated entrance animation was introduced. The workspace uses no `BackdropFilter`.
- Providers are auto-dispose families keyed by course ID for course, announcement, materials, schedule, and exam context; changing course IDs does not reuse another course's provider state. Existing global current-semester/student schedule providers are reused rather than adding Realtime subscriptions.
- No feature-data Realtime was added. Registration capacity Realtime and Messages remain separate.

Runtime frame profiling was not performed. Device status is reported separately in the test report.
