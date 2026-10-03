# ARCH-7 Management Style Debt

The legacy Dashboard/Control/Professor Dashboard layouts are retired instead of restyled. Their raw-style occurrences therefore leave active application source. Existing canonical University/Courses management workflows were not rewritten in this phase; their measured raw styling remains debt and is not represented as reduced.

## Removed dashboard UI source

| Pattern | Before (dashboard files) | After active dashboard source | Change |
|---|---:|---:|---:
| Color(0x...) | 12 | 0 | -12 (source retired) |
| Colors.* | 117 | 0 | -117 (source retired) |
| EdgeInsets constructors | 0 | 0 | -0 (source retired) |
| BorderRadius constructors | 0 | 0 | -0 (source retired) |
| BoxShadow | 6 | 0 | -6 (source retired) |
| TextStyle | 0 | 0 | -0 (source retired) |

## Existing workflow detail screens (unchanged)

Scope: advisor approval, advisor assignment, Schedule Builder, group management, TA management. Counts below are the current after-ARCH-7 values; those files were not visually rewritten.

| Pattern | Current occurrences |
|---|---:|
| Color(0x...) | 3 |
| Colors.* | 124 |
| EdgeInsets constructors | 0 |
| BorderRadius constructors | 0 |
| BoxShadow | 1 |
| TextStyle | 14 |

No new dashboard/admin design system was created. Future visual cleanup should migrate the existing workflow screens to DS1 in a bounded pass, without changing the S1 schedule/registration semantics or backend scope.
