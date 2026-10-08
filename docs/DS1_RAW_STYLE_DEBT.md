# DS1 Raw Style Debt Baseline

This is a source scan baseline, not a claim that every match is visually
incorrect. Counts are Dart source lines in `lib/features/**/*.dart` matching
the listed expression, measured during DS1 before feature-screen migration.
Some matches are intentional domain colors or local state styling. Review each
hit in context when that feature is migrated.

| Pattern | Matching lines | Files |
|---|---:|---:|
| `Color(0x...)` | 237 | 41 |
| `Colors.*` | 1,149 | 112 |
| `EdgeInsets.*` / `EdgeInsetsDirectional.*` | 518 | 111 |
| `BorderRadius.circular(...)` | 335 | 92 |
| `BoxShadow(...)` | 69 | 47 |
| `TextStyle(...)` | 44 | 15 |

Counts are line-based and categories may overlap. They exclude `lib/core/theme`
and `lib/shared`, where token definitions and component implementations
necessarily define concrete styling. `Color(0x...)` includes feature-local
configuration/data files, including `lib/features/students/data/digital_id_theme_repository.dart`
(74 lines), so it must not be read as 237 purely presentational color sites.

Largest concentrated candidates include:

- `lib/features/enrollment/presentation/screens/dean_advisor_assignment_screen.dart`
- `lib/features/enrollment/presentation/screens/advisor_approval_screen.dart`
- `lib/features/students/presentation/screens/digital_id_screen_sections.dart`
- `lib/features/shared/presentation/widgets/dashboard_action_widgets.dart`
- `lib/academic` screen families including transcript, professor chat, daily
  schedule, grades, schedule builder, and teaching-management surfaces.
- `lib/features/settings/presentation/screens/settings_screen_sections.dart`
- `lib/features/onboarding/presentation/screens/college_details_sections.dart`

Migration policy: use semantic theme colors, spacing/radius tokens, and shared
components where they express the same meaning. Keep data-driven theme
configuration and domain-specific semantic visualization local when the
meaning cannot be generalized. Re-scan by feature after each migration batch;
do not make broad mechanical replacements in DS1.


## Per-file matching-line manifest

Line counts are shown in the order `Color(0x)`, `Colors.*`, `EdgeInsets`, `BorderRadius.circular`, `BoxShadow`, `TextStyle`. A dash is zero. This inventory is intentionally a mechanical review aid, not an instruction to replace domain colors blindly.


| File | Color(0x) | Colors.* | EdgeInsets | BorderRadius | BoxShadow | TextStyle |
|---|---:|---:|---:|---:|---:|---:|
| `lib/features/academic/presentation/legacy_academic_view_data.dart` | 6 | — | — | — | — | — |
| `lib/features/academic/presentation/screens/academic_progress_screen.dart` | — | 15 | 6 | 5 | 1 | — |
| `lib/features/academic/presentation/screens/action_plan_screen.dart` | 6 | 18 | 7 | 5 | 2 | — |
| `lib/features/academic/presentation/screens/attendance_screen.dart` | 2 | 16 | 6 | 3 | 1 | — |
| `lib/features/academic/presentation/screens/courses_screen.dart` | — | 6 | 5 | 3 | 1 | — |
| `lib/features/academic/presentation/screens/daily_schedule_screen.dart` | 6 | 25 | 10 | 6 | 3 | — |
| `lib/features/academic/presentation/screens/exam_card.dart` | — | 16 | 6 | 6 | 1 | — |
| `lib/features/academic/presentation/screens/exam_countdown.dart` | 5 | 2 | 2 | 1 | 1 | — |
| `lib/features/academic/presentation/screens/exam_date_scroller.dart` | 3 | 3 | 3 | 1 | 1 | — |
| `lib/features/academic/presentation/screens/exam_schedule_screen.dart` | 4 | 5 | 3 | — | — | — |
| `lib/features/academic/presentation/screens/grades_screen.dart` | 6 | 16 | 10 | 7 | 4 | — |
| `lib/features/academic/presentation/screens/manage_groups_screen.dart` | — | 12 | 8 | 5 | 1 | — |
| `lib/features/academic/presentation/screens/manage_tas_screen.dart` | 2 | 19 | 9 | 7 | — | 3 |
| `lib/features/academic/presentation/screens/professor_chat_screen.dart` | — | 25 | 9 | 3 | — | — |
| `lib/features/academic/presentation/screens/professor_dashboard_actions.dart` | — | 5 | 1 | 1 | — | — |
| `lib/features/academic/presentation/screens/professor_dashboard_announcements.dart` | — | 7 | 3 | 2 | — | — |
| `lib/features/academic/presentation/screens/professor_dashboard_groups.dart` | 4 | 8 | 4 | 4 | — | — |
| `lib/features/academic/presentation/screens/professor_dashboard_header.dart` | 3 | 8 | 2 | 1 | — | — |
| `lib/features/academic/presentation/screens/professor_dashboard_management.dart` | 3 | 5 | 3 | 3 | — | — |
| `lib/features/academic/presentation/screens/professor_dashboard_screen.dart` | — | — | 1 | — | — | — |
| `lib/features/academic/presentation/screens/professor_profile_announcements.dart` | — | 9 | 6 | 3 | 1 | — |
| `lib/features/academic/presentation/screens/professor_profile_groups_files.dart` | — | 16 | 9 | 3 | — | — |
| `lib/features/academic/presentation/screens/professor_profile_header.dart` | — | 14 | 4 | 3 | — | — |
| `lib/features/academic/presentation/screens/professor_profile_screen.dart` | — | — | 1 | — | — | — |
| `lib/features/academic/presentation/screens/schedule_builder_screen.dart` | — | 17 | 9 | 3 | — | 8 |
| `lib/features/academic/presentation/screens/specialization_projects_screen.dart` | — | 20 | 4 | 2 | — | 3 |
| `lib/features/academic/presentation/screens/subject_analytical_layout.dart` | — | 4 | 2 | 2 | — | — |
| `lib/features/academic/presentation/screens/subject_immersive_layout.dart` | — | 9 | 2 | 2 | — | — |
| `lib/features/academic/presentation/screens/subject_layout_switcher.dart` | — | 4 | 1 | 2 | — | — |
| `lib/features/academic/presentation/screens/subject_minimal_layout.dart` | — | 4 | 1 | 1 | — | — |
| `lib/features/academic/presentation/screens/subject_result_components.dart` | — | 4 | 4 | 3 | — | — |
| `lib/features/academic/presentation/screens/subject_results_screen.dart` | — | 3 | 1 | — | — | — |
| `lib/features/academic/presentation/screens/subject_scroller.dart` | — | 3 | 3 | 1 | 1 | — |
| `lib/features/academic/presentation/screens/transcript_screen.dart` | 5 | 25 | 8 | 5 | 1 | — |
| `lib/features/academic/presentation/widgets/course_file_upload_dialog.dart` | 2 | 10 | 1 | 3 | — | 5 |
| `lib/features/auth/presentation/screens/access_pending_screen.dart` | — | — | 2 | — | — | — |
| `lib/features/auth/presentation/screens/forgot_password_screen.dart` | — | 16 | 5 | 7 | 1 | — |
| `lib/features/auth/presentation/screens/guest_registration_screen.dart` | — | — | 2 | — | — | — |
| `lib/features/auth/presentation/screens/login_screen.dart` | 14 | 4 | 6 | 4 | 1 | — |
| `lib/features/colleges/presentation/screens/college_portal_departments.dart` | — | 4 | 2 | 2 | — | — |
| `lib/features/colleges/presentation/screens/college_portal_overview.dart` | — | 17 | 9 | 6 | 1 | — |
| `lib/features/colleges/presentation/screens/college_portal_screen.dart` | — | — | 1 | — | — | — |
| `lib/features/colleges/presentation/screens/college_portal_staff_sections.dart` | — | 7 | 4 | 4 | — | — |
| `lib/features/colleges/presentation/widgets/college_staff_panel.dart` | — | — | 1 | — | — | — |
| `lib/features/enrollment/presentation/screens/advisor_approval_screen.dart` | — | 33 | 12 | 8 | — | 2 |
| `lib/features/enrollment/presentation/screens/dean_advisor_assignment_screen.dart` | 1 | 35 | 8 | 6 | — | 1 |
| `lib/features/enrollment/presentation/screens/invoice_actions_widgets.dart` | 6 | 6 | 3 | 3 | — | — |
| `lib/features/enrollment/presentation/screens/invoice_card_widget.dart` | 7 | 24 | 6 | 9 | 1 | 2 |
| `lib/features/enrollment/presentation/screens/invoice_list_widgets.dart` | — | — | 3 | — | — | — |
| `lib/features/enrollment/presentation/screens/invoice_state_widgets.dart` | — | 13 | 2 | 2 | — | — |
| `lib/features/enrollment/presentation/screens/invoice_summary_widgets.dart` | 11 | 15 | 7 | 6 | 1 | — |
| `lib/features/enrollment/presentation/screens/invoices_screen.dart` | — | 1 | 4 | — | — | — |
| `lib/features/enrollment/presentation/screens/payment_screen.dart` | — | 8 | 7 | 5 | 1 | — |
| `lib/features/enrollment/presentation/screens/registration_screen.dart` | — | 19 | 14 | 6 | — | 8 |
| `lib/features/feed/presentation/screens/create_post_author_widgets.dart` | 5 | 5 | 2 | 1 | — | — |
| `lib/features/feed/presentation/screens/create_post_content_widgets.dart` | 1 | 15 | 6 | 3 | — | — |
| `lib/features/feed/presentation/screens/create_post_screen.dart` | 6 | 9 | 4 | 1 | — | — |
| `lib/features/feed/presentation/screens/create_post_toolbar_widgets.dart` | 4 | 5 | 2 | — | — | 2 |
| `lib/features/feed/presentation/screens/feed_comment_widgets.dart` | 2 | 12 | 4 | 1 | — | — |
| `lib/features/feed/presentation/screens/feed_comments.dart` | 2 | 19 | 7 | 3 | 1 | — |
| `lib/features/feed/presentation/screens/feed_post_card.dart` | 4 | 20 | 11 | 2 | — | — |
| `lib/features/feed/presentation/screens/feed_post_options.dart` | 3 | 16 | 4 | 5 | — | — |
| `lib/features/feed/presentation/screens/feed_screen.dart` | 12 | 19 | 7 | 4 | 2 | — |
| `lib/features/feed/presentation/widgets/full_screen_gallery.dart` | — | 6 | — | — | — | 1 |
| `lib/features/feed/presentation/widgets/link_preview_widget.dart` | — | 5 | 1 | 1 | 1 | 3 |
| `lib/features/feed/presentation/widgets/media_grid.dart` | — | 4 | — | 1 | — | 1 |
| `lib/features/feed/presentation/widgets/video_feed_item.dart` | — | 4 | — | — | — | — |
| `lib/features/home/presentation/screens/control_dashboard_screen.dart` | — | — | 1 | — | — | — |
| `lib/features/home/presentation/screens/home_screen.dart` | 2 | 12 | 8 | 7 | 1 | — |
| `lib/features/messaging/presentation/screens/conversation_list_screen.dart` | — | — | 4 | — | — | — |
| `lib/features/messaging/presentation/screens/conversation_thread_screen.dart` | — | — | 8 | 1 | — | — |
| `lib/features/onboarding/presentation/screens/academic_staff_screen.dart` | — | 13 | 6 | 3 | 1 | — |
| `lib/features/onboarding/presentation/screens/college_departments_screen.dart` | — | 7 | 6 | 6 | 1 | — |
| `lib/features/onboarding/presentation/screens/college_details_painter.dart` | — | 1 | — | — | — | — |
| `lib/features/onboarding/presentation/screens/college_details_screen.dart` | — | 11 | 4 | — | — | — |
| `lib/features/onboarding/presentation/screens/college_details_sections.dart` | — | 8 | 13 | 13 | 3 | — |
| `lib/features/onboarding/presentation/screens/colleges_screen.dart` | — | 6 | 4 | 2 | 1 | — |
| `lib/features/onboarding/presentation/screens/department_detail_screen.dart` | — | 20 | 5 | 4 | — | — |
| `lib/features/onboarding/presentation/screens/language_screen.dart` | — | 12 | 3 | 1 | 1 | 1 |
| `lib/features/onboarding/presentation/screens/staff_rating_detail_screen.dart` | — | 18 | 4 | — | — | — |
| `lib/features/onboarding/presentation/screens/style_screen.dart` | — | 20 | 5 | 2 | 1 | — |
| `lib/features/onboarding/presentation/screens/submit_rating_screen.dart` | — | 13 | 2 | 2 | — | — |
| `lib/features/onboarding/presentation/screens/theme_screen.dart` | — | 18 | 6 | 3 | 3 | — |
| `lib/features/settings/presentation/screens/about_screen.dart` | — | 1 | 3 | 2 | — | — |
| `lib/features/settings/presentation/screens/change_password_screen.dart` | — | 6 | 2 | 5 | — | — |
| `lib/features/settings/presentation/screens/privacy_policy_screen.dart` | — | 1 | 3 | 1 | — | — |
| `lib/features/settings/presentation/screens/profile_display_sections.dart` | 5 | 9 | 7 | 2 | 3 | — |
| `lib/features/settings/presentation/screens/profile_editing_sections.dart` | 1 | 5 | 4 | 5 | — | — |
| `lib/features/settings/presentation/screens/profile_fields.dart` | 1 | 4 | 6 | 9 | 1 | — |
| `lib/features/settings/presentation/screens/settings_screen.dart` | — | — | 1 | — | — | — |
| `lib/features/settings/presentation/screens/settings_screen_dialogs.dart` | 4 | 7 | 9 | 9 | 1 | — |
| `lib/features/settings/presentation/screens/settings_screen_items.dart` | 1 | 12 | 6 | 5 | 1 | — |
| `lib/features/settings/presentation/screens/settings_screen_painter.dart` | — | 1 | — | — | — | — |
| `lib/features/settings/presentation/screens/settings_screen_preferences.dart` | 1 | 3 | 2 | 3 | — | 1 |
| `lib/features/settings/presentation/screens/settings_screen_sections.dart` | 8 | 20 | 15 | 10 | 1 | — |
| `lib/features/shared/presentation/screens/forums_screen.dart` | — | 3 | 4 | 2 | — | — |
| `lib/features/shared/presentation/screens/notifications_screen.dart` | — | 14 | 5 | 2 | — | — |
| `lib/features/shared/presentation/screens/placeholder_screen.dart` | — | 1 | — | — | — | — |
| `lib/features/shared/presentation/screens/security_screen.dart` | — | 6 | 4 | 4 | — | — |
| `lib/features/shared/presentation/screens/sessions_screen.dart` | — | 5 | 4 | 2 | — | — |
| `lib/features/shared/presentation/screens/support_screen.dart` | — | 6 | 5 | 4 | — | — |
| `lib/features/shared/presentation/screens/transition_screen.dart` | — | 2 | 1 | — | 2 | — |
| `lib/features/shared/presentation/screens/tutorials_screen.dart` | — | 5 | 4 | 2 | — | — |
| `lib/features/shared/presentation/widgets/animated_mesh_background.dart` | 1 | 5 | — | — | — | — |
| `lib/features/shared/presentation/widgets/dashboard_action_widgets.dart` | — | 25 | 10 | 7 | 2 | — |
| `lib/features/shared/presentation/widgets/glass_app_bar.dart` | — | 6 | — | — | — | — |
| `lib/features/shared/presentation/widgets/glass_container.dart` | — | 2 | 1 | 1 | 1 | — |
| `lib/features/shared/presentation/widgets/liquid_background.dart` | — | 6 | — | — | — | — |
| `lib/features/shared/presentation/widgets/liquid_toast_overlay.dart` | — | 6 | 2 | 1 | 1 | — |
| `lib/features/shared/presentation/widgets/premium_success_overlay.dart` | — | 3 | 2 | 1 | 1 | — |
| `lib/features/splash/presentation/screens/splash_screen.dart` | — | 3 | — | — | 1 | — |
| `lib/features/students/data/digital_id_theme_repository.dart` | 74 | 1 | — | — | — | — |
| `lib/features/students/presentation/screens/digital_id_card_back.dart` | 1 | 7 | 2 | 3 | 2 | — |
| `lib/features/students/presentation/screens/digital_id_card_front.dart` | 2 | 20 | 8 | 7 | 2 | — |
| `lib/features/students/presentation/screens/digital_id_card_patterns.dart` | — | 1 | — | — | — | — |
| `lib/features/students/presentation/screens/digital_id_screen.dart` | — | 6 | 1 | — | — | — |
| `lib/features/students/presentation/screens/digital_id_screen_sections.dart` | — | 32 | 5 | 5 | 3 | — |
| `lib/features/students/presentation/screens/student_dashboard_academic_sections.dart` | — | 16 | 3 | — | — | — |
| `lib/features/students/presentation/screens/student_dashboard_action_sections.dart` | — | 6 | 3 | 3 | — | — |
| `lib/features/students/presentation/screens/student_dashboard_id_section.dart` | 1 | 7 | 4 | 2 | 1 | — |
| `lib/features/students/presentation/screens/student_dashboard_list_sections.dart` | — | 22 | 7 | 5 | 2 | — |
| `lib/features/students/presentation/screens/student_dashboard_screen.dart` | — | 1 | 1 | — | — | — |
| `lib/features/students/presentation/widgets/horus_identity_card.dart` | — | 5 | 2 | 1 | — | 3 |
| `lib/features/welcome/presentation/screens/welcome_screen.dart` | — | 5 | 3 | 2 | 3 | — |
