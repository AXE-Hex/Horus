# DS1 Token Reference

Canonical source is `lib/core/theme/`. Existing `App*` names remain the source
of truth for compatibility; no parallel `Horus*` color/spacing/type token set
was added.

| Token family | Source | Contract |
|---|---|---|
| Brand, neutral, semantic base, interaction | `app_colors.dart` | Navy/gold scales, neutral palette, light/dark interaction colors, compatibility aliases |
| Theme semantic pairs | `horus_theme_extensions.dart` | Success, warning, danger, info foreground/container pairs and disabled color for light/dark |
| Spacing, radii, borders | `app_spacing.dart` | 4–40 px spacing scale, adaptive page padding, 8–20 px surface radii, 1 px border sides |
| Layout | `app_layout.dart` | Page/form/reading widths, 44 px minimum target, 48 px button height, shell dimensions |
| Typography | `app_text_styles.dart` | Arabic Cairo, English Inter, named display/headline/title/body/label hierarchy and tabular academic numerals |
| Elevation | `app_shadows.dart` | Concrete level 1/2/3 and premium Flutter shadow recipes; no shadow in dark mode |
| Motion | `app_animations.dart` | Micro/standard/panel/hero durations, named curves, reduced-motion resolver |
| Breakpoints | `responsive_helper.dart` | Compact `<600`, medium `600–1023`, expanded `1024–1439`, large `>=1440` logical pixels |
| Material components | `app_theme.dart` | Central Material 3 `ThemeData`, `ColorScheme`, `TextTheme`, component themes, locale factory |

## Brand and semantic values

Navy: `#040D1A`, `#0A1730`, `#0E2347`, `#16294F`, `#1B3A6B`, `#2C4E8A`,
`#3A6BC4`, `#6F91D0`, `#B9C9E8`, `#E8EEFA`, `#F2F5FD` (950 to 050).
Gold: `#815F16`, `#A07820`, `#D4AF37`, `#E8C766`, `#F4E5A8`, `#FBF1D8`,
`#FEF9EC` (700 to 050). Primary light is Navy 600; primary dark is Navy 300.
Gold 500 is the controlled brand accent and is not the warning token.

Light semantic `(foreground, on-foreground, container, on-container)` values:

- Success: `#16804A`, `#FFFFFF`, `#E5F4EC`, `#14532D`.
- Warning: `#B45309`, `#FFFFFF`, `#FFF3D9`, `#78350F`.
- Danger: `#B42318`, `#FFFFFF`, `#FCE9E7`, `#7A271A`.
- Info: `#175CD3`, `#FFFFFF`, `#E6F1F8`, `#1849A9`.

Dark equivalents:

- Success: `#70D69A`, `#092E1C`, `#153B2B`, `#B7F0CC`.
- Warning: `#FFB95C`, `#3C2108`, `#4A3216`, `#FFD9A6`.
- Danger: `#FF9D96`, `#4A1013`, `#4A1F25`, `#FFDAD6`.
- Info: `#88B4FF`, `#102A50`, `#162E4D`, `#D6E4FF`.

Spacing is 4, 8, 12, 16, 20, 24, 32, and 40 px. Page horizontal padding is 20
px compact, 28 px medium, and 40 px expanded/large. Standard card radius is
20 px; compact control radii range from 8–16 px. Borders are 1 px. Shadows are
the concrete recipes in `app_shadows.dart` and are suppressed for dark theme.

## Theme selection

`AppTheme.lightThemeFor(locale)` and `AppTheme.darkThemeFor(locale)` are the
canonical factories. `lightTheme` and `darkTheme` remain Arabic compatibility
getters for existing callers. `HorusApp` passes the active translation locale
to the factory. User text scaling remains controlled by Flutter's ambient
`MediaQuery` text scaler.

## State color rules

Gold is brand/achievement accent. Warning uses its own amber semantic palette;
danger uses red and is independent of the brand. Shared status components pair
status color with icon and text, so color is not the only signal.
