# ARCH-2 Profile / More Style Debt

Measured from the same 30 current screen and companion-part Dart files in both snapshots: the 15 UI-A1 Profile / More screen source files plus their declared `part` files. Baseline content is read from ARCH-2 HEAD `7694178cc616859f5c4c34838073b9a9a6c7527a`; current content is the ARCH-2 worktree. Counts are lexical source occurrences, not rendered-widget counts.

| Raw style signal | Before | After |
|---|---:|---:|
| `Color(0x...)` | 29 | 8 |
| `Colors.*` | 273 | 137 |
| `EdgeInsets.*` | 130 | 63 |
| `BorderRadius.*` | 100 | 33 |
| `BoxShadow(...)` | 20 | 10 |
| `TextStyle(...)` | 2 | 0 |
| `GoogleFonts.*` | 133 | 58 |
| **Total occurrences** | **687** | **309** |

Reduction: **378 occurrences (55.0%)**. The remaining values are concentrated in the dedicated Digital ID artwork and the legacy ProfessorProfile content, where colors/shape form domain-specific identity artwork or existing status presentation. Those surfaces still need a later focused visual migration; their behavior was preserved in ARCH-2.

The report includes `style_screen.dart`, even though `/ui-style-selection` now redirects, so residual dead-source styling is not hidden. The unused settings painter is not counted because it is no longer a declared screen companion file.

No global style-debt count is inferred from these domain-scoped results.
