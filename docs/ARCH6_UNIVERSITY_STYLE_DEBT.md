# ARCH-6 University Style Debt

## Measurement

The baseline scope is the 22 University screen files identified by UI-A1 plus
their declared `part` files and files marked `part of` those screens. This
includes 41 Dart files: academic record/timetable/exam/project screens,
Schedule Builder, directory/college screens, advisor screens, finance screens,
and S1 registration. Counts below are source occurrences, not unique runtime
styles. Token-based spacing values may still appear as Flutter constructors;
the counts intentionally include those calls so later migrations can compare
the same scope.

| Raw-style pattern | Before ARCH-6 | After ARCH-6 | Change |
|---|---:|---:|---:|
| `Color(0x...)` | 64 | 64 | 0 |
| `Colors.*` | 516 | 516 | 0 |
| `EdgeInsets*` constructors | 188 | 188 | 0 |
| `BorderRadius*` constructors | 139 | 139 | 0 |
| `BoxShadow(...)` | 25 | 25 | 0 |
| `TextStyle(...)` | 24 | 24 | 0 |


This phase migrated the University entry surface onto DS1 but retained the
existing feature screens. Therefore, the legacy screen style count did not
fall. This is a documented migration limitation, not a claim that all
University screens are DS1-compliant. ARCH-7-owned operations are not included
in a proposed cleanup. Follow-up service screen migrations should replace
feature-level glass/style-controller dependencies and raw palette values in
bounded route groups, beginning with directory/finance and then academic
records after S2 rules are settled.

## New root

`UniversityHomeScreen` itself uses theme colors, shared card/section
components, `AppLayout`, and `AppSpacing`. It adds no `Color(0x...)`,
`Colors.*`, local `TextStyle`, radius, shadow, or independent theme values.
