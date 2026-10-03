# U-POLISH Raw Style Debt

Measurement uses `docs/evidence/u_polish/measure_style_debt.py`, scanning the ARCH-6 University-owned screen scope, the University root, and declared part files. Counts are lexical occurrences, not unique styles or a visual quality score.

| Pattern | Before Pass 1 | After Pass 1 / Closure start | After closure | Closure reduction |
|---|---:|---:|---:|---:|
| `Color(0x...)` | 64 | 31 | 7 | 24 |
| `Colors.*` | 511 | 329 | 123 | 206 |
| `EdgeInsets(...)` | 188 | 143 | 77 | 66 |
| `BorderRadius...(...)` | 139 | 91 | 35 | 56 |
| `BoxShadow(...)` | 25 | 17 | 4 | 13 |
| `TextStyle(...)` | 23 | 18 | 18 | 0 |
| **Total** | **950** | **629** | **264** | **365 (58.0%)** |

The closure removed 58.0% of the Pass 1 remaining lexical hits and 72.2% of the original Pass 1 baseline. Current measured scope is 40 production Dart files and 23 screen classes (including the University root), using the same scope derivation script. The current total is not a zero-debt target.

Remaining patterns are concentrated in the legacy semester timetable and subject result presentation, Schedule Builder and registration, and intentional college-image/identity styling. The college-detail photo overlay and a small accent palette are retained as identity/artwork treatment. Remaining one-off dimensions are layout exceptions; legacy academic data presentations remain future-bound where their business semantics belong to S2/S3. These categories are recorded in `docs/evidence/u_polish/style_debt.json`.

| Remaining cluster | Classification |
|---|---|
| Registration and Schedule Builder | `LAYOUT_EXCEPTION` / `DOCUMENTED_DEBT` |
| Semester timetable layout | `DOCUMENTED_DEBT` |
| Subject-analysis/grade presentation | `LEGACY_FUTURE_S2` / `DOCUMENTED_DEBT` |
| Exam read surface | `LEGACY_FUTURE_S3` |
| College hero/photo overlay and institution accent | `ARTWORK` |
| Media and responsive one-off dimensions | `MEDIA` / `LAYOUT_EXCEPTION` |

No design-system token, theme decision, or business rule changed. Counts intentionally do not treat every `EdgeInsets` or `Colors.*` usage as incorrect.

The narrow literal UI-copy scanner returned **34 candidates before Pass 1, 34 after Pass 1, and 33 after closure**. This is a candidate count with false positives and misses; it is not a count of confirmed untranslated UI strings. Exact results are in `docs/evidence/u_polish/style_debt.json` and `measure_ui_copy.py`.
