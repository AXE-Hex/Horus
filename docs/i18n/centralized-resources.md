# Central UI copy and color resources

The editable sources for interface text are `assets/translations/en.i18n.json`, `ar.i18n.json`, `de.i18n.json`, and `zh.i18n.json`. Existing feature namespaces are retained; newly extracted copy uses `ui`, with descriptive screen and format keys. Labels, accessibility copy, notifications produced by the UI, recovery navigation, registration, timetable editing, privacy sections, brand labels and identity-card labels now resolve through Slang instead of inline product copy.

Run `dart run slang` after editing the JSON. Files under `lib/core/i18n/strings*.g.dart` are generated output and must not be edited manually. Dynamic UI copy uses generated named-argument translation methods. Schedule day/activity presentation is mapped by `lib/core/i18n/schedule_labels.dart`; the original enum values sent to repositories remain unchanged.

`reference_copy` retains the existing college and identity-card reference material in both explicit source languages. Its `name_en`, `name_ar`, department, mission and goal fields preserve the current bilingual data contract. These are fixed bilingual records, not locale-dependent identifiers. Technical IDs, database keys, routes, permissions, paths, regular expressions, font family names and developer diagnostics remain technical source values. User/backend-authored content remains owned by its existing data source.

Missing legacy catalog keys were reconciled across the four source files. Existing German/Chinese legacy aliases now use the English parameter names. `explicit-fallbacks.json` lists legacy entries populated with the existing English fallback; matching catalog keys do not imply complete German or Chinese translation. Existing non-Arabic privacy fallback content remains English. Native language selector names and brand/platform names intentionally stay native or unchanged.

All raw UI color values are defined in `lib/core/theme/app_colors.dart`. The ten approved base colors are the canonical palette, with compatibility aliases and explicit opacity variants. Repeated opaque palette definitions now alias their canonical base. Screens consume `ThemeData.colorScheme`, `HorusSemanticColors.of(context)`, or `AppColors` for intentional branding/media. The semantic extension supplies Light/Dark status colors; no presentation file directly uses Flutter `Colors` or defines a `Color(...)` value. Color interpolation/blending of existing theme roles is allowed.

The identity theme metadata is resolved for the active locale rather than caching the first locale's labels. Bilingual college material and all IDs remain stable. Existing route guards, registration locks, repositories, backend contracts and authorization behavior are preserved. No database/schema or production data changes are part of this refactor.

## Automated enforcement

Run `dart run tool/check_design_resources.dart`. It parses Dart syntax, skips generated output/comments, and rejects inline text in `Text` and named UI-copy arguments, raw Flutter colors/color constructors outside the palette, and translation expressions used as data map keys. It also checks catalog leaf-key parity and interpolation parameter parity. It is intentionally a source policy check, not a claim to infer every possible user-visible string from arbitrary business code. The source migration additionally reviewed static catalogs and UI formats that flow indirectly into widgets.

`test/tool/design_resources_test.dart` runs the policy against production source and verifies that the guard detects violations while allowing technical values. Locale widget tests exercise Arabic, English, German and Chinese route recovery and direction; a locale-switch regression checks identity theme labels, schedule labels and stable reference metadata. Existing schedule conflict tests continue verifying that conflicts use the central danger role and remain unselectable.

Run `flutter analyze --no-pub`, `dart run custom_lint`, `flutter test --no-pub` and a web build after regeneration. Final results and transfer records are in the task's `outputs/horus-centralized` directory. Widget fixtures are isolated tests; no authenticated production end-to-end or database validation is claimed.

## Review

The guard review retained the existing Slang and theme systems, avoided a second localization framework, retained technical/data keys, and checked const removal and locale-dependent initialization. Solid alert headings use the appropriate contrasting text token. No credentials are included in the change package.

clean-code-guard: clean

test-guard: clean
