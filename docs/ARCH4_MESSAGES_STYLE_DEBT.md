# ARCH-4 Messages Style Debt

The baseline was measured from the four presentation files at ARCH-4 HEAD `30be0ad7bad1b5ebeb76ba594f016729549ba4d4`, before migration edits. Counts are lexical source occurrences, not a rendered-widget count. `EdgeInsets` includes all `EdgeInsets*` constructors; `BorderRadius` includes all `BorderRadius*` constructors.

| Raw style site | Before | After |
|---|---:|---:|
| `Color(...)` | 0 | 0 |
| `Colors.*` (excluding `transparent`) | 34 | 0 |
| `EdgeInsets*` constructors | 24 | 9 |
| `BorderRadius*` constructors | 7 | 2 |
| `BoxShadow(...)` | 0 | 0 |
| local `TextStyle(...)` / `GoogleFonts.*` | 11 | 0 |

Across these measured categories, raw-style occurrences fell from 76 to 11 (65 fewer; 85.5% reduction). The remaining 11 are spacing/radius constructors backed by canonical token values.

Touched files: `conversation_list_screen.dart`, `conversation_thread_screen.dart`, `professor_chat_screen.dart`, and `forums_screen.dart`. New chat bubbles and list states use `ThemeData`/`ColorScheme`, DS spacing/radius/layout constants, and shared loading/error/empty components. Remaining directional-neutral `EdgeInsets` are limited to standard list/media spacing; the composer input outline uses the canonical radius. This audit did not reformat unrelated domains or assert that all legacy application styles were removed.
