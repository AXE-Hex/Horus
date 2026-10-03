# ARCH-3 Feed Style Debt

Counts compare `HEAD` before ARCH-3 (`fcf7ef05bfe6f31fe89118b98227cf65cbbb2d53`) with the current Feed presentation Dart files. Counts are source-pattern counts, not unique widgets; categories can overlap. Token constants remain valid style references.

| Source pattern | Before | After |
|---|---:|---:|
| Literal `Color(...)` constructors | 39 | 0 |
| Non-token `Colors.*` references | 135 | 0 |
| `EdgeInsets` constructors | 46 | 38 |
| Numeric `EdgeInsets` arguments | 53 | 13 |
| Numeric `BorderRadius.circular` / `Radius.circular` | 25 | 3 |
| `BoxShadow` constructors | 4 | 0 |
| Local `TextStyle` and `GoogleFonts` references | 57 | 6 |
| `GoogleFonts.*` calls | 50 | 0 |

The remaining local text-style declarations are limited to a zero-size legacy toolbar spacer and link-preview metadata sizing; remaining raw numeric spacing/radius values are small layout details without a matching semantic token. Touched surfaces now use DS2 colors/spacing/radius/theme text where a token fits and shared cards, skeletons, state components, fields, buttons, dialogs, and sheets.
