# U-POLISH Responsive Audit

| Surface | 320 | 390 | 600 | 768 | 1024 | 1440 | 1920 | Evidence |
|---|---|---|---|---|---|---|---|---|
| Academic Progress | PASS | PASS | PASS | PASS | PASS | PASS | PASS | `academic_progress_screen_test.dart` |
| University root/shell | existing coverage | existing coverage | existing coverage | PASS | source contract | source contract | source contract | `primary_shell_test.dart`; root hierarchy test covers 800 px |
| Grades | source reviewed | source reviewed | source reviewed | source reviewed | source reviewed | source reviewed | source reviewed | responsive wrap + constrained width; no width-matrix widget test |
| Finance | source reviewed | source reviewed | source reviewed | source reviewed | source reviewed | source reviewed | source reviewed | constrained page width; wrapped quick actions and filters |
| Advisor workflows | source reviewed | source reviewed | source reviewed | source reviewed | source reviewed | source reviewed | source reviewed | max width 960; approval controls wrap below 440 px |
| Other University detail routes | not certified | not certified | not certified | source reviewed | source reviewed | source reviewed | source reviewed | legacy layouts remain in scope for follow-up |

This is not a claim that every University screen was widget-tested at every width. The full range was directly tested on Academic Progress only. The unchanged ARCH-1 shell and existing responsive tests cover primary navigation and Schedule Builder/other domains.
