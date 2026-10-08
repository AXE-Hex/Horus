# DS1 Shared Component Boundary

## Shared design primitives

Shared components own presentation mechanics and semantics that have the same
meaning across product domains:

- Theme, color, type, spacing, radius, border, shadow, motion, and breakpoint
  tokens.
- `AppButton` / `HorusButton`, `HorusIconButton`, `AppCard` / `HorusCard`,
  `AppTextField` / `HorusTextField`, `AppBadge` / `HorusBadge`, and
  `HorusStatusChip`.
- `HorusDialog`, `HorusBottomSheet`, `HorusEmptyState`, `HorusErrorState`,
  `HorusLoadingState`, `HorusOfflineState`, and `AppSkeleton`.
- `HorusAppBar`, `HorusPageScaffold`, `HorusResponsiveLayout`, and the isolated
  `HorusAppShell` responsive frame.
- `HorusSearchField`, which provides a shared search affordance and clear
  action while receiving all localized copy from its owner.
- Generic identity primitives such as avatar, user name, and semantic status
  when/if extracted from existing feature widgets.

These primitives accept localized labels from callers; they do not own domain
copy, permission decisions, data loading, or feature-specific state transitions.

## Domain components

Keep business meaning and domain-specific data composition within its domain.
Examples include `FeedPost`, `ConversationBubble`, `CourseGradeCard`,
`RegistrationCourseCard`, `ExamSlot`, `AttendanceSession`,
`CourseWorkspaceHeader`, and registration group/section controls. They may
compose shared primitives but should not be moved into `lib/shared` merely
because they share a visual shape.

## Placement rule

Reuse an existing component first, extend it if the behavior is genuinely
cross-domain, and create a new shared primitive only when it expresses a stable
cross-domain contract. Keep domain decisions in domain layers. Keep
authorization in the existing route/action/backend contracts; a shared visual
component is never an authorization boundary.

## DS1 implementations

Existing app-prefixed components retain their stable names and receive
compatibility aliases where useful. New `Horus*` components cover icon actions,
status, modal surfaces, page/shell layout, and the visual state vocabulary.
The old empty-state import path re-exports the shared implementation for
compatibility.
