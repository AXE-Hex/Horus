# ARCH-5 Courses Style Debt

Counts below scan six existing UI source files corresponding to the A1 Courses screens and upload component. Counters are source occurrences of `Color(0x...)`, `Colors.*`, `EdgeInsets.*`, `BorderRadius.*`, `BoxShadow(`, and `TextStyle(`; they are a maintenance indicator, not a visual-quality score.

| Raw-style marker | Before | After |
|---|---:|---:|
| `Color(0x...)` | 6 | 4 |
| `Colors.*` | 70 | 53 |
| `EdgeInsets.*` | 28 | 26 |
| `BorderRadius.*` | 22 | 17 |
| `BoxShadow(` | 3 | 2 |
| `TextStyle(` | 8 | 3 |
| **Total occurrences** | **137** | **105** |

Most reduction is in `CoursesScreen` and `CourseFileUploadDialog`, which now use Horus theme colors, spacing/radius tokens, Horus cards/fields/buttons, and canonical states. The new Course Workspace is built from DS1 tokens and shared states. The remaining 105 occurrences are concentrated in untouched legacy `AttendanceScreen`, `ManageGroupsScreen`, and `ManageTasScreen`, plus one legacy ProfessorDashboard layout inset. Those existing screens retain behavior/routes and are explicitly scoped as ARCH-5 follow-up debt rather than silently counted as redesigned.

The count includes source literals even where an `EdgeInsets` uses a canonical spacing token. No raw-style scan was applied to unrelated domains.
