# POST-ARCH Raw Style Debt

Counts cover production `lib/**/*.dart`; they are lexical occurrence counts, not a style score. Domain allocation follows the path + cross-feature mapping recorded in `POST_ARCH_GLOBAL_AUDIT.md`. Baseline values were read from HEAD `56d54c5`; current values are after cleanup.

| Domain | Metric | Before | After | Change |
|---|---|---:|---:|---:|
| Feed | `Color(0x...)` / `Colors.*` / `EdgeInsets` / `BorderRadius` / `BoxShadow` / `TextStyle` | 0 / 4 / 38 / 17 / 0 / 6 | 0 / 4 / 38 / 17 / 0 / 6 | 0 |
| Messages | same order | 0 / 0 / 6 / 1 / 0 / 0 | 0 / 0 / 6 / 1 / 0 / 0 | 0 |
| Courses | same order | 4 / 53 / 27 / 17 / 2 / 3 | 4 / 53 / 27 / 17 / 2 / 3 | 0 |
| University | same order | 35 / 290 / 109 / 75 / 6 / 24 | 35 / 285 / 109 / 75 / 6 / 23 | -6 |
| Profile / More | same order | 82 / 92 / 28 / 25 / 9 / 0 | 82 / 92 / 28 / 25 / 9 / 0 | 0 |
| Shared | same order | 97 / 43 / 32 / 28 / 9 / 23 | 97 / 43 / 27 / 26 / 9 / 23 | -7 |
| Auth/System | same order | 65 / 312 / 114 / 88 / 26 / 5 | 65 / 312 / 114 / 88 / 26 / 5 | 0 |
| **Total** | same order | **283 / 794 / 354 / 251 / 52 / 61** | **283 / 789 / 349 / 249 / 52 / 60** | **-13 occurrences** |

The 13-occurrence reduction comes from removing the unused duplicate adaptive scaffold and replacing hardcoded special-project empty/error decorations with shared states. No broad color or dimension rewrite was attempted. The majority of raw styling remains in University, Auth/System, Profile identity, and the legacy shared visual components.

Additional source counts: BackdropFilter 3→3; blur sites with sigma above 32, 2→0; empty callbacks, 1→0; narrow hardcoded-string candidates, 48→41. Direct presentation-layer Supabase access remains in one file (`profile_editing_sections.dart`) with two RPC calls. Exact domain counters are in `docs/evidence/post_arch/style_debt.json`.

Intentional exceptions include brand tokens in `AppColors`, media-specific dimensions, Digital ID’s premium motif, and one-off auth/illustration geometry. Counts do not imply those should all be mechanically removed.
