# U-POLISH Raw Style Debt

Measurement uses `docs/evidence/u_polish/measure_style_debt.py`, scanning UI-A1 University source plus the University root and declared part files. Counts are lexical pattern occurrences, not unique styles or a visual-quality score.

| Pattern | Before | After | Reduction |
|---|---:|---:|---:|
| `Color(0x...)` | 64 | 31 | 33 |
| `Colors.*` | 511 | 329 | 182 |
| `EdgeInsets(...)` | 188 | 143 | 45 |
| `BorderRadius...(...)` | 139 | 91 | 48 |
| `BoxShadow(...)` | 25 | 17 | 8 |
| `TextStyle(...)` | 23 | 18 | 5 |
| **Total** | **950** | **629** | **321 (33.8%)** |

The current scan covers 41 files rather than the baseline 42 because the replaced invoice-state part was removed. The reduction is not presented as zero debt: remaining occurrences include directory/identity accents, academic legacy detail routes, registration/Schedule Builder styling, and other untouched screens. Many `EdgeInsets` and radius values are intentionally layout-specific and were not mechanically replaced.

No style token or canonical Design System file was changed.

A narrow literal UI-copy scan returned **34 candidates before and 34 after**. This is a candidate count, not a count of confirmed English strings: generated localization calls are excluded, while technical/demo literals may be included. No broad localization pass was made because it would reach S1 management/form copy and requires catalog-specific review. The scanner is `docs/evidence/u_polish/measure_ui_copy.py`.
